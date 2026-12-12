-- A small stand-in for the parts of Supabase that the migrations use, so the
-- database tests run on plain Postgres (in CI and on a laptop).
-- Never run this on the real Supabase project: it already has all of this.
--
-- What it copies from Supabase:
--   - the roles anon (not logged in), authenticated (logged in) and
--     service_role (server code; skips row level security)
--   - auth.users, the table of logins
--   - auth.uid(), which reads the logged-in user's id from the
--     request.jwt.claims setting, as Supabase does for every API request
--   - Supabase's default of granting every new table in public to the three
--     roles (the migration narrows this again)

-- Roles belong to the whole Postgres server, not one database, so they may
-- already exist from an earlier run.
do $$
begin
  if not exists (select from pg_roles where rolname = 'anon') then
    create role anon nologin noinherit;
  end if;
  if not exists (select from pg_roles where rolname = 'authenticated') then
    create role authenticated nologin noinherit;
  end if;
  if not exists (select from pg_roles where rolname = 'service_role') then
    create role service_role nologin noinherit bypassrls;
  end if;
end
$$;

create schema auth;
grant usage on schema auth to anon, authenticated, service_role;

create table auth.users (
  id                 uuid primary key default gen_random_uuid(),
  email              text unique,
  raw_user_meta_data jsonb not null default '{}',
  created_at         timestamptz not null default now()
);

create function auth.uid()
returns uuid
language sql stable
as $$
  select nullif(
    nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'sub',
    ''
  )::uuid;
$$;

create function auth.role()
returns text
language sql stable
as $$
  select nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'role';
$$;

grant execute on function auth.uid(), auth.role()
  to anon, authenticated, service_role;

grant usage on schema public to anon, authenticated, service_role;
alter default privileges in schema public
  grant all on tables to anon, authenticated, service_role;
alter default privileges in schema public
  grant all on functions to anon, authenticated, service_role;

-- Supabase Storage: the two tables the voice bucket migration uses.
-- Like Supabase, anon and authenticated have table rights and row level
-- security is on with no policies (so they see nothing until a policy says
-- so). Unlike Supabase, service_role gets nothing here, so the tests check
-- that the migrations grant what the Edge Functions need (see H3.1).
create schema storage;
grant usage on schema storage to anon, authenticated;

create table storage.buckets (
  id                 text primary key,
  name               text not null unique,
  public             boolean not null default false,
  file_size_limit    bigint,
  allowed_mime_types text[],
  created_at         timestamptz not null default now()
);

create table storage.objects (
  id         uuid primary key default gen_random_uuid(),
  bucket_id  text references storage.buckets (id),
  name       text not null,
  owner      uuid,
  metadata   jsonb,
  created_at timestamptz not null default now(),
  unique (bucket_id, name)
);

grant all on storage.buckets, storage.objects to anon, authenticated;
alter table storage.buckets enable row level security;
alter table storage.objects enable row level security;
