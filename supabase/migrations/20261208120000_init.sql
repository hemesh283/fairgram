-- FairGram: initial schema.
--
-- A two-party gold ledger. Every handover of gold is one row in
-- ledger_entries; it counts only when both the jeweller and the karigar
-- have confirmed it (entry_confirmations). Both tables are append-only and
-- each job's entries form a SHA-256 hash chain, so a changed row is found.
--
-- Units (see CLAUDE.md), all whole numbers:
--   weight  milligrams         47.700 g -> 47700
--   purity  parts per thousand 22K      -> 916
--   wastage basis points       3%       -> 300
--   money   paise              Rs 12.50 -> 1250
--
-- The arithmetic here must match app/lib/core/weight_engine.dart exactly:
--   fine      = ((gross_mg - stone_mg) * purity_ppt + 500) / 1000   per entry
--   allowance = (issued_fine_mg * wastage_bp + 5000) / 10000
--   loss      = issued - returned
--   excess    = loss - allowance when loss > allowance, else 0   (rule A)
-- All values are >= 0 where we divide, so Postgres integer "/" rounds the
-- same way as Dart's "~/".

-- ---------------------------------------------------------------------------
-- Types
-- ---------------------------------------------------------------------------

create type public.user_role as enum ('jeweller', 'karigar');

create type public.entry_kind as enum (
  'issue',         -- gold given to the karigar
  'return_piece',  -- finished pieces back
  'return_scrap',  -- scrap / filings back
  'adjustment',    -- corrected values for an earlier entry
  'settlement',    -- agreed settlement of a job (money, no weight)
  'payment'        -- labour paid (money, no weight)
);

create type public.decision as enum ('confirmed', 'flagged');

create type public.channel as enum ('app', 'whatsapp', 'ivr');

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------

-- One row per person, linked to their Supabase login (auth.users).
create table public.profiles (
  id         uuid primary key references auth.users (id) on delete cascade,
  role       public.user_role not null,
  name       text not null,
  phone      text,
  language   text not null default 'en' check (language in ('en', 'kn', 'hi')),
  created_at timestamptz not null default now()
);

-- A jeweller and a karigar who work together.
create table public.relationships (
  id                      uuid primary key default gen_random_uuid(),
  jeweller_id             uuid not null references public.profiles (id),
  karigar_id              uuid not null references public.profiles (id),
  default_wastage_bp      integer not null default 0
                            check (default_wastage_bp between 0 and 10000),
  labour_rate_paise_per_g bigint not null default 0
                            check (labour_rate_paise_per_g >= 0),
  created_at              timestamptz not null default now(),
  unique (jeweller_id, karigar_id),
  check (jeweller_id <> karigar_id)
);

-- One piece of job-work. archived_at is set by "Reset demo" instead of
-- deleting anything.
create table public.jobs (
  id              uuid primary key default gen_random_uuid(),
  relationship_id uuid not null references public.relationships (id),
  code            text not null check (length(code) between 1 and 20),
  description     text not null default '',
  purity_ppt      integer not null check (purity_ppt between 1 and 1000),
  wastage_bp      integer not null check (wastage_bp between 0 and 10000),
  due_date        date,
  occasion_date   date,
  status          text not null default 'open'
                    check (status in ('open', 'returned', 'settled')),
  created_at      timestamptz not null default now(),
  archived_at     timestamptz
);

-- A job code is unique among a pair's live jobs; archived jobs free it.
create unique index jobs_code_live
  on public.jobs (relationship_id, code)
  where archived_at is null;

