# FairGram build log: Karthik

Karthik's steps, newest first. Written by Antigravity as it works (see "Document every step" in AGENTS.md), one entry per commit. Old entries are never edited or deleted. Hemesh's log is `docs/BUILD_LOG.md`.

---

### 2026-12-09 21:34 · Karthik · K2 · New job and issue gold screen
**What:** Replaced the placeholder in `NewJobScreen` with the form to start a new job and issue gold: karigar picker (`myKarigars()`), job code, description, purity chips (`22K (916)`, `18K (750)`, `24K (999)`), agreed wastage % (pre-filled from the selected karigar's default), optional due and occasion date pickers, and gross/optional stone weight fields parsed with `parseGramsToMg`, echoed back live with `formatMg` and `fineMg`, and submitted via `createJobWithIssue`.
**Why:** Lets the jeweller create new jobs (like `A-215`) and issue initial gold without any float arithmetic or screen-side formulas, while keeping all data behind `JobsRepository`. Used `context.pop(jobId)` when pushed from `JewellerHomeScreen` (falling back to `context.go(AppRoutes.jewellerHome)` when opened directly) so the home screen refreshes immediately after creating a job.
**Files:**
- `app/lib/features/issue/new_job_screen.dart`: karigar loading/error/empty states, form validation, purity chips, date pickers, live `formatMg`/`fineMg` weight preview, and submit handling
- `app/lib/l10n/app_en.arb`, `app/lib/l10n/app_kn.arb`, `app/lib/l10n/app_hi.arb` (+ regenerated `app_localizations*.dart`): strings for all new job form labels, validation errors, purity chips, and previews
- `app/test/features/issue/new_job_screen_test.dart`: 10 widget tests covering karigar/default wastage loading, `formatMg` echo + `fineMg` updates, rejecting `"12.3456"` and oversized stone weight, creating `A-215` (`20.000 g`) and seeing it in the job list, duplicate code error banner, error retry, 360 px layout, and `kn`/`hi` locales
- `docs/BUILD_LOG_KARTHIK.md`: this entry
**How to check:** `flutter analyze`: `No issues found! (ran in 11.6s)`. `flutter test test/features/issue/new_job_screen_test.dart`: `00:05 +10: All tests passed!`. Full `flutter test`: `00:07 +140 -1` (all 10 new K2 tests and all existing tests pass except the pre-existing `app/test/app_test.dart:34` owned by Hemesh, which checks for the old `'Jobs will appear here soon.'` placeholder).
**Learned:** `DropdownButtonFormField` now prefers `initialValue` over the deprecated `value` parameter in newer Flutter versions, and widget tests that scroll down a `SingleChildScrollView` while typing need `tester.ensureVisible` before tapping widgets higher up on the form.
**Problems:** One new widget test initially missed tapping the `18K (750)` chip because entering text in the lower stone weight field scrolled the chip under the app bar; fixed by calling `tester.ensureVisible` before tapping. Pre-existing `app/test/app_test.dart:34` (Hemesh's file) still fails until Hemesh updates it from `'Jobs will appear here soon.'` to `'A-214'`.

### 2026-12-09 21:05 · Karthik · K1 · Jeweller home job list screen
**What:** Replaced the placeholder in `JewellerHomeScreen` with the real job list loaded from `jobsRepositoryProvider.myJobs()`, showing demo job `A-214` (code, karigar name, description, due date, status badge, and a "Waiting (N)" badge when entries need confirmation). Added pull-to-refresh, loading/error/retry states, an empty state with a "New job" button, a floating "New job" button when jobs exist, and tap-to-open timeline navigation.
**Why:** Gives the jeweller an overview of all active jobs and highlights jobs waiting for confirmation, while keeping all data access behind `JobsRepository` and `AuthRepository` so switching from fake to real Supabase data later needs no screen changes. Used `context.push` instead of `context.go` for opening the timeline or new-job screen so the back button returns to the jeweller home and refreshes the list; used a simple `ConsumerStatefulWidget` + `FutureBuilder` instead of extra state libraries so the code stays easy to follow.
**Files:**
- `app/lib/features/jobs/jeweller_home_screen.dart`: job list cards, badges, pull-to-refresh, loading/empty/error states, sign-out, and navigation
- `app/lib/l10n/app_en.arb`, `app/lib/l10n/app_kn.arb`, `app/lib/l10n/app_hi.arb` (+ regenerated `app_localizations*.dart`): strings for statuses, due date, waiting badge, empty state, and errors
- `app/test/features/jobs/jeweller_home_screen_test.dart`: 10 widget tests covering A-214, waiting badge, Returned/Settled statuses, pull-to-refresh, empty state + New job, tap-to-timeline, error retry, 360 px layout, and `kn`/`hi` locales
- `docs/BUILD_LOG_KARTHIK.md`: this entry
**How to check:** `flutter analyze`: `No issues found! (ran in 15.4s)`. `flutter test test/features/jobs/jeweller_home_screen_test.dart`: `00:05 +10: All tests passed!`. Full `flutter test`: `+130 -1` (all 10 new tests and all existing tests pass except `app/test/app_test.dart:34`, which is outside Karthik's folder and still checks for the old placeholder text `'Jobs will appear here soon.'`).
**Learned:** `RefreshIndicator` only pulls to refresh when its child can always scroll, so passing `AlwaysScrollableScrollPhysics` to both the `ListView` and the empty-state `SingleChildScrollView` makes pull-to-refresh work even with 0 or 1 jobs. Using `context.push` lets GoRouter keep the home screen underneath so the timeline gets an automatic back button.
**Problems:** `app/test/app_test.dart` line 34 (owned by Hemesh) expects the old `'Jobs will appear here soon.'` placeholder text after tapping "Try as Jeweller"; left untouched per ownership rules and flagged for Hemesh to update to `'A-214'`.
