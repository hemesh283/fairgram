-- agent_notes: only the Edge Functions (service_role) add notes; only the
-- job's two parties read them; nobody changes or deletes one.
begin;

do $$
declare
  v_job   uuid := tests.job_a();
  v_hash  text := repeat('a', 64);
  v_note  uuid;
  v_count bigint;
  v_updated boolean;
  v_deleted boolean;
begin
  -- An Edge Function saves an answer, as service_role with nobody logged in.
  perform set_config('request.jwt.claims', '', true);
  perform set_config('role', 'service_role', true);

  insert into public.agent_notes (job_id, kind, language, input_hash, content)
  values (v_job, 'reconcile', 'kn', v_hash, '{"text": "sample"}')
  returning id into v_note;

  -- ...and can find it again (to reuse it).
  select count(*) into v_count from public.agent_notes
  where job_id = v_job and kind = 'reconcile' and language = 'kn'
    and input_hash = v_hash;

  perform set_config('role', 'none', true);
  perform tests.assert_eq(v_count, 1::bigint, 'service_role reads its note');

  -- Bad values are refused (as the owner, so only the checks apply).
  perform tests.assert_raises(
    format('insert into agent_notes (job_id, kind, language, input_hash, content)
            values (%L, %L, %L, %L, %L)', v_job, 'summary', 'en', v_hash, '{}'),
    'agent_notes_kind_check', 'unknown kind');
  perform tests.assert_raises(
    format('insert into agent_notes (job_id, kind, language, input_hash, content)
            values (%L, %L, %L, %L, %L)', v_job, 'reconcile', 'fr', v_hash, '{}'),
    'agent_notes_language_check', 'unknown language');
  perform tests.assert_raises(
    format('insert into agent_notes (job_id, kind, language, input_hash, content)
            values (%L, %L, %L, %L, %L)', v_job, 'reconcile', 'en', 'abc', '{}'),
    'agent_notes_input_hash_check', 'hash not 64 hex characters');
  perform tests.assert_raises(
    format('insert into agent_notes (job_id, kind, language, input_hash, content)
            values (%L, %L, %L, %L, %L)', v_job, 'reconcile', 'en', v_hash, '"text"'),
    'agent_notes_content_check', 'content not a JSON object');

  -- Both parties read it.
  perform tests.login(tests.jeweller());
  perform tests.assert_eq((select count(*) from agent_notes where id = v_note),
                          1::bigint, 'jeweller reads the note');
  perform tests.login(tests.karigar());
  perform tests.assert_eq((select count(*) from agent_notes where id = v_note),
                          1::bigint, 'karigar reads the note');

  -- The app (a logged-in party) cannot write, change or delete notes.
  perform tests.assert_raises(
    format('insert into agent_notes (job_id, kind, language, input_hash, content)
            values (%L, %L, %L, %L, %L)', v_job, 'reconcile', 'en', v_hash,
           '{"text": "made up"}'),
    'permission denied', 'party inserts a note');
  perform tests.assert_raises(
    format('update agent_notes set content = %L where id = %L',
           '{"text": "changed"}', v_note),
    'permission denied', 'party updates a note');
  perform tests.assert_raises(
    format('delete from agent_notes where id = %L', v_note),
    'permission denied', 'party deletes a note');

  -- An outsider sees nothing of it.
  perform tests.login(tests.outsider());
  perform tests.assert_eq((select count(*) from agent_notes), 0::bigint,
                          'outsider: no notes');

  -- Not logged in at all (anon): no access.
  perform set_config('request.jwt.claims', '', true);
  perform set_config('role', 'anon', true);
  perform tests.assert_raises('select count(*) from agent_notes',
                              'permission denied', 'anon reads notes');

  -- service_role cannot change or delete either (no grant). It can't use
  -- the tests schema, so the errors are caught here directly.
  perform set_config('role', 'service_role', true);
  begin
    update public.agent_notes set content = '{"text": "changed"}'
    where id = v_note;
    v_updated := true;
  exception when insufficient_privilege then
    v_updated := false;
  end;
  begin
    delete from public.agent_notes where id = v_note;
    v_deleted := true;
  exception when insufficient_privilege then
    v_deleted := false;
  end;
  perform set_config('role', 'none', true);
  perform tests.assert_eq(v_updated, false, 'service_role updates a note');
  perform tests.assert_eq(v_deleted, false, 'service_role deletes a note');

  -- ...and even the owner is stopped by the append-only trigger.
  perform set_config('role', 'none', true);
  perform tests.assert_raises(
    format('update agent_notes set content = %L where id = %L',
           '{"text": "changed"}', v_note),
    'append-only', 'owner updates a note');
  perform tests.assert_raises(
    format('delete from agent_notes where id = %L', v_note),
    'append-only', 'owner deletes a note');
  perform tests.assert_raises('truncate agent_notes',
                              'append-only', 'owner truncates notes');

  perform tests.assert_eq(
    (select content ->> 'text' from agent_notes where id = v_note),
    'sample', 'note unchanged');
end
$$;

rollback;
\echo 'PASS 90_agent_notes'
