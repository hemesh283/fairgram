-- FairGram demo data.
--
-- Before running this, create the two demo logins in the Supabase dashboard
-- (Authentication -> Users -> Add user -> Create new user):
--   jeweller@demo.fairgram.test
--   karigar@demo.fairgram.test
-- Then run this whole file in the SQL Editor. It is safe to run again: it
-- adds only what is missing.
--
-- What it makes:
--   - a profile for each (the karigar's language is Kannada, kn)
--   - their relationship: 3% wastage (300 basis points), labour Rs 500 per gram
--   - job A-214, 22K (916), due in 7 days, occasion in 14 days
--   - entry #1: 50.000 g of 22K issued, confirmed by the jeweller only, so it
--     waits for the karigar to confirm (the first thing the demo shows)
--
-- Runs as the database owner with nobody logged in, so created_by and
-- party_id are given here; the ledger triggers still check that both are
-- parties to the job.

do $$
declare
  v_jeweller     uuid;
  v_karigar      uuid;
  v_relationship uuid;
  v_job          uuid;
  v_entry        uuid;
begin
  select id into v_jeweller from auth.users
  where email = 'jeweller@demo.fairgram.test';
  select id into v_karigar from auth.users
  where email = 'karigar@demo.fairgram.test';
  if v_jeweller is null or v_karigar is null then
    raise exception 'Demo users missing. Create jeweller@demo.fairgram.test and karigar@demo.fairgram.test under Authentication -> Users first, then run this again.';
  end if;

  insert into public.profiles (id, role, name, phone, language) values
    (v_jeweller, 'jeweller', 'Suresh (Demo Jewellers)', null, 'en'),
    (v_karigar,  'karigar',  'Manjunath (Demo Karigar)', null, 'kn')
  on conflict (id) do nothing;

  insert into public.relationships
    (jeweller_id, karigar_id, default_wastage_bp, labour_rate_paise_per_g)
  values (v_jeweller, v_karigar, 300, 50000)
  on conflict (jeweller_id, karigar_id) do nothing;

  select id into v_relationship from public.relationships
  where jeweller_id = v_jeweller and karigar_id = v_karigar;

  -- Job A-214, unless a live (not archived) one already exists.
  select id into v_job from public.jobs
  where relationship_id = v_relationship and code = 'A-214'
    and archived_at is null;

  if v_job is null then
    insert into public.jobs
      (relationship_id, code, description, purity_ppt, due_date, occasion_date)
    values
      (v_relationship, 'A-214', 'Bridal necklace', 916,
       current_date + 7, current_date + 14)
    returning id into v_job;   -- wastage_bp is copied from the relationship
  end if;

  -- Entry #1, only on a job that has no entries yet.
  if not exists (select 1 from public.ledger_entries where job_id = v_job) then
    insert into public.ledger_entries (job_id, kind, gross_mg, note, created_by)
    values (v_job, 'issue', 50000, '50.000 g of 22K for the bridal necklace',
            v_jeweller)
    returning id into v_entry;

    insert into public.entry_confirmations (entry_id, party_id, decision, channel)
    values (v_entry, v_jeweller, 'confirmed', 'app');
  end if;
end
$$;
