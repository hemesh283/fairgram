# FairGram progress log

> **Archived.** This log was only kept for the first days (3 Dec). From 4 Dec onwards, every step is recorded in [BUILD_LOG.md](BUILD_LOG.md).

Updated at the end of every day (see the end-of-day prompt). Newest day first. Keep each day under 15 lines.

## 3 Dec 2026 (Day 1 app work, done a day early)

**Works:** Flutter app in app/ builds for Android (debug APK) and web. Login screen with "Try as Jeweller" / "Try as Karigar" leads to placeholder home screens. Weight engine done; demo job numbers checked.

**Checks:** `flutter analyze` no issues; `flutter test` 89 passed.

**Machine:** flutter doctor green for Android and web. Fixed NDK 28.2, SDK Platform 36 and `PUB_CACHE=D:\PubCache`. Android builds run in Hemesh's terminal (Claude's shell can't run Gradle).

**Unfinished:** not yet run on the real phone. Kannada/Hindi text is English placeholders. No Supabase yet; supabase/ and CI not started. Backend must follow the reconcile rules in ARCHITECTURE.md.

**First thing tomorrow (4 Dec):** Backend session: database migration + demo logins, so the login buttons can sign in for real.

## 3 Dec 2026 (setup, before Day 1)

**Works:** nothing built yet. Repo has README.md, CLAUDE.md, docs/ARCHITECTURE.md.

**Machine:** Flutter installed manually on Windows; Android Studio installed. [Fill in: `flutter doctor` all green? counter app ran on phone?]

**Accounts:** [Fill in: Supabase project created? Lyzr and Sarvam keys saved?]

**Not started:** app/, supabase/, CI.

**First thing tomorrow (4 Dec):** Day 1 App session prompt: create the Flutter project in app/, weight engine with tests, login skeleton.