-- The ledger. Append-only. entry_no, created_by, created_at, prev_hash and
-- hash are set by the trigger below; whatever the client sends is replaced.
create table public.ledger_entries (
  id                uuid primary key default gen_random_uuid(),
  job_id            uuid not null references public.jobs (id),
  entry_no          integer not null,
  kind              public.entry_kind not null,
  gross_mg          bigint check (gross_mg >= 0),
  stone_mg          bigint not null default 0 check (stone_mg >= 0),
  purity_ppt        integer check (purity_ppt between 1 and 1000),
  fine_mg           bigint generated always as
                      (((gross_mg - stone_mg) * purity_ppt + 500) / 1000) stored,
  amount_paise      bigint check (amount_paise >= 0),
  photo_path        text,
  note              text,
  corrects_entry_id uuid references public.ledger_entries (id),
  created_by        uuid not null references public.profiles (id),
  created_at        timestamptz not null,
  prev_hash         text not null,
  hash              text not null,
  unique (job_id, entry_no),
  check (stone_mg <= gross_mg),
  -- Weighed kinds carry a weight and purity; money kinds carry an amount.
  constraint ledger_entries_shape check (
    case
      when kind in ('issue', 'return_piece', 'return_scrap', 'adjustment')
        then gross_mg is not null and purity_ppt is not null
             and amount_paise is null
      else gross_mg is null and purity_ppt is null and amount_paise is not null
    end
  ),
  -- Only adjustments point at another entry, and they always do.
  constraint ledger_entries_adjustment_target check (
    (kind = 'adjustment') = (corrects_entry_id is not null)
  )
);

create index ledger_entries_corrects on public.ledger_entries (corrects_entry_id);

-- Each party's decision on an entry. Append-only; one per party per entry.
create table public.entry_confirmations (
  id         uuid primary key default gen_random_uuid(),
  entry_id   uuid not null references public.ledger_entries (id),
  party_id   uuid not null references public.profiles (id),
  decision   public.decision not null,
  channel    public.channel not null default 'app',
  comment    text,
  created_at timestamptz not null default now(),
  unique (entry_id, party_id)
);

-- ---------------------------------------------------------------------------
-- Helpers used by row level security. security definer so they can look at
-- jobs and relationships without going through RLS again (which would loop).
-- ---------------------------------------------------------------------------

create function public.is_relationship_party(p_relationship_id uuid)
returns boolean
language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1 from public.relationships r
    where r.id = p_relationship_id
      and (select auth.uid()) in (r.jeweller_id, r.karigar_id)
  );
$$;

create function public.is_job_party(p_job_id uuid)
returns boolean
language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1
    from public.jobs j
    join public.relationships r on r.id = j.relationship_id
    where j.id = p_job_id
      and (select auth.uid()) in (r.jeweller_id, r.karigar_id)
  );
$$;

create function public.is_entry_party(p_entry_id uuid)
returns boolean
language sql stable security definer set search_path = ''
as $$
  select public.is_job_party(
    (select e.job_id from public.ledger_entries e where e.id = p_entry_id)
  );
$$;

-- True when the logged-in user and p_profile_id work together.
create function public.shares_relationship(p_profile_id uuid)
returns boolean
language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1 from public.relationships r
    where (r.jeweller_id = (select auth.uid()) and r.karigar_id = p_profile_id)
       or (r.karigar_id = (select auth.uid()) and r.jeweller_id = p_profile_id)
  );
$$;

-- ---------------------------------------------------------------------------
-- Relationship and job triggers
-- ---------------------------------------------------------------------------

-- jeweller_id must be a jeweller and karigar_id a karigar.
create function public.relationships_check_roles()
returns trigger
language plpgsql security definer set search_path = ''
as $$
begin
  if (select p.role from public.profiles p where p.id = new.jeweller_id)
       is distinct from 'jeweller' then
    raise exception 'relationship: % is not a jeweller', new.jeweller_id;
  end if;
  if (select p.role from public.profiles p where p.id = new.karigar_id)
       is distinct from 'karigar' then
    raise exception 'relationship: % is not a karigar', new.karigar_id;
  end if;
  return new;
end;
$$;

create trigger relationships_check_roles
  before insert or update on public.relationships
  for each row execute function public.relationships_check_roles();

-- A new job takes the pair's default wastage unless one is given.
create function public.jobs_default_wastage()
returns trigger
language plpgsql security definer set search_path = ''
as $$
begin
  if new.wastage_bp is null then
    select r.default_wastage_bp into new.wastage_bp
    from public.relationships r where r.id = new.relationship_id;
  end if;
  return new;
