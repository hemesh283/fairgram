-- agent_notes: what the Lyzr agents said about a job (H4).
--
-- One row per answer from the reconcile explainer or the dispute mediator,
-- saved by the Edge Functions agent-reconcile and agent-dispute.
--
--   kind        'reconcile' (plain explanation of the balance) or
--               'dispute' (both positions and fair options)
--   language    'en', 'kn' or 'hi', the language the answer is written in
--   input_hash  SHA-256 (hex) of the exact input the agent was given. When
--               the numbers of the job are unchanged, the input is the same,
--               the hash matches, and the saved answer is reused instead of
--               paying Lyzr for the same answer again.
--   content     the agent's reply, already checked by the function
--
-- Like the ledger it is append-only: an answer is never changed or deleted.
-- A newer answer is simply a new row. Only the job's jeweller and karigar
-- can read it. The app cannot write it; only the Edge Functions can, as
-- service_role.
--
-- No gold maths here: the agents only explain numbers that job_balances
-- already produced.

create table public.agent_notes (
  id         uuid primary key default gen_random_uuid(),
  job_id     uuid not null references public.jobs (id),
  kind       text not null check (kind in ('reconcile', 'dispute')),
  language   text not null check (language in ('en', 'kn', 'hi')),
  input_hash text not null check (input_hash ~ '^[0-9a-f]{64}$'),
  content    jsonb not null check (jsonb_typeof(content) = 'object'),
  created_at timestamptz not null default now()
);

-- The functions look for "the newest note for this job, kind, language and
-- input".
create index agent_notes_lookup
  on public.agent_notes (job_id, kind, language, input_hash, created_at desc);

-- Append-only: no UPDATE, DELETE or TRUNCATE, for anyone (same trigger
-- function as the ledger).
create trigger agent_notes_append_only
  before update or delete or truncate on public.agent_notes
  for each statement execute function public.reject_change();

-- Start from nothing (Supabase grants everything on new tables), then allow
-- only: the two parties read; the Edge Functions read and add.
revoke all on public.agent_notes from anon, authenticated, service_role;
grant select on public.agent_notes to authenticated;
grant select, insert on public.agent_notes to service_role;

alter table public.agent_notes enable row level security;

create policy agent_notes_select on public.agent_notes
  for select to authenticated
  using (public.is_job_party(job_id));
