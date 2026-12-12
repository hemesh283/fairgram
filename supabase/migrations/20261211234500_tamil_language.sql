-- Task L1.3: Tamil ('ta') is a language the app now speaks (L1.2), so a
-- profile can be in Tamil and the Edge Functions can save AI answers in
-- Tamil.
--
-- Only the two language checks change. Old migrations are never edited, so
-- each check is dropped and added again with 'ta' in its list, under the
-- same name Postgres gave it at first. Existing rows are all en/kn/hi and
-- still pass.
--
-- agent_notes stays append-only: its trigger stops UPDATE, DELETE and
-- TRUNCATE of rows, not a change to the table's checks.

alter table public.profiles
  drop constraint profiles_language_check,
  add constraint profiles_language_check
    check (language in ('en', 'kn', 'hi', 'ta'));

alter table public.agent_notes
  drop constraint agent_notes_language_check,
  add constraint agent_notes_language_check
    check (language in ('en', 'kn', 'hi', 'ta'));