end;
$$;

create trigger jobs_default_wastage
  before insert on public.jobs
  for each row execute function public.jobs_default_wastage();

-- ---------------------------------------------------------------------------
-- Hash chain
-- ---------------------------------------------------------------------------

-- The SHA-256 (hex) of a fixed text form of an entry. Every field is quoted
-- with quote_nullable, so a "|" inside a note cannot be mistaken for a
-- separator, and NULL is written as NULL. created_at is written in UTC so
-- the result does not depend on the session's time zone. fine_mg is left out
-- because it is computed from gross, stone and purity, which are included.
-- Changing this function breaks every existing hash: add a 'v2' instead.
create function public.ledger_entry_hash(e public.ledger_entries)
returns text
language sql immutable set search_path = ''
as $$
  select encode(sha256(convert_to(concat_ws('|',
    'v1',
    quote_nullable(e.id),
    quote_nullable(e.job_id),
    quote_nullable(e.entry_no),
    quote_nullable(e.kind),
    quote_nullable(e.gross_mg),
    quote_nullable(e.stone_mg),
    quote_nullable(e.purity_ppt),
    quote_nullable(e.amount_paise),
    quote_nullable(e.photo_path),
    quote_nullable(e.note),
    quote_nullable(e.corrects_entry_id),
    quote_nullable(e.created_by),
    quote_nullable(to_char(e.created_at at time zone 'UTC',
                           'YYYY-MM-DD"T"HH24:MI:SS.US"Z"')),
    quote_nullable(e.prev_hash)
  ), 'UTF8')), 'hex');
$$;

-- Runs before every new entry: checks it, numbers it and links it into the
-- job's chain. Locks the job row so two entries for one job are chained one
-- after the other, never both onto the same previous entry.
create function public.ledger_entries_before_insert()
returns trigger
language plpgsql security definer set search_path = ''
as $$
declare
  v_job       public.jobs%rowtype;
  v_rel       public.relationships%rowtype;
  v_target    public.ledger_entries%rowtype;
  v_prev_no   integer;
  v_prev_hash text;
begin
  select * into v_job from public.jobs where id = new.job_id for update;
  if not found then
    raise exception 'ledger: job % does not exist', new.job_id;
  end if;
  if v_job.archived_at is not null then
    raise exception 'ledger: job % is archived', v_job.code;
  end if;
  select * into v_rel from public.relationships where id = v_job.relationship_id;

  -- Who made it: the logged-in user. With no login (SQL Editor, seed) the
  -- given created_by is kept. Either way it must be one of the two parties.
  if auth.uid() is not null then
    new.created_by := auth.uid();
  end if;
  if new.created_by is null
     or new.created_by not in (v_rel.jeweller_id, v_rel.karigar_id) then
    raise exception 'ledger: only the job''s jeweller or karigar can add entries';
  end if;

  -- Weighed entries default to the job's purity.
  if new.kind in ('issue', 'return_piece', 'return_scrap', 'adjustment')
     and new.purity_ppt is null then
    new.purity_ppt := v_job.purity_ppt;
  end if;

  -- An adjustment corrects a weighed entry of the same job. To correct an
  -- adjustment, add another adjustment of the original entry.
  if new.kind = 'adjustment' then
    select * into v_target
    from public.ledger_entries where id = new.corrects_entry_id;
    if not found or v_target.job_id <> new.job_id then
      raise exception 'ledger: an adjustment must correct an entry of the same job';
    end if;
    if v_target.kind not in ('issue', 'return_piece', 'return_scrap') then
      raise exception 'ledger: only issue and return entries can be adjusted';
    end if;
  end if;

  select e.entry_no, e.hash into v_prev_no, v_prev_hash
  from public.ledger_entries e
  where e.job_id = new.job_id
  order by e.entry_no desc
  limit 1;

  new.entry_no   := coalesce(v_prev_no, 0) + 1;
  new.prev_hash  := coalesce(v_prev_hash, repeat('0', 64));
  new.created_at := now();
  new.hash       := public.ledger_entry_hash(new);
  return new;
