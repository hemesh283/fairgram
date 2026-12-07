-- The hash chain: a clean chain verifies; a row changed or removed behind
-- the triggers' back is found.
begin;

do $$
declare
  e1      ledger_entries;
  e2      ledger_entries;
  e3      ledger_entries;
  v_e4    uuid;
  v_job   uuid;
  v_count bigint;
  r       record;
begin
  -- (Each new id goes into a variable first: a function that inserts must
  -- not sit in a WHERE clause, where it could run once per row.)
  perform tests.login(tests.jeweller());
  v_e4 := tests.add_entry(tests.job_a(), 'issue', 50000);
  select * into e1 from ledger_entries where id = v_e4;
  perform tests.login(tests.karigar());
  v_e4 := tests.add_entry(tests.job_a(), 'return_piece', 47700);
  select * into e2 from ledger_entries where id = v_e4;
  v_e4 := tests.add_entry(tests.job_a(), 'return_scrap', 550);
  select * into e3 from ledger_entries where id = v_e4;

  -- Numbered 1, 2, 3 and linked.
  perform tests.assert_eq(array[e1.entry_no, e2.entry_no, e3.entry_no],
                          array[1, 2, 3], 'entry numbers');
  perform tests.assert_eq(e1.prev_hash, repeat('0', 64), 'first links to zeros');
  perform tests.assert_eq(e2.prev_hash, e1.hash, '2 links to 1');
  perform tests.assert_eq(e3.prev_hash, e2.hash, '3 links to 2');
  perform tests.assert_eq(length(e1.hash), 64, 'hash is 64 hex characters');
  perform tests.assert_eq(e1.hash, ledger_entry_hash(e1), 'hash recomputes');

  -- A clean chain verifies, for either party.
  perform tests.assert_eq(
    (select count(*) from verify_job_chain(tests.job_a())), 0::bigint,
    'clean chain (karigar)');
  perform tests.login(tests.jeweller());
  perform tests.assert_eq(
    (select count(*) from verify_job_chain(tests.job_a())), 0::bigint,
    'clean chain (jeweller)');

  -- What the app sends for the database-set fields is ignored.
  insert into ledger_entries
    (job_id, kind, gross_mg, entry_no, created_by, created_at, prev_hash, hash)
  values (tests.job_a(), 'issue', 1000, 99, tests.karigar(),
          '2000-01-01', 'fake', 'fake')
  returning id into v_e4;
  select * into r from ledger_entries where id = v_e4;
  perform tests.assert_eq(r.entry_no, 4, 'entry_no set by database');
  perform tests.assert_eq(r.created_by, tests.jeweller(), 'created_by set by database');
  perform tests.assert_eq(r.created_at, now(), 'created_at set by database');
  perform tests.assert_eq(r.prev_hash, e3.hash, 'prev_hash set by database');
  perform tests.assert_eq(r.hash = 'fake', false, 'hash set by database');
  perform tests.assert_eq(
    (select count(*) from verify_job_chain(tests.job_a())), 0::bigint,
    'still clean after 4 entries');

  -- Tamper: as the owner, switch off the append-only trigger and change
  -- entry #2's weight (the finale demo).
  perform tests.logout();
  alter table ledger_entries disable trigger ledger_entries_append_only;
  update ledger_entries set gross_mg = 49000 where id = e2.id;
  alter table ledger_entries enable trigger ledger_entries_append_only;

  perform tests.login(tests.karigar());
  select count(*) into v_count from verify_job_chain(tests.job_a());
  perform tests.assert_eq(v_count, 1::bigint, 'exactly one tampered entry');
  select * into r from verify_job_chain(tests.job_a());
  perform tests.assert_eq(r.entry_no, 2, 'entry #2 is reported');
  perform tests.assert_eq(r.problem, 'changed after it was saved', 'problem text');

  -- A smarter tamper also rewrites #2's hash: then #3's link breaks.
  perform tests.logout();
  alter table ledger_entries disable trigger ledger_entries_append_only;
  update ledger_entries set hash = ledger_entry_hash(ledger_entries)
  where id = e2.id;
  alter table ledger_entries enable trigger ledger_entries_append_only;

  perform tests.login(tests.karigar());
  select * into r from verify_job_chain(tests.job_a());
  perform tests.assert_eq(r.entry_no, 3, 'rewritten hash: #3 is reported');
  perform tests.assert_eq(r.problem, 'link to the previous entry is broken',
                          'rewritten hash: problem text');

  -- A removed entry is found too (on a fresh job, entries unconfirmed).
  perform tests.login(tests.jeweller());
  v_job := tests.new_job('B-1');
  perform tests.add_entry(v_job, 'issue', 1000);
  perform tests.add_entry(v_job, 'issue', 2000);
  perform tests.add_entry(v_job, 'issue', 3000);
  perform tests.logout();
  alter table ledger_entries disable trigger ledger_entries_append_only;
  delete from ledger_entries where job_id = v_job and entry_no = 2;
  alter table ledger_entries enable trigger ledger_entries_append_only;

  perform tests.login(tests.jeweller());
  perform tests.assert_eq(
    (select array_agg(problem order by problem)
     from verify_job_chain(v_job) where entry_no = 3),
    array['an entry before this one is missing',
          'link to the previous entry is broken'],
    'removed entry #2 is found at #3');
end
$$;

rollback;
\echo 'PASS 60_hash_chain'
