-- service_role (Edge Functions) can do exactly what reset-demo does, and
-- nothing more. The steps below are the same writes as
-- supabase/functions/reset-demo/index.ts, in the same order.
begin;

do $$
declare
  v_old_entry uuid;
  v_new_job   uuid;
  v_new_entry uuid;
  v_job       public.jobs;
  v_entry     public.ledger_entries;
  v_count     bigint;
  -- Ids read before switching role: service_role can't use the tests schema.
  v_jeweller  uuid := tests.jeweller();
  v_rel       uuid := tests.relationship_a();
begin
  -- Starting point: A-214 with an agreed issue (as after a demo run).
  perform tests.login(tests.jeweller());
  v_old_entry := tests.add_entry(tests.job_a(), 'issue', 50000);
  perform tests.agree(v_old_entry);

  -- Now act as service_role, with nobody logged in, like an Edge Function.
  perform set_config('request.jwt.claims', '', true);
  perform set_config('role', 'service_role', true);

  -- 1. Find the pair.
  select count(*) into v_count from public.relationships
  where v_jeweller in (jeweller_id, karigar_id);

  -- 2. Archive the live jobs.
  update public.jobs set archived_at = now()
  where relationship_id = v_rel and archived_at is null;

  -- 3. A fresh A-214 (wastage left out: copied from the relationship).
  insert into public.jobs
    (relationship_id, code, description, purity_ppt, due_date, occasion_date)
  values (v_rel, 'A-214', 'Bridal necklace', 916,
          current_date + 7, current_date + 14)
  returning id into v_new_job;

  insert into public.ledger_entries (job_id, kind, gross_mg, note, created_by)
  values (v_new_job, 'issue', 50000, '50.000 g of 22K for the bridal necklace',
          v_jeweller)
  returning id into v_new_entry;

  insert into public.entry_confirmations (entry_id, party_id, decision, channel)
  values (v_new_entry, v_jeweller, 'confirmed', 'app');

  -- Back to the owner to check the result.
  perform set_config('role', 'none', true);
  perform tests.assert_eq(v_count, 1::bigint, 'service_role finds the pair');

  perform tests.assert_eq(
    (select archived_at is not null from public.jobs where id = tests.job_a()),
    true, 'old A-214 archived');
  perform tests.assert_eq(
    (select count(*) from public.ledger_entries where job_id = tests.job_a()),
    1::bigint, 'old entry still there');
  perform tests.assert_eq(
    (select count(*) from public.entry_confirmations where entry_id = v_old_entry),
    2::bigint, 'old confirmations still there');

  select * into v_job from public.jobs where id = v_new_job;
  perform tests.assert_eq(v_job.code, 'A-214', 'new job code');
  perform tests.assert_eq(v_job.wastage_bp, 300, 'new job wastage 3%');
  perform tests.assert_eq(v_job.archived_at, null::timestamptz, 'new job live');

  select * into v_entry from public.ledger_entries where id = v_new_entry;
  perform tests.assert_eq(v_entry.entry_no, 1, 'new entry #1');
  perform tests.assert_eq(v_entry.fine_mg, 45800::bigint, 'new entry fine 45800');
  perform tests.assert_eq(v_entry.created_by, tests.jeweller(), 'made by the jeweller');
  perform tests.assert_eq(
    (select count(*) from public.entry_status
     where entry_id = v_new_entry and jeweller_decision = 'confirmed'
       and karigar_decision is null),
    1::bigint, 'jeweller confirmed, karigar still to confirm');
end
$$;

-- What service_role may NOT do: everything else stays refused.
do $$
begin
  perform tests.assert_eq(
    has_table_privilege('service_role', 'public.profiles', 'select'),
    false, 'service_role: no profiles');
  perform tests.assert_eq(
    has_table_privilege('service_role', 'public.jobs', 'delete'),
    false, 'service_role: cannot delete jobs');
  perform tests.assert_eq(
    has_column_privilege('service_role', 'public.jobs', 'purity_ppt', 'update'),
    false, 'service_role: cannot change a job''s purity');
  perform tests.assert_eq(
    has_column_privilege('service_role', 'public.jobs', 'wastage_bp', 'update'),
    false, 'service_role: cannot change a job''s wastage');
  perform tests.assert_eq(
    has_table_privilege('service_role', 'public.ledger_entries', 'update'),
    false, 'service_role: cannot update entries');
  perform tests.assert_eq(
    has_table_privilege('service_role', 'public.ledger_entries', 'delete'),
    false, 'service_role: cannot delete entries');
  perform tests.assert_eq(
    has_table_privilege('service_role', 'public.entry_confirmations', 'delete'),
    false, 'service_role: cannot delete confirmations');
  perform tests.assert_eq(
    has_table_privilege('service_role', 'public.relationships', 'update'),
    false, 'service_role: cannot change a relationship');
end
$$;

\echo 'PASS 80_service_role'
rollback;
