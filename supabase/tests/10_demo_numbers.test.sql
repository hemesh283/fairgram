-- The demo job from CLAUDE.md, and rule A for excess.
-- These numbers must match app/test (weight_engine.dart) exactly.
begin;

do $$
declare
  v_issue uuid;
  v_piece uuid;
  v_scrap uuid;
  b       public.job_balances;
begin
  -- 50.000 g of 22K issued; 47.700 g pieces and 0.550 g scrap back; 3%.
  perform tests.login(tests.jeweller());
  v_issue := tests.add_entry(tests.job_a(), 'issue', 50000);
  perform tests.login(tests.karigar());
  v_piece := tests.add_entry(tests.job_a(), 'return_piece', 47700);
  v_scrap := tests.add_entry(tests.job_a(), 'return_scrap', 550);
  perform tests.agree(v_issue);
  perform tests.agree(v_piece);
  perform tests.agree(v_scrap);

  -- Fine gold, rounded per entry.
  perform tests.assert_eq((select fine_mg from ledger_entries where id = v_issue),
                          45800::bigint, 'issue fine_mg');
  perform tests.assert_eq((select fine_mg from ledger_entries where id = v_piece),
                          43693::bigint, 'pieces fine_mg');
  perform tests.assert_eq((select fine_mg from ledger_entries where id = v_scrap),
                          504::bigint, 'scrap fine_mg');

  b := tests.balances(tests.job_a());
  perform tests.assert_eq(b.wastage_bp, 300, 'wastage copied from relationship');
  perform tests.assert_eq(b.issued_fine_mg, 45800::bigint, 'issued');
  perform tests.assert_eq(b.returned_pieces_fine_mg, 43693::bigint, 'returned pieces');
  perform tests.assert_eq(b.returned_scrap_fine_mg, 504::bigint, 'returned scrap');
  perform tests.assert_eq(b.returned_fine_mg, 44197::bigint, 'returned');
  perform tests.assert_eq(b.loss_mg, 1603::bigint, 'loss');
  perform tests.assert_eq(b.allowance_mg, 1374::bigint, 'allowance');
  perform tests.assert_eq(b.excess_mg, 229::bigint, 'excess');
  perform tests.assert_eq(b.within_allowance, false, 'within allowance');
  perform tests.assert_eq(b.looks_wrong, false, 'looks wrong');
end
$$;

-- Rule A: a loss within the allowance gives excess 0, not a negative number.
do $$
declare
  v_job uuid;
  b     public.job_balances;
begin
  perform tests.login(tests.jeweller());
  v_job := tests.new_job('B-1');
  perform tests.agree(tests.add_entry(v_job, 'issue', 50000));        -- 45800
  perform tests.agree(tests.add_entry(v_job, 'return_piece', 48500)); -- 44426
  perform tests.agree(tests.add_entry(v_job, 'return_scrap', 550));   --   504

  b := tests.balances(v_job);
  perform tests.assert_eq(b.returned_fine_mg, 44930::bigint, 'B returned');
  perform tests.assert_eq(b.loss_mg, 870::bigint, 'B loss');
  perform tests.assert_eq(b.allowance_mg, 1374::bigint, 'B allowance');
  perform tests.assert_eq(b.excess_mg, 0::bigint, 'B excess is 0 within allowance');
  perform tests.assert_eq(b.within_allowance, true, 'B within allowance');
end
$$;

-- More back than went out: negative loss, excess 0, flagged as looking wrong.
do $$
declare
  v_job uuid;
  b     public.job_balances;
begin
  perform tests.login(tests.jeweller());
  v_job := tests.new_job('C-1');
  perform tests.agree(tests.add_entry(v_job, 'issue', 10000));        -- 9160
  perform tests.agree(tests.add_entry(v_job, 'return_piece', 11000)); -- 10076

  b := tests.balances(v_job);
  perform tests.assert_eq(b.loss_mg, -916::bigint, 'C loss is negative');
  perform tests.assert_eq(b.excess_mg, 0::bigint, 'C excess');
  perform tests.assert_eq(b.within_allowance, true, 'C within allowance');
  perform tests.assert_eq(b.looks_wrong, true, 'C looks wrong');
end
$$;

-- Stones are taken off before purity; fine gold rounds half up.
do $$
declare
  v_job   uuid;
  v_entry uuid;
begin
  perform tests.login(tests.jeweller());
  v_job := tests.new_job('D-1');
  -- (10000 - 1000) * 916 = 8244000 -> 8244
  v_entry := tests.add_entry(v_job, 'issue', 10000, null, 1000);
  perform tests.assert_eq((select fine_mg from ledger_entries where id = v_entry),
                          8244::bigint, 'stone weight removed');
  -- 1 mg at 916: (916 + 500) / 1000 = 1 (0.916 rounds up)
  v_entry := tests.add_entry(v_job, 'issue', 1);
  perform tests.assert_eq((select fine_mg from ledger_entries where id = v_entry),
                          1::bigint, '0.916 mg rounds up to 1');
  -- 1 mg at 375 (9K): (375 + 500) / 1000 = 0 (0.375 rounds down)
  insert into ledger_entries (job_id, kind, gross_mg, purity_ppt)
  values (v_job, 'issue', 1, 375);
  perform tests.assert_eq(
    (select fine_mg from ledger_entries where job_id = v_job and purity_ppt = 375),
    0::bigint, '0.375 mg rounds down to 0');
  -- A job with nothing agreed shows zeros, not a missing row.
  perform tests.assert_eq((tests.balances(v_job)).issued_fine_mg, 0::bigint,
                          'nothing agreed yet');
end
$$;

rollback;
\echo 'PASS 10_demo_numbers'