end;
$$;

create trigger ledger_entries_before_insert
  before insert on public.ledger_entries
  for each row execute function public.ledger_entries_before_insert();

-- A confirmation comes from the logged-in user, who must be the job's
-- jeweller or karigar, and the job must not be archived.
create function public.entry_confirmations_before_insert()
returns trigger
language plpgsql security definer set search_path = ''
as $$
declare
  v_job public.jobs%rowtype;
  v_rel public.relationships%rowtype;
begin
  select j.* into v_job
  from public.ledger_entries e
  join public.jobs j on j.id = e.job_id
  where e.id = new.entry_id;
  if not found then
    raise exception 'confirmation: entry % does not exist', new.entry_id;
  end if;
  if v_job.archived_at is not null then
    raise exception 'confirmation: job % is archived', v_job.code;
  end if;
  select * into v_rel from public.relationships where id = v_job.relationship_id;

  if auth.uid() is not null then
    new.party_id := auth.uid();
  end if;
  if new.party_id is null
     or new.party_id not in (v_rel.jeweller_id, v_rel.karigar_id) then
    raise exception 'confirmation: only the job''s jeweller or karigar can confirm or flag';
  end if;

  new.created_at := now();
  return new;
end;
$$;

create trigger entry_confirmations_before_insert
  before insert on public.entry_confirmations
  for each row execute function public.entry_confirmations_before_insert();

-- ---------------------------------------------------------------------------
-- Append-only: no UPDATE, DELETE or TRUNCATE, for anyone.
-- Statement-level, so even a change that matches no rows is refused.
-- (The tamper demo disables ledger_entries_append_only as the database
-- owner, edits a row, and shows verify_job_chain catching it.)
-- ---------------------------------------------------------------------------

create function public.reject_change()
returns trigger
language plpgsql set search_path = ''
as $$
begin
  raise exception '% is append-only: % is not allowed', tg_table_name, tg_op
    using hint = 'Add an adjustment entry instead.';
end;
$$;

create trigger ledger_entries_append_only
  before update or delete or truncate on public.ledger_entries
  for each statement execute function public.reject_change();

create trigger entry_confirmations_append_only
  before update or delete or truncate on public.entry_confirmations
  for each statement execute function public.reject_change();

-- ---------------------------------------------------------------------------
-- Views. security_invoker: they run with the reader's rights, so row level
-- security on the tables underneath still applies.
-- ---------------------------------------------------------------------------

-- Each entry's two decisions. agreed = both parties confirmed.
create view public.entry_status
with (security_invoker = true)
as
select
  e.id        as entry_id,
  e.job_id,
  e.entry_no,
  e.kind,
  jc.decision as jeweller_decision,
  kc.decision as karigar_decision,
  case
    when jc.decision = 'flagged' or kc.decision = 'flagged' then 'flagged'
    when jc.decision = 'confirmed' and kc.decision = 'confirmed' then 'agreed'
    else 'pending'
  end         as status,
  coalesce(jc.decision = 'confirmed' and kc.decision = 'confirmed', false)
              as agreed
from public.ledger_entries e
join public.jobs j          on j.id = e.job_id
join public.relationships r on r.id = j.relationship_id
left join public.entry_confirmations jc
  on jc.entry_id = e.id and jc.party_id = r.jeweller_id
left join public.entry_confirmations kc
  on kc.entry_id = e.id and kc.party_id = r.karigar_id;

