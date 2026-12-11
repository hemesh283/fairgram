-- H5.1: a private storage bucket "voice" for the read-aloud Edge Function,
-- and the rights read-aloud needs as service_role.
--
-- read-aloud reads the ledger entry with the caller's own login (row level
-- security decides; no service_role rights on public tables are needed).
-- It uses service_role only for Storage: to see whether the audio for a
-- sentence is already saved, to save it, and to make a short-lived signed
-- link to it.
--
-- The bucket is private: no policy on storage.objects mentions "voice", so
-- the app (anon, authenticated) can neither list, read nor upload voice
-- files. The only way to hear one is the signed link read-aloud returns.
--
-- On Supabase, service_role already has these rights on the storage tables
-- (Supabase sets them up). They are granted here as well so the migration
-- says what read-aloud relies on, and so the database tests (which start
-- service_role from nothing) check it. Table rights can't be limited to
-- one bucket; that limit is in read-aloud's code, which only ever names
-- the "voice" bucket.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('voice', 'voice', false, 5242880, array['audio/wav'])
on conflict (id) do update
  set public = false,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

grant usage on schema storage to service_role;
-- The Storage API looks up the bucket before every upload and signed link.
grant select on storage.buckets to service_role;
-- Find saved audio, and save new audio. No update or delete: a saved file
-- is never replaced (its name includes a hash of the sentence).
grant select, insert on storage.objects to service_role;
