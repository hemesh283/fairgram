-- L1.3: Tamil ('ta') is allowed for a profile's language and for an AI
-- answer saved in agent_notes. Other languages are still refused, and
-- agent_notes is still append-only after its check was replaced.
begin;

do $$
declare
  v_job  uuid := tests.job_a();
  v_hash text := repeat('b', 64);
  v_user uuid := gen_random_uuid();
  v_note uuid;
begin
  -- The karigar switches his own profile to Tamil (he may change his
  -- language, as before).
  perform tests.login(tests.karigar());
  update public.profiles set language = 'ta' where id = tests.karigar();
  perform tests.logout();
  perform tests.assert_eq(
    (select language from public.profiles where id = tests.karigar()),
    'ta', 'karigar profile in Tamil');

  -- A new profile can start in Tamil.
  insert into auth.users (id, email) values (v_user, 'tamil@test.local');
  insert into public.profiles (id, role, name, language)
  values (v_user, 'karigar', 'Tamil Karigar', 'ta');
  perform tests.assert_eq(
    (select language from public.profiles where id = v_user),
    'ta', 'new profile in Tamil');

  -- Languages the app does not speak are still refused.
  perform tests.assert_raises(
    format('update profiles set language = %L where id = %L',
           'fr', tests.jeweller()),
    'profiles_language_check', 'profile in an unknown language');

  -- An Edge Function saves a Tamil answer, as service_role.
  perform set_config('request.jwt.claims', '', true);
  perform set_config('role', 'service_role', true);
  insert into public.agent_notes (job_id, kind, language, input_hash, content)
  values (v_job, 'reconcile', 'ta', v_hash, '{"text": "மாதிரி"}')
  returning id into v_note;
  perform set_config('role', 'none', true);
  perform tests.assert_eq(
    (select language from public.agent_notes where id = v_note),
    'ta', 'Tamil note saved');

  -- The karigar reads it.
  perform tests.login(tests.karigar());
  perform tests.assert_eq(
    (select count(*) from public.agent_notes where id = v_note),
    1::bigint, 'karigar reads the Tamil note');
  perform tests.logout();

  -- Unknown languages are still refused for notes.
  perform tests.assert_raises(
    format('insert into agent_notes (job_id, kind, language, input_hash, content)
            values (%L, %L, %L, %L, %L)', v_job, 'dispute', 'fr', v_hash, '{}'),
    'agent_notes_language_check', 'note in an unknown language');

  -- Still append-only.
  perform tests.assert_raises(
    format('update agent_notes set language = %L where id = %L', 'en', v_note),
    'append-only', 'owner changes a Tamil note');
  perform tests.assert_raises(
    format('delete from agent_notes where id = %L', v_note),
    'append-only', 'owner deletes a Tamil note');
end
$$;

rollback;
\echo 'PASS 95_tamil_language'