-- The numbers for every job, from agreed entries only.
-- An agreed adjustment replaces the entry it corrects (the newest agreed
-- adjustment wins) and counts as that entry's kind. A pending or flagged
-- adjustment changes nothing.
create view public.job_balances
with (security_invoker = true)
as
with agreed as (
  select e.*
  from public.ledger_entries e
  join public.entry_status s on s.entry_id = e.id
  where s.agreed
),
latest_adjustment as (
  select distinct on (a.corrects_entry_id)
    a.corrects_entry_id, a.id as adjustment_id
  from agreed a
  where a.kind = 'adjustment'
  order by a.corrects_entry_id, a.entry_no desc
),
effective as (
  -- agreed issue and return entries that no agreed adjustment replaces
  select o.job_id, o.kind, o.fine_mg
  from agreed o
  where o.kind in ('issue', 'return_piece', 'return_scrap')
    and not exists (
      select 1 from latest_adjustment la where la.corrects_entry_id = o.id)
  union all
  -- the newest agreed adjustment of an entry, counted as that entry's kind
  select a.job_id, t.kind, a.fine_mg
  from latest_adjustment la
  join agreed a                on a.id = la.adjustment_id
  join public.ledger_entries t on t.id = la.corrects_entry_id
),
sums as (
  select
    j.id as job_id,
    j.wastage_bp,
    coalesce(sum(ef.fine_mg) filter (where ef.kind = 'issue'), 0)::bigint
      as issued_fine_mg,
    coalesce(sum(ef.fine_mg) filter (where ef.kind = 'return_piece'), 0)::bigint
      as returned_pieces_fine_mg,
    coalesce(sum(ef.fine_mg) filter (where ef.kind = 'return_scrap'), 0)::bigint
      as returned_scrap_fine_mg
  from public.jobs j
  left join effective ef on ef.job_id = j.id
  group by j.id, j.wastage_bp
),
calc as (
  select
    s.*,
    s.returned_pieces_fine_mg + s.returned_scrap_fine_mg   as returned_fine_mg,
    (s.issued_fine_mg * s.wastage_bp + 5000) / 10000       as allowance_mg
  from sums s
)
select
  c.job_id,
  c.wastage_bp,
  c.issued_fine_mg,
  c.returned_pieces_fine_mg,
  c.returned_scrap_fine_mg,
  c.returned_fine_mg,
  c.issued_fine_mg - c.returned_fine_mg as loss_mg,
  c.allowance_mg,
  case
    when c.issued_fine_mg - c.returned_fine_mg > c.allowance_mg
      then c.issued_fine_mg - c.returned_fine_mg - c.allowance_mg
    else 0
  end::bigint                                         as excess_mg,
  c.issued_fine_mg - c.returned_fine_mg <= c.allowance_mg as within_allowance,
  c.returned_fine_mg > c.issued_fine_mg               as looks_wrong
from calc c;

-- ---------------------------------------------------------------------------
-- Tamper check
-- ---------------------------------------------------------------------------

-- Recomputes a job's chain and returns every entry that does not match:
-- its contents changed after it was saved, its link to the previous entry
-- is broken, or an entry before it is missing. Empty result = chain intact.
-- Runs with the caller's rights; a caller who is not a party is refused.
create function public.verify_job_chain(p_job_id uuid)
returns table (entry_id uuid, entry_no integer, problem text)
language plpgsql stable set search_path = ''
as $$
#variable_conflict use_column
declare
  e               public.ledger_entries;
  v_expected_no   integer := 1;
  v_expected_prev text    := repeat('0', 64);
begin
  if auth.uid() is not null and not public.is_job_party(p_job_id) then
    raise exception 'verify_job_chain: not your job';
  end if;

  for e in
    select * from public.ledger_entries le
    where le.job_id = p_job_id
    order by le.entry_no
  loop
    if e.entry_no <> v_expected_no then
      entry_id := e.id; entry_no := e.entry_no;
      problem  := 'an entry before this one is missing';
      return next;
    end if;
    if e.prev_hash <> v_expected_prev then
      entry_id := e.id; entry_no := e.entry_no;
      problem  := 'link to the previous entry is broken';
      return next;
    end if;
    if e.hash <> public.ledger_entry_hash(e) then
      entry_id := e.id; entry_no := e.entry_no;
      problem  := 'changed after it was saved';
      return next;
    end if;
    v_expected_no   := e.entry_no + 1;
    v_expected_prev := e.hash;
  end loop;
end;
$$;

-- ---------------------------------------------------------------------------
-- Privileges
-- ---------------------------------------------------------------------------

