# FairGram team plan: 9–13 Dec 2026

Who builds what, in which files, in what order, and the contract that lets two people (and two AI tools) build at the same time without breaking each other's work. **AI agents: find your task by its ID below and do only that task.**

## The idea in one paragraph

The app is split into two layers. **Hemesh** builds everything below the screens: the database, the Edge Functions (AI and voice), and `app/lib/data/`, which is the code that talks to Supabase. **Karthik** builds the screens. They meet at one point: the **app contract** (models + repositories, below). Hemesh first ships a **fake** version of the contract with demo data, so Karthik can build and test every screen without Supabase. Near the end, Hemesh switches the app from the fake to the real repositories, and the screens work unchanged.

```
Karthik's screens  ──read/call──▶  repositories.dart (the contract)
                                          ▲                 ▲
                              fake_repositories.dart   supabase_repositories.dart
                              (demo data, for building)  (real, Hemesh wires in)
```

## Status (8 Dec, night)

| Done | Evidence |
|---|---|
| App foundation: login screen, theme, router, English/Kannada/Hindi setup, weight engine | 89 app tests pass; builds for Android and web |
| Database: tables, append-only ledger, hash chain, two-party agreement, balances (rule A), row level security, demo seed | 7 SQL test files pass on Postgres (`supabase/tests/run.sh`) |
| CI: database tests + Flutter analyze/test on every push to `main` and every pull request | `.github/workflows/ci.yml` |

Not started: the app's data layer, every screen after login, Edge Functions (Reset demo, Lyzr, Sarvam), web deploy.

## Ownership (who may edit what)

| Area | Owner |
|---|---|
| `supabase/**`, `.github/**` | Hemesh |
| `app/lib/data/**`, `app/lib/main.dart`, `app/lib/features/login/**`, `app/pubspec.yaml`, `app/lib/core/weight_engine.dart` | Hemesh |
| `app/lib/features/jobs/**`, `issue/**`, `karigar/**`, `returns/**`, `reconcile/**` | Karthik |
| `app/lib/core/theme.dart`, `app/lib/l10n/*.arb` (+ regenerated `app_localizations*.dart`), `app/test/features/**` | Karthik |
| `app/lib/core/router.dart` | Frozen after H1; changes only if both agree |
| `AGENTS.md`, `CLAUDE.md`, `README.md`, `docs/TEAM_PLAN.md`, `docs/PROJECT_OVERVIEW.md` | Shared; change only after both agree |
| Build logs | Hemesh: `docs/BUILD_LOG.md`; Karthik: `docs/BUILD_LOG_KARTHIK.md` |

Need a string in an `.arb` file from Hemesh's side, or a package from Karthik's side? Ask the owner; don't edit their file.

## Branches and merging

- Two working branches: `hemesh` and `karthik`. Nobody commits to `main` directly.
- **When a task is finished** (tests pass): push the branch and open a pull request into `main` on GitHub. CI runs on it. Hemesh reviews and merges once CI is green (his own PRs too, after CI).
- **After every merge**, both people bring `main` into their branch: `git pull origin main`. This keeps the branches close, so conflicts stay small.
- AI agents never run git commands that change anything (see AGENTS.md). Humans commit, push and merge.
- `main` is protected on GitHub: pull requests only, CI must pass.

Step-by-step commands for Karthik: `docs/KARTHIK_GUIDE.md`.

## The app contract

Hemesh creates these in task H1. Names may change slightly while writing them; if they do, H1 updates this section in the same pull request. Screens use **only** these.

**`app/lib/data/models.dart`** (plain Dart classes, no code generation):

