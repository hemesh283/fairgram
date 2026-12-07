-- An adjustment replaces the entry it corrects, but only once both parties
-- have agreed to it.
begin;

do $$
declare
  v_issue  uuid;
  v_adj1   uuid;
  v_adj2   uuid;
  v_piece  uuid;
  v_adj3   uuid;
  v_other  uuid;
  b        public.job_balances;
begin
  perform tests.login(tests.jeweller());
  v_issue := tests.add_entry(tests.job_a(), 'issue', 50000);
  perform tests.agree(v_issue);
  perform tests.assert_eq((tests.balances(tests.job_a())).issued_fine_mg,
                          45800::bigint, 'original issue counts');

  -- The jeweller corrects the issue to 49.000 g and confirms: one-sided,
  -- so the original still counts.
  v_adj1 := tests.add_entry(tests.job_a(), 'adjustment', 49000, v_issue);
  perform tests.decide(v_adj1, 'confirmed');
  perform tests.assert_eq((tests.balances(tests.job_a())).issued_fine_mg,
                          45800::bigint, 'pending adjustment changes nothing');

  -- The karigar agrees: the adjustment replaces the original.
  -- 49000 * 916 = 44884000 -> 44884
  perform tests.login(tests.karigar());
  perform tests.decide(v_adj1, 'confirmed');
  perform tests.assert_eq((tests.balances(tests.job_a())).issued_fine_mg,
                          44884::bigint, 'agreed adjustment replaces original');

  -- A second correction of the same entry: pending changes nothing...
  perform tests.login(tests.jeweller());
  v_adj2 := tests.add_entry(tests.job_a(), 'adjustment', 49500, v_issue);
  perform tests.decide(v_adj2, 'confirmed');
  perform tests.assert_eq((tests.balances(tests.job_a())).issued_fine_mg,
                          44884::bigint, 'second adjustment pending');
  -- ...flagged changes nothing...
  perform tests.login(tests.karigar());
  perform tests.decide(v_adj2, 'flagged');
  perform tests.assert_eq((tests.balances(tests.job_a())).issued_fine_mg,
                          44884::bigint, 'second adjustment flagged');

  -- ...and a third, agreed, wins as the newest. 49500 * 916 -> 45342
  perform tests.login(tests.jeweller());
  perform tests.agree(tests.add_entry(tests.job_a(), 'adjustment', 49500, v_issue));
  perform tests.assert_eq((tests.balances(tests.job_a())).issued_fine_mg,
                          45342::bigint, 'newest agreed adjustment wins');

  -- A flagged return, corrected by an agreed adjustment, counts as a return.
  perform tests.login(tests.karigar());
  v_piece := tests.add_entry(tests.job_a(), 'return_piece', 47700);
  perform tests.decide(v_piece, 'confirmed');
  perform tests.login(tests.jeweller());
  perform tests.decide(v_piece, 'flagged');
  perform tests.assert_eq((tests.balances(tests.job_a())).returned_fine_mg,
                          0::bigint, 'flagged return not counted');
  v_adj3 := tests.add_entry(tests.job_a(), 'adjustment', 47600, v_piece);
  perform tests.agree(v_adj3);
  b := tests.balances(tests.job_a());
  -- 47600 * 916 = 43601600 -> 43602
  perform tests.assert_eq(b.returned_pieces_fine_mg, 43602::bigint,
                          'adjustment counts as the kind it corrects');
  perform tests.assert_eq(b.returned_scrap_fine_mg, 0::bigint, 'no scrap');
  perform tests.assert_eq(b.issued_fine_mg, 45342::bigint, 'issue unchanged');

  -- What cannot be adjusted.
  perform tests.assert_raises(
    format('select tests.add_entry(%L, %L, 1000, %L)',
           tests.job_a(), 'adjustment', v_adj1),
    'only issue and return entries', 'adjusting an adjustment');
  perform tests.assert_raises(
    format('select tests.add_entry(%L, %L, 1000)', tests.job_a(), 'adjustment'),
    'an adjustment must correct an entry', 'adjustment without a target');
  perform tests.assert_raises(
    format('select tests.add_entry(%L, %L, 1000, %L)',
           tests.job_a(), 'issue', v_issue),
    'ledger_entries_adjustment_target', 'non-adjustment pointing at an entry');
  v_other := tests.new_job('B-1');
  perform tests.assert_raises(
    format('select tests.add_entry(%L, %L, 1000, %L)',
           v_other, 'adjustment', v_issue),
    'same job', 'adjusting an entry of another job');
end
$$;

rollback;
\echo 'PASS 50_adjustment'