-- Supabase gives anon and authenticated every privilege on new tables by
-- default. Start from nothing and grant only what the app needs.
revoke all on public.profiles, public.relationships, public.jobs,
              public.ledger_entries, public.entry_confirmations,
              public.entry_status, public.job_balances
  from anon, authenticated;

-- Append-only tables: never UPDATE, DELETE or TRUNCATE (also blocked by the
-- triggers above, for every role).
revoke update, delete, truncate on public.ledger_entries,
                                   public.entry_confirmations
  from anon, authenticated;

grant select, insert on public.profiles, public.relationships, public.jobs,
                        public.ledger_entries, public.entry_confirmations
  to authenticated;
grant select on public.entry_status, public.job_balances to authenticated;

-- Only harmless columns can change. A role, wastage or purity cannot.
grant update (name, phone, language) on public.profiles to authenticated;
grant update (description, due_date, occasion_date, status, archived_at)
  on public.jobs to authenticated;

-- Functions are callable by everyone by default; narrow that.
revoke execute on function public.verify_job_chain(uuid) from public, anon;
grant  execute on function public.verify_job_chain(uuid) to authenticated;
revoke execute on function public.is_relationship_party(uuid),
                           public.is_job_party(uuid),
                           public.is_entry_party(uuid),
                           public.shares_relationship(uuid)
  from public, anon;
grant  execute on function public.is_relationship_party(uuid),
                           public.is_job_party(uuid),
                           public.is_entry_party(uuid),
                           public.shares_relationship(uuid)
  to authenticated;

-- ---------------------------------------------------------------------------
-- Row level security: only a job's two parties can see or act on it.
-- No policy = not allowed, so there are no DELETE policies anywhere.
-- ---------------------------------------------------------------------------

alter table public.profiles            enable row level security;
alter table public.relationships       enable row level security;
alter table public.jobs                enable row level security;
alter table public.ledger_entries      enable row level security;
alter table public.entry_confirmations enable row level security;

-- profiles: yourself, and the people you work with.
create policy profiles_select on public.profiles
  for select to authenticated
  using (id = (select auth.uid()) or public.shares_relationship(id));

create policy profiles_insert on public.profiles
  for insert to authenticated
  with check (id = (select auth.uid()));

create policy profiles_update on public.profiles
  for update to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

-- relationships: the two parties see it; the jeweller creates it.
create policy relationships_select on public.relationships
  for select to authenticated
  using ((select auth.uid()) in (jeweller_id, karigar_id));

create policy relationships_insert on public.relationships
  for insert to authenticated
  with check (jeweller_id = (select auth.uid()));

-- jobs: the two parties see it; the jeweller creates and updates it.
create policy jobs_select on public.jobs
  for select to authenticated
  using (public.is_relationship_party(relationship_id));

create policy jobs_insert on public.jobs
  for insert to authenticated
  with check (exists (
    select 1 from public.relationships r
    where r.id = relationship_id and r.jeweller_id = (select auth.uid())));

create policy jobs_update on public.jobs
  for update to authenticated
  using (exists (
    select 1 from public.relationships r
    where r.id = relationship_id and r.jeweller_id = (select auth.uid())))
  with check (exists (
    select 1 from public.relationships r
    where r.id = relationship_id and r.jeweller_id = (select auth.uid())));

-- ledger_entries: either party sees and adds entries for their jobs.
create policy ledger_entries_select on public.ledger_entries
  for select to authenticated
  using (public.is_job_party(job_id));

create policy ledger_entries_insert on public.ledger_entries
  for insert to authenticated
  with check (public.is_job_party(job_id)
              and created_by = (select auth.uid()));

-- entry_confirmations: either party sees them; each adds only their own.
create policy entry_confirmations_select on public.entry_confirmations
  for select to authenticated
  using (public.is_entry_party(entry_id));

create policy entry_confirmations_insert on public.entry_confirmations
  for insert to authenticated
  with check (public.is_entry_party(entry_id)
              and party_id = (select auth.uid()));
