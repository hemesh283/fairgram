-- H5.1: the private "voice" bucket. read-aloud (service_role) can find and
-- save audio in it; the app's own logins (authenticated, anon) can't read,
-- list or upload voice files, and nobody can replace or delete one.
begin;

do $$
declare
  v_name text := 'entry-1/kn-' || repeat('a', 64) || '.wav';
  v_buckets bigint;
  v_before  bigint;
  v_after   bigint;
  v_update_refused boolean := false;
  v_delete_refused boolean := false;
begin
  -- The bucket exists, is private and takes only WAV files up to 5 MB.
  perform tests.assert_eq(
    (select public from storage.buckets where id = 'voice'),
    false, 'voice bucket is private');
  perform tests.assert_eq(
    (select allowed_mime_types from storage.buckets where id = 'voice'),
    array['audio/wav'], 'voice bucket takes WAV only');
  perform tests.assert_eq(
    (select file_size_limit from storage.buckets where id = 'voice'),
    5242880::bigint, 'voice bucket limit 5 MB');

  -- read-aloud, as service_role: look up the bucket, check for saved
  -- audio, save new audio. (service_role can't use the tests schema, so
  -- results are kept in variables and checked after switching back.)
  perform set_config('request.jwt.claims', '', true);
  perform set_config('role', 'service_role', true);
  select count(*) into v_buckets from storage.buckets where id = 'voice';
  select count(*) into v_before from storage.objects
  where bucket_id = 'voice' and name = v_name;
  insert into storage.objects (bucket_id, name, metadata)
  values ('voice', v_name, '{"mimetype": "audio/wav"}');
  select count(*) into v_after from storage.objects
  where bucket_id = 'voice' and name = v_name;

  -- service_role can't replace or delete saved audio.
  begin
    update storage.objects set name = 'other.wav' where name = v_name;
  exception when insufficient_privilege then
    v_update_refused := true;
  end;
  begin
    delete from storage.objects where name = v_name;
  exception when insufficient_privilege then
    v_delete_refused := true;
  end;
  perform set_config('role', 'none', true);

  perform tests.assert_eq(v_buckets, 1::bigint,
    'service_role sees the voice bucket');
  perform tests.assert_eq(v_before, 0::bigint,
    'service_role: nothing saved yet');
  perform tests.assert_eq(v_after, 1::bigint,
    'service_role finds the saved audio');
  perform tests.assert_eq(v_update_refused, true,
    'service_role cannot replace audio');
  perform tests.assert_eq(v_delete_refused, true,
    'service_role cannot delete audio');

  -- The karigar (logged in through the app) sees no voice files and
  -- can't upload one; only read-aloud's signed link plays them.
  perform tests.login(tests.karigar());
  perform tests.assert_eq(
    (select count(*) from storage.objects where bucket_id = 'voice'),
    0::bigint, 'karigar lists no voice files');
  perform tests.assert_raises(
    format('insert into storage.objects (bucket_id, name) values (%L, %L)',
           'voice', 'entry-1/kn-fake.wav'),
    'row-level security', 'karigar uploads audio');
  perform tests.logout();

  -- Nobody logged in sees nothing either.
  perform set_config('role', 'anon', true);
  perform tests.assert_eq(
    (select count(*) from storage.objects where bucket_id = 'voice'),
    0::bigint, 'anon lists no voice files');
  perform set_config('role', 'none', true);
end
$$;

rollback;
\echo 'PASS 97_voice_bucket'
