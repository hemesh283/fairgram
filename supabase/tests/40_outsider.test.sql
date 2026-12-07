-- Someone who is not one of a job's two parties sees nothing of it and can
-- do nothing to it.
begin;

do $$
declare
  v_entry uuid;
begin
  -- The demo pair have an entry, one confirmation and a balance.
  perform tests.login(tests.jeweller());
  v_entry := tests.add_entry(tests.job_a(), 'issue', 50000);
  perform tests.decide(v_entry, 'confirmed');

  -- The karigar sees his full account.
  perform tests.login(tests.karigar());
  perform tests.assert_eq((select count(*) from jobs where id = tests.job_a()),
                          1::bigint, 'karigar sees the job');
  perform tests.assert_eq((select count(*) from ledger_entries), 1::bigint,
                          'karigar sees the entry');
  perform tests.assert_eq((select count(*) from entry_confirmations), 1::bigint,
                          'karigar sees the jeweller''s confirmation');
  perform tests.assert_eq((select count(*) from profiles), 2::bigint,
                          'karigar sees himself and his jeweller');

  -- The outsider (a jeweller from another shop) sees none of it.
  perform tests.login(tests.outsider());
  perform tests.assert_eq(
    (select count(*) from profiles
     where id in (tests.jeweller(), tests.karigar())), 0::bigint,
    'outsider: no profiles of the pair');
  perform tests.assert_eq(
    (select count(*) from relationships where id = tests.relationship_a()),
    0::bigint, 'outsider: no relationship');
  perform tests.assert_eq((select count(*) from jobs where id = tests.job_a()),
                          0::bigint, 'outsider: no job');
  perform tests.assert_eq((select count(*) from ledger_entries), 0::bigint,
                          'outsider: no entries');
  perform tests.assert_eq((select count(*) from entry_confirmations), 0::bigint,
                          'outsider: no confirmations');
  perform tests.assert_eq(
    (select count(*) from entry_status where job_id = tests.job_a()),
    0::bigint, 'outsider: no entry status');
  perform tests.assert_eq(
    (select count(*) from job_balances where job_id = tests.job_a()),
    0::bigint, 'outsider: no balances');

  -- ...and cannot add an entry, confirm one, open a job or check the chain.
  perform tests.assert_raises(
    format('select tests.add_entry(%L, %L, 1000)', tests.job_a(), 'issue'),
    'only the job''s jeweller or karigar', 'outsider adds an entry');
  perform tests.assert_raises(
    format('select tests.decide(%L, %L)', v_entry, 'confirmed'),
    'only the job''s jeweller or karigar', 'outsider confirms');
  perform tests.assert_raises(
    format('insert into jobs (relationship_id, code, purity_ppt)
            values (%L, %L, 916)', tests.relationship_a(), 'X-1'),
    'row-level security', 'outsider opens a job for the pair');
  perform tests.assert_raises(
    format('select * from verify_job_chain(%L)', tests.job_a()),
    'not your job', 'outsider checks the chain');

  -- Nothing was added.
  perform tests.logout();
  perform tests.assert_eq((select count(*) from ledger_entries), 1::bigint,
                          'still one entry');
  perform tests.assert_eq((select count(*) from entry_confirmations), 1::bigint,
                          'still one confirmation');

  -- Even without row level security (owner, service role), a confirmation
  -- from someone outside the job is refused.
  perform tests.assert_raises(
    format('insert into entry_confirmations (entry_id, party_id, decision)
            values (%L, %L, %L)', v_entry, tests.outsider(), 'confirmed'),
    'only the job''s jeweller or karigar', 'owner inserts outsider confirmation');
  perform tests.assert_raises(
    format('insert into ledger_entries (job_id, kind, gross_mg, created_by)
            values (%L, %L, 1000, %L)', tests.job_a(), 'issue', tests.outsider()),
    'only the job''s jeweller or karigar', 'owner inserts outsider entry');

  -- Not logged in at all (anon): no access to any table.
  perform set_config('role', 'anon', true);
  perform tests.assert_raises('select count(*) from ledger_entries',
                              'permission denied', 'anon reads entries');
  perform tests.assert_raises('select count(*) from job_balances',
                              'permission denied', 'anon reads balances');
  perform tests.assert_raises('select count(*) from profiles',
                              'permission denied', 'anon reads profiles');
end
$$;

rollback;
\echo 'PASS 40_outsider'
