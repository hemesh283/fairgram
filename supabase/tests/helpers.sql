-- Test helpers and the shared starting data. Loaded once, after the
-- migrations. Each *.test.sql file then runs inside its own transaction and
-- rolls back at the end, so every file starts from exactly this data.

create schema tests;
grant usage on schema tests to anon, authenticated;

-- ---------------------------------------------------------------------------
-- Fixed ids, so tests read like sentences.
-- ---------------------------------------------------------------------------

create function tests.jeweller() returns uuid language sql immutable
  as $$ select '00000000-0000-0000-0000-000000000001'::uuid $$;
create function tests.karigar() returns uuid language sql immutable
  as $$ select '00000000-0000-0000-0000-000000000002'::uuid $$;
-- An outsider: a jeweller from another shop, with a karigar of his own.
create function tests.outsider() returns uuid language sql immutable
  as $$ select '00000000-0000-0000-0000-000000000003'::uuid $$;
create function tests.outsider_karigar() returns uuid language sql immutable
  as $$ select '00000000-0000-0000-0000-000000000004'::uuid $$;
create function tests.relationship_a() returns uuid language sql immutable
  as $$ select '00000000-0000-0000-0000-0000000000aa'::uuid $$;
create function tests.relationship_o() returns uuid language sql immutable
  as $$ select '00000000-0000-0000-0000-0000000000bb'::uuid $$;
create function tests.job_a() returns uuid language sql immutable
  as $$ select '00000000-0000-0000-0000-00000000a214'::uuid $$;

-- ---------------------------------------------------------------------------
-- Logging in and out, as Supabase does for an API request: switch to the
-- authenticated role and put the user's id in request.jwt.claims.
-- Both settings last until the end of the transaction.
-- ---------------------------------------------------------------------------

create function tests.login(p_user uuid) returns void language plpgsql as $$
begin
  perform set_config('role', 'authenticated', true);
  perform set_config('request.jwt.claims',
    json_build_object('sub', p_user, 'role', 'authenticated')::text, true);
end;
$$;

-- Back to the database owner, with nobody logged in (like the SQL Editor).
create function tests.logout() returns void language plpgsql as $$
begin
  perform set_config('role', 'none', true);
  perform set_config('request.jwt.claims', '', true);
end;
$$;

-- ---------------------------------------------------------------------------
-- Doing things as the logged-in user. These run with the caller's rights,
-- so row level security applies exactly as it does for the app.
-- ---------------------------------------------------------------------------

create function tests.add_entry(
  p_job      uuid,
  p_kind     public.entry_kind,
  p_gross_mg bigint,
  p_corrects uuid default null,
  p_stone_mg bigint default 0
) returns uuid language plpgsql as $$
declare
  v_id uuid;
begin
  insert into public.ledger_entries
    (job_id, kind, gross_mg, stone_mg, corrects_entry_id, created_by)
  values (p_job, p_kind, p_gross_mg, p_stone_mg, p_corrects, auth.uid())
  returning id into v_id;
  return v_id;
end;
$$;

create function tests.decide(p_entry uuid, p_decision public.decision)
returns void language sql as $$
  insert into public.entry_confirmations (entry_id, party_id, decision)
  values (p_entry, auth.uid(), p_decision);
$$;

-- Both parties confirm an entry; then whoever was logged in before is back.
create function tests.agree(p_entry uuid) returns void language plpgsql as $$
declare
  v_claims text := current_setting('request.jwt.claims', true);
  v_role   text := current_setting('role');
begin
  perform tests.login(tests.jeweller());
  perform tests.decide(p_entry, 'confirmed');
  perform tests.login(tests.karigar());
  perform tests.decide(p_entry, 'confirmed');
  perform set_config('request.jwt.claims', coalesce(v_claims, ''), true);
  perform set_config('role', v_role, true);
end;
$$;

-- A new job for the jeweller and karigar (call while logged in as the
-- jeweller). Wastage comes from the relationship: 3%.
create function tests.new_job(p_code text) returns uuid language plpgsql as $$
declare
  v_id uuid;
begin
  insert into public.jobs (relationship_id, code, purity_ppt)
  values (tests.relationship_a(), p_code, 916)
  returning id into v_id;
  return v_id;
end;
$$;

create function tests.balances(p_job uuid) returns public.job_balances
language sql as $$
  select * from public.job_balances where job_id = p_job;
$$;

-- ---------------------------------------------------------------------------
-- Assertions. A failure raises an error, which stops the test run.
-- ---------------------------------------------------------------------------

create function tests.assert_eq(p_actual anycompatible, p_expected anycompatible,
                                p_label text)
returns void language plpgsql as $$
begin
  if p_actual is distinct from p_expected then
    raise exception 'FAIL %: expected %, got %', p_label, p_expected, p_actual;
  end if;
end;
$$;

-- Runs p_sql and passes only if it fails. If p_expect is given, the error
-- message must contain it (case ignored).
create function tests.assert_raises(p_sql text, p_expect text, p_label text)
returns void language plpgsql as $$
begin
  begin
    execute p_sql;
  exception when others then
    if p_expect is not null
       and position(lower(p_expect) in lower(sqlerrm)) = 0 then
      raise exception 'FAIL %: expected an error containing "%", got "%"',
        p_label, p_expect, sqlerrm;
    end if;
    return;
  end;
  raise exception 'FAIL %: expected an error, but it succeeded: %',
    p_label, p_sql;
end;
$$;

grant execute on all functions in schema tests to anon, authenticated;

-- ---------------------------------------------------------------------------
-- Starting data: the jeweller and karigar of the demo, their relationship
-- (3% wastage) and job A-214 with no entries yet; plus an outsider pair.
-- Inserted as the owner, with nobody logged in.
-- ---------------------------------------------------------------------------

insert into auth.users (id, email) values
  (tests.jeweller(),         'jeweller@test.local'),
  (tests.karigar(),          'karigar@test.local'),
  (tests.outsider(),         'outsider@test.local'),
  (tests.outsider_karigar(), 'outsider-karigar@test.local');

insert into public.profiles (id, role, name, language) values
  (tests.jeweller(),         'jeweller', 'Test Jeweller',      'en'),
  (tests.karigar(),          'karigar',  'Test Karigar',       'kn'),
  (tests.outsider(),         'jeweller', 'Outsider Jeweller',  'en'),
  (tests.outsider_karigar(), 'karigar',  'Outsider Karigar',   'hi');

insert into public.relationships
  (id, jeweller_id, karigar_id, default_wastage_bp, labour_rate_paise_per_g)
values
  (tests.relationship_a(), tests.jeweller(), tests.karigar(),          300, 50000),
  (tests.relationship_o(), tests.outsider(), tests.outsider_karigar(), 200, 40000);

insert into public.jobs (id, relationship_id, code, description, purity_ppt)
values (tests.job_a(), tests.relationship_a(), 'A-214', 'Test necklace', 916);
