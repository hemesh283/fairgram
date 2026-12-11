-- Rights for service_role, the role Edge Functions use (reset-demo first).
--
-- Why: our Supabase project does not give service_role any rights on new
-- tables, so reset-demo failed with "permission denied for table
-- relationships". (Older projects, and the test stand-in, grant everything.)
-- Like anon and authenticated in the first migration, service_role starts
-- from nothing here and gets only what the functions need. Later functions
-- (Lyzr, Sarvam) add their own grants in their own migrations.
--
-- service_role skips row level security, so these grants are the only
-- limit on it. The append-only triggers still apply: even with these
-- rights, no ledger entry or confirmation can be updated or deleted.

revoke all on public.profiles, public.relationships, public.jobs,
              public.ledger_entries, public.entry_confirmations,
              public.entry_status, public.job_balances
  from service_role;

-- reset-demo: find the demo pair, archive its jobs, make a fresh A-214.
grant select on public.relationships to service_role;
grant select, insert on public.jobs, public.ledger_entries,
                        public.entry_confirmations
  to service_role;
-- Archiving is the only change service_role may make to a job.
grant update (archived_at) on public.jobs to service_role;
