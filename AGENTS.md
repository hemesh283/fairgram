# FairGram: rules for every AI agent

Read by Claude Code (through CLAUDE.md) and by Antigravity. Every AI session in this repo follows these rules. Humans: see `docs/KARTHIK_GUIDE.md` and `docs/TEAM_PLAN.md`.

FairGram is a two-party gold ledger for jewellers and karigars (artisan goldsmiths), built by Team Igniteex for Tech4Bharat 2026 (Theme 2 Jeweltech, Problem 2.2). Prototype due **13 Dec 2026, 6 PM IST** (portal closes 11:59 PM). Prefer a small thing that works over a big thing that doesn't.

## Read before any task

1. `docs/PROJECT_OVERVIEW.md`: what FairGram is, the architecture, what's built.
2. `docs/TEAM_PLAN.md`: who owns what, the task you were given, and the **app contract** (models and repositories).
3. The files the task names.

If the task isn't in `docs/TEAM_PLAN.md`, or it conflicts with these rules, stop and ask the human.

## Who you are working for

| Human | Tool | Branch | Owns |
|---|---|---|---|
| Hemesh | Claude Code | `hemesh` | `supabase/`, `.github/`, `app/lib/data/`, `app/lib/main.dart`, `app/lib/features/login/`, `app/pubspec.yaml`, `app/lib/core/weight_engine.dart` |
| Karthik | Antigravity | `karthik` | `app/lib/features/jobs/`, `issue/`, `karigar/`, `returns/`, `reconcile/`, `app/lib/core/theme.dart`, `app/lib/l10n/*.arb`, `app/test/features/` |

- **Ownership change, 11 Dec 2026 (decided by Hemesh):** Karthik is unavailable, so Hemesh took over K7 and the UI redesign. Until further notice, Hemesh's Claude Code session edits Karthik's files on the `hemesh` branch: `app/lib/features/jobs|issue|karigar|returns|reconcile`, `app/lib/core/theme.dart`, `app/lib/l10n/*.arb` and the generated l10n files, `app/test/features/`, and the new `app/lib/widgets/`. `app/lib/core/router.dart` stays frozen. Karthik: check `docs/BUILD_LOG.md` before editing these files again.
- **Only edit files your human owns.** If the task needs a change in someone else's files, stop and write the exact change needed so your human can pass it on.
- Shared files nobody edits without both agreeing: `AGENTS.md`, `CLAUDE.md`, `README.md`, `docs/TEAM_PLAN.md`, `docs/PROJECT_OVERVIEW.md`, `app/lib/core/router.dart` (routes are fixed in task H1).
- Both humans are new to Flutter, Supabase and this stack. Keep code simple and explain what you did in plain words.

## Git: humans only

- **Never run** `git add`, `git commit`, `git push`, `git merge`, `git rebase`, `git reset`, `git checkout`, `git switch`, `git pull`, `git stash` or anything that changes branches or history. Read-only `git status`, `git diff`, `git log` are fine.
- Never work on `main`. Check with `git branch --show-current` at the start; if it says `main`, stop and tell the human.
- At the end of each step, give a block titled **"Commit and push this step"** with the exact commands:
  ```
  git status
  git add <each changed file by name>
  git commit -m "<type>(<area>): <what changed>"
  git push origin <your branch>
  ```
  - List files by name. Never `git add -A` or `git add .`.
  - type: `feat`, `fix`, `test`, `refactor`, `docs`, `chore`. area: `app`, `db`, `functions`, `ci`, `docs`.
  - No `Co-Authored-By` or "Generated with" lines.
- Wait for the human to confirm before the next step.

## Units: never floats for gold or money

| Thing | Stored as | Example |
|---|---|---|
| Weight | whole milligrams (`int`) | 47.700 g → `47700` |
| Purity | parts per thousand | 22K → `916` |
| Wastage | basis points | 3% → `300` |
| Money | paise | ₹12.50 → `1250` |