| Type | Fields |
|---|---|
| `enum Role` | `jeweller`, `karigar` |
| `enum EntryKind` | `issue`, `returnPiece`, `returnScrap`, `adjustment`, `settlement`, `payment` |
| `enum EntryStatus` | `pending`, `agreed`, `flagged` |
| `enum JobStatus` | `open`, `returned`, `settled` |
| `Profile` | `id`, `role`, `name`, `language` (`en`/`kn`/`hi`) |
| `KarigarOption` | `relationshipId`, `karigarId`, `name`, `defaultWastageBp` |
| `JobSummary` | `id`, `code`, `description`, `purityPpt`, `wastageBp`, `dueDate?`, `occasionDate?`, `status`, `counterpartName`, `waitingForMe` (count of entries I still have to confirm) |
| `LedgerEntryView` | `id`, `jobId`, `jobCode`, `entryNo`, `kind`, `grossMg?`, `stoneMg`, `purityPpt?`, `fineMg?`, `amountPaise?`, `note?`, `createdByName`, `createdAt`, `status`, `jewellerConfirmed`, `karigarConfirmed`, `flagComment?`, `waitingForMe` (bool) |
| `JobBalance` | `issuedFineMg`, `returnedFineMg`, `lossMg`, `allowanceMg`, `excessMg`, `withinAllowance`, `looksWrong`, `purityPpt`, `wastageBp` |
| `NewJob` | `relationshipId`, `code`, `description`, `purityPpt`, `wastageBp`, `dueDate?`, `occasionDate?` |
| `enum SettlementChoice` | `karigarReturnsGold`, `deductFromLabour`, `acceptWithReason`, `noExcess` |
| `DisputeOption` | `option`, `whenFair` (one settle option and when it's fair) |
| `DisputeHelp` | `positions` (list of text), `options` (list of `DisputeOption`), `note` |

**`app/lib/data/repositories.dart`** (abstract classes):

```dart
abstract class AuthRepository {
  Profile? get currentProfile;
  Future<Profile> signInAsDemo(Role role);
  Future<void> signOut();
}

abstract class JobsRepository {
  Future<List<JobSummary>> myJobs();                      // newest first, archived hidden
  Future<List<KarigarOption>> myKarigars();              // jeweller only
  Future<String> createJobWithIssue(NewJob job, {required int grossMg, int stoneMg = 0}); // returns job id
}

abstract class LedgerRepository {
  Future<List<LedgerEntryView>> timeline(String jobId);  // oldest first
  Future<List<LedgerEntryView>> waitingForMe();          // all my jobs
  Future<void> confirm(String entryId);
  Future<void> flag(String entryId, String comment);
  Future<void> addReturn(String jobId, EntryKind kind, {required int grossMg, int stoneMg = 0, required int purityPpt, String? note});
  Future<JobBalance> balance(String jobId);
  Future<List<int>> tamperedEntryNumbers(String jobId);  // empty list = record intact
  Future<void> settle(String jobId, SettlementChoice choice, {required int amountPaise, String note = ''});
}

abstract class AiRepository {
  Future<String> explainBalance(String jobId, String language);
  Future<DisputeHelp> disputeHelp(String jobId, String language);
  Future<Uri> readAloud(String entryId, String language); // URL of an audio file
}

abstract class DemoRepository {
  Future<void> resetDemo();
}
```

**`app/lib/data/providers.dart`**: one Riverpod provider per repository (`authRepositoryProvider`, `jobsRepositoryProvider`, `ledgerRepositoryProvider`, `aiRepositoryProvider`, `demoRepositoryProvider`). A single switch picks fake or real. Screens only ever `ref.watch`/`ref.read` these providers.

**`app/lib/data/fake_repositories.dart`**: in-memory versions with the demo data (jeweller, karigar, job A-214 with its 50.000 g issue waiting for the karigar). They follow the real rules: two-party agreement, append-only, balances through `weight_engine.dart`. `explainBalance` returns a fixed sample sentence; `readAloud` returns a placeholder URL.

**Routes** (`AppRoutes` in `router.dart`, all created in H1 with placeholder screens Karthik then fills in):

| Route | Screen file | Owner |
|---|---|---|
| `/` login | `features/login/login_screen.dart` | Hemesh |
| `/jeweller` job list | `features/jobs/jeweller_home_screen.dart` | Karthik |
| `/jeweller/new-job` | `features/issue/new_job_screen.dart` | Karthik |
| `/karigar` waiting for me | `features/karigar/karigar_home_screen.dart` | Karthik |
| `/job/:id` timeline | `features/jobs/job_timeline_screen.dart` | Karthik |
| `/job/:id/return` | `features/returns/return_screen.dart` | Karthik |
| `/job/:id/reconcile` | `features/reconcile/reconcile_screen.dart` | Karthik |

## Tasks

Status: ⬜ to do · 🟨 in progress · ✅ merged into `main`

### Hemesh (Claude Code, branch `hemesh`)

| ID | Task | Needs | Done when |
|---|---|---|---|
| ✅ H0 | Push the seed commit; create the Supabase project, the two demo logins, run migration + seed (B1 step 5) | — | Supabase Table Editor shows job A-214 with a 64-character hash |
| ✅ **H1** | **The app contract**: `models.dart`, `repositories.dart`, `fake_repositories.dart`, `providers.dart`; all routes in `router.dart` with placeholder screens; fake-repository tests | — | Merged into `main` by **9 Dec midday**, because Karthik's work starts from it |
| H2 | Real Supabase repositories, `env.json` config, Supabase start-up in `main.dart`, demo login + "Switch role" on the login screen | H0, H1 | Logging in as jeweller on the phone shows real job A-214 |
| H3 | Edge Function `reset-demo` (archives demo jobs, re-seeds A-214) | H0 | Reset gives a fresh A-214 |
| H4 | Lyzr: agents in Lyzr Studio, `agent_notes` table, Edge Functions `agent-reconcile` and `agent-dispute`, real `AiRepository` | H0 | The demo job's balance gets a plain-language explanation in Kannada and English |
| H5 | Sarvam: Edge Function `tts` + `voice` bucket, real `readAloud` | H0 | The karigar hears the A-214 issue entry in Kannada |
| H6 | Web deploy to GitHub Pages | H2 | The public link works in an incognito window |
| H7 | Integration: switch providers to real, run the full demo, fix, release APK | all | Demo flow works end to end on phone and web |

### Karthik (Antigravity, branch `karthik`)

Every screen is built against the **fake repositories** and checked with `flutter run -d chrome`.

| ID | Task | Needs | Done when |
|---|---|---|---|
| K0 | Set up: Git, GitHub access, clone, Flutter, Antigravity; read `docs/PROJECT_OVERVIEW.md`; run the app in Chrome | — | Login screen opens in Chrome from his machine |
| K1 | Jeweller home: list of jobs (code, karigar, description, due date, status, "waiting" badge); pull to refresh; empty state with "New job"; tap → timeline | H1 | Shows A-214 from the fake data |
| K2 | New job + issue gold: karigar picker, code, description, purity chips (22K/18K/24K → 916/750/999), wastage %, due and occasion dates, weight typed and shown back with `formatMg`, optional stone weight | H1 | Creating A-215 with 20.000 g makes it appear in the list; "12.3456" is rejected |
| K3 | Karigar home: one big card per entry waiting for him: jeweller, job, what happened, weight in large text, ✓ Confirm and ⚑ "Something's wrong" (with comment), ▶ listen button (calls `readAloud`) | H1 | Confirming A-214's issue makes it disappear from his list |
| K4 | Job timeline: every entry with status (✓✓ both agreed / waiting for jeweller or karigar / ⚑ flagged + comment); red banner if `tamperedEntryNumbers` is not empty, small green "Record verified" otherwise; buttons to Return and Reconcile | H1 | Timeline of A-214 shows ✓✓ after both confirm |
| K5 | Return screen (pieces or scrap, weight, stones, note) and Reconcile screen: numbers from `balance()` shown in fine gold and in the job's purity (`fineToGrossMg`), verdict in words + colour, "Explanation" card from `explainBalance`, "Help us settle" from `disputeHelp`, settlement choices; amounts computed only with `weight_engine.dart` | H1 | Demo job shows 0.250 g of 22K excess and can be settled by both |
| K6 | Polish: Kannada and Hindi text, small-screen check (360 px wide), loading/error states, screenshots for the deck | K1–K5 | Every screen readable in Kannada on a small phone |

### Cut list (if time runs out, in this order)

1. UPI payment (already moved out)
2. Dispute help (`disputeHelp`); keep the plain explanation
3. Web deploy (H6); demo from the phone and the video instead
4. Voice (H5); keep the ▶ button hidden

Never cut: the demo flow from issue to settlement, the database rules, the demo video.

## Schedule

| Date | Hemesh | Karthik |
|---|---|---|
| Wed 9 Dec | H0, **H1 by midday**, mentor meeting, then H2 | K0 in the morning; K1 after H1 is merged |
| Thu 10 Dec | H2 finish, H3, H4 | K2, K3 |
| Fri 11 Dec | H5, H6 | K4, K5 |
| Sat 12 Dec | H7 integration, APK, demo video | K6, deck screenshots; **feature freeze 6 PM** |
| Sun 13 Dec | Final checks; **submit by 6 PM** | Final checks |

Daily: each evening, both merge finished work into `main` and run the demo once from `main`.
