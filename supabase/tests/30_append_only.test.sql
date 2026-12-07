-- No UPDATE, DELETE or TRUNCATE on the ledger or confirmations, for the app
-- (privileges revoked) and even for the database owner (triggers).
begin;

do $$
declare
  v_entry uuid;
  v_table text;
begin
  perform tests.login(tests.jeweller());
  v_entry := tests.add_entry(tests.job_a(), 'issue', 50000);
  perform tests.decide(v_entry, 'confirmed');

  -- As the logged-in app user: refused for lack of privilege.
  foreach v_table in array array['ledger_entries', 'entry_confirmations'] loop
    perform tests.assert_raises(
      format('update %I set created_at = now()', v_table),
      'permission denied', 'app update ' || v_table);
    perform tests.assert_raises(
      format('delete from %I', v_table),
      'permission denied', 'app delete ' || v_table);
    perform tests.assert_raises(
      format('truncate %I', v_table),
      'permission denied', 'app truncate ' || v_table);
  end loop;

  -- The jeweller cannot change a job's wastage or purity after the fact.
  perform tests.assert_raises(
    format('update jobs set wastage_bp = 1000 where id = %L', tests.job_a()),
    'permission denied', 'app update jobs.wastage_bp');
  perform tests.assert_raises(
    format('update jobs set purity_ppt = 750 where id = %L', tests.job_a()),
    'permission denied', 'app update jobs.purity_ppt');

  -- As the owner (the SQL Editor, the service role): refused by trigger.
  perform tests.logout();
  foreach v_table in array array['ledger_entries', 'entry_confirmations'] loop
    perform tests.assert_raises(
      format('update %I set created_at = now()', v_table),
      'append-only', 'owner update ' || v_table);
    perform tests.assert_raises(
      format('delete from %I', v_table),
      'append-only', 'owner delete ' || v_table);
    -- Even a delete that matches no rows is refused.
    perform tests.assert_raises(
      format('delete from %I where false', v_table),
      'append-only', 'owner delete of no rows ' || v_table);
    perform tests.assert_raises(
      format('truncate %I cascade', v_table),
      'append-only', 'owner truncate ' || v_table);
  end loop;

  -- The rows are still there and unchanged.
  perform tests.assert_eq((select count(*) from ledger_entries), 1::bigint,
                          'entry still there');
  perform tests.assert_eq((select gross_mg from ledger_entries where id = v_entry),
                          50000::bigint, 'entry unchanged');
  perform tests.assert_eq((select count(*) from entry_confirmations), 1::bigint,
                          'confirmation still there');
end
$$;

rollback;
\echo 'PASS 30_append_only'
