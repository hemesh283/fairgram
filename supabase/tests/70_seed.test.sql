-- supabase/seed.sql: makes exactly the demo starting point, and is safe to
-- run twice. (Its "Demo users missing" message was checked by hand; psql
-- cannot catch an error from an included file.)
begin;

-- The two demo logins, as created in the dashboard.
insert into auth.users (email) values
  ('jeweller@demo.fairgram.test'),
  ('karigar@demo.fairgram.test');

\ir ../seed.sql
\ir ../seed.sql

do $$
declare
  v_jeweller uuid := (select id from auth.users
                      where email = 'jeweller@demo.fairgram.test');
  v_karigar  uuid := (select id from auth.users
                      where email = 'karigar@demo.fairgram.test');
  v_job      public.jobs;
  v_entry    public.ledger_entries;
  v_status   public.entry_status;
begin
  perform tests.assert_eq((select language from public.profiles where id = v_karigar),
                          'kn', 'karigar speaks Kannada');
  perform tests.assert_eq((select role::text from public.profiles where id = v_jeweller),
                          'jeweller', 'jeweller role');

  -- Running it twice made one of each.
  select j.* into v_job
  from public.jobs j
  join public.relationships r on r.id = j.relationship_id
  where r.jeweller_id = v_jeweller and r.karigar_id = v_karigar;
  perform tests.assert_eq(
    (select count(*) from public.relationships where jeweller_id = v_jeweller),
    1::bigint, 'one relationship');
  perform tests.assert_eq(
    (select count(*) from public.ledger_entries where job_id = v_job.id),
    1::bigint, 'one entry');

  perform tests.assert_eq(v_job.code, 'A-214', 'job code');
  perform tests.assert_eq(v_job.purity_ppt, 916, 'job purity 22K');
  perform tests.assert_eq(v_job.wastage_bp, 300, 'job wastage 3%');

  select * into v_entry from public.ledger_entries where job_id = v_job.id;
  perform tests.assert_eq(v_entry.entry_no, 1, 'entry #1');
  perform tests.assert_eq(v_entry.kind::text, 'issue', 'issue');
  perform tests.assert_eq(v_entry.gross_mg, 50000::bigint, '50.000 g');
  perform tests.assert_eq(v_entry.fine_mg, 45800::bigint, 'fine 45800');
  perform tests.assert_eq(v_entry.created_by, v_jeweller, 'made by the jeweller');

  -- Confirmed by the jeweller only: waiting for the karigar, not counted.
  select * into v_status from public.entry_status where entry_id = v_entry.id;
  perform tests.assert_eq(v_status.jeweller_decision::text, 'confirmed',
                          'jeweller confirmed');
  perform tests.assert_eq(v_status.karigar_decision::text, null::text,
                          'karigar not yet');
  perform tests.assert_eq(v_status.status, 'pending', 'pending');
  perform tests.assert_eq(
    (select issued_fine_mg from public.job_balances where job_id = v_job.id),
    0::bigint, 'not counted until the karigar confirms');

  -- The karigar, logged in, sees it and can confirm it; then it counts.
  perform tests.login(v_karigar);
  perform tests.assert_eq(
    (select count(*) from public.verify_job_chain(v_job.id)), 0::bigint,
    'chain intact');
  perform tests.decide(v_entry.id, 'confirmed');
  perform tests.assert_eq(
    (select issued_fine_mg from public.job_balances where job_id = v_job.id),
    45800::bigint, 'counted once the karigar confirms');
end
$$;

rollback;
\echo 'PASS 70_seed'