- All gold maths lives in `app/lib/core/weight_engine.dart` (app) and the `job_balances` view (database). They give identical results. **Never re-implement a formula in a screen**: call the engine.
- Parse typed weights with `parseGramsToMg` (returns `null` for bad input). Show weights with `formatMg`. Never `double`.
- Excess rule A: excess is 0 when loss is within the allowance, otherwise loss minus allowance.
- Demo job A-214: 50.000 g of 22K issued; 47.700 g pieces + 0.550 g scrap returned; 3% wastage → fine gold issued 45800, returned 44197, loss 1603, allowance 1374, excess 229 mg (0.250 g of 22K).

## Product rules (never break these)

1. **AI never calculates weights or money.** Lyzr and Sarvam only explain, summarise, suggest or speak numbers that the engine or database already produced.
2. **The ledger is append-only.** Never update or delete ledger entries or confirmations. Corrections are new `adjustment` entries.
3. **An entry counts only when both the jeweller and the karigar confirmed it.** Settlements need both.
4. **The karigar sees his full account.**
5. **Secrets never go in the app or in Git.** The Supabase anon key is allowed in `app/env.json` (git-ignored). The service_role, Lyzr and Sarvam keys live only in Supabase Edge Function secrets.

## App rules (Flutter)

- Screens get data **only through the repositories in `app/lib/data/repositories.dart`**, read via the Riverpod providers in `app/lib/data/providers.dart`. Screens never import `supabase_flutter` and never write SQL.
- Build and test screens against the **fake repositories** (`app/lib/data/fake_repositories.dart`). They behave like the real database with demo data, so screens work before the backend is wired in.
- State: `flutter_riverpod`. Navigation: `go_router` using the names in `AppRoutes`. No new packages without asking Hemesh (he owns `pubspec.yaml`).
- Must build for **web and Android**. No `dart:io` in shared code.
- All visible text comes from the `.arb` files (English, Kannada, Hindi). No hard-coded strings in widgets.
- Karigar screens: buttons at least 56 px tall, icon plus label, large weight text.
- Show loading, empty and error states on every screen that loads data.
- Keep it simple: no code generation (freezed, build_runner), no extra architecture layers.

## Database rules (Supabase)

- Change the schema only with a **new** migration file in `supabase/migrations/`. Never edit an old migration.
- Every schema change needs database tests in `supabase/tests/` that pass with `bash supabase/tests/run.sh`.
- Edge Functions (TypeScript, Deno) live in `supabase/functions/<name>/` and read secrets from the environment only.

## Document every step

Before handing over each step, add an entry to the **top** of your human's build log (newest first):
- Hemesh: `docs/BUILD_LOG.md`
- Karthik: `docs/BUILD_LOG_KARTHIK.md`

(Two files, so the two branches never clash.) Format:

```
### <YYYY-MM-DD HH:MM> · <Hemesh | Karthik> · <task id> · <one-line title>
**What:** what was built or changed, in 1–3 plain sentences.
**Why:** the reason, and any alternative rejected.
**Files:** each file created or changed, with one line on its purpose.
**How to check:** commands run and their real result.
**Learned:** any new Flutter/Supabase/Lyzr concept, explained for a beginner. "—" if none.
**Problems:** errors hit and how they were fixed. "—" if none.
```

Never edit or delete old log entries.

## Definition of done (every step)

1. In `app/`: `flutter analyze` shows no issues and `flutter test` passes. For database work: `bash supabase/tests/run.sh` passes.
2. **Show the real command output.** Never say something works without running it.
3. Only your human's files changed (check with `git status`), plus their build log.
4. A short plain explanation of what changed and how it fits the whole app.
5. The "Commit and push this step" block.

If a test fails and you can't fix it in two tries, stop and explain. Never weaken or delete a test to make it pass.

## Never

- Commit, push, merge, or switch branches.
- Edit files outside your human's area, or old migrations.
- Put secrets, `env.json` or API keys in code, commands or logs.
- Calculate gold or money anywhere except the weight engine and `job_balances`.
- Add packages, rename routes or change the repository contract without asking.
- Delete or weaken tests.
