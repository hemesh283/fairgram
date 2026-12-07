# FairGram: rules for every Claude session

FairGram is a two-party gold ledger for jewellers and karigars (artisan goldsmiths) on job-work, built for the Tech4Bharat 2026 hackathon (Theme 2 Jeweltech, Problem 2.2). Read `docs/ARCHITECTURE.md` before your first task in a session.

**Deadline: prototype submission 13 Dec 2026, 11:59 PM IST.** Feature freeze 12 Dec. Prefer a smaller thing that works on the phone over a bigger thing that doesn't.

## About the developer

Hemesh is the only developer, on Windows, and this is his **first Flutter project**. So:
- Keep code simple and readable. No clean-architecture layers, no code generation (freezed, build_runner) unless asked.
- After each task, explain what you changed in 3–5 plain sentences, including any Flutter concept he should learn from it.
- When a command fails because of his machine (Android SDK, PATH, Gradle), stop and tell him exactly what to do. Don't work around it in code.

## Repo layout and ownership

| Folder | Contents | Owned by |
|---|---|---|
| `app/` | Flutter app (Android + web) | App session |
| `supabase/` | migrations, Edge Functions, database tests | Backend session |
| `docs/` | architecture, demo script | anyone |
| `.github/workflows/` | CI | Backend session |

If you are the App session, don't edit `supabase/`, and vice versa. If your task needs a change on the other side, stop and describe the change needed instead.

## Units: never floats for gold or money

| Thing | Stored as | Example |
|---|---|---|
| Weight | whole milligrams (`int`) | 47.700 g → `47700` |
| Purity | parts per thousand | 22K → `916` |
| Wastage | basis points | 3% → `300` |
| Money | paise | ₹12.50 → `1250` |

- Fine gold = `((gross_mg - stone_mg) * purity_ppt + 500) ~/ 1000` (rounded half up).
- Allowance = `(issued_fine_mg * wastage_bp + 5000) ~/ 10000`.
- These formulas live in exactly two places: `app/lib/core/weight_engine.dart` and the `job_balances` view in the database. They must give identical results. Their tests share the demo numbers below.
- Parse user-typed or scanned weights from strings straight to milligrams. Never via `double`.

**Demo job (used in tests, demo data and the pitch):** 50.000 g of 22K issued; 47.700 g of pieces and 0.550 g of scrap returned; 3% wastage. Expected fine gold: issued 45800, returned 44197, loss 1603, allowance 1374, excess 229 mg (= 0.250 g of 22K).

## Non-negotiable product rules

1. **AI never calculates weights or money.** Agents read numbers from the engine or the `job_balances` view, then explain, summarise or suggest. They never output a number that is saved.
2. **The ledger is append-only.** No update or delete on ledger entries or confirmations, ever. Corrections are new `adjustment` entries.
3. **An entry counts only when both the jeweller and the karigar have confirmed it.** Settlements need both approvals.
4. **The karigar sees his full account.**
5. **Secrets never go in the app or in Git.** The Supabase anon key may be in the app; the service_role key, Lyzr key and Sarvam key live only in Edge Function secrets.

## Flutter conventions

- State: `flutter_riverpod`. Navigation: `go_router`. Backend: `supabase_flutter`.
- One folder per feature under `app/lib/features/`, as in `docs/ARCHITECTURE.md`.
- **The app must build for web as well as Android.** Don't import `dart:io` in shared code. Android-only features (ML Kit scale reading) sit behind `kIsWeb` checks with a typed-weight fallback.
- All user-facing text goes through the localisation files (English, Kannada, Hindi). No hard-coded strings in widgets.
- Big touch targets (at least 56 px) and icons with labels on karigar screens.

## Git: Hemesh commits and pushes, Claude never does

Claude never runs `git add`, `git commit`, `git push`, `git reset`, `git rebase` or anything else that changes git history. These are also blocked in `.claude/settings.json`. Read-only commands (`git status`, `git diff`, `git log`) are fine.

Every numbered step in a prompt ends as its own commit, made by Hemesh, so any step can be undone on its own:

1. Finish the step and write its `docs/BUILD_LOG.md` entry.
2. Run the checks for what you changed: `flutter analyze` and `flutter test` in `app/` for app changes; the database tests for `supabase/` changes. Show the output.
3. If they fail, fix them first. Never hand over a step with failing code or tests. If you can't fix it in two tries, stop and tell me.
4. End the step with a block titled **"Commit and push this step"** with the exact commands for Hemesh to paste into the terminal (Git Bash or PowerShell, from the repo root):
   ```
   git status
   git add <each changed file, listed by name> docs/BUILD_LOG.md
   git commit -m "<type>(<area>): <what changed>"
   git push origin main
   git log --oneline -3
   ```
   - List files by name; never `git add -A` or `git add .`. Never include `app/env.json` or any secret.
   - Message format: type is `feat`, `fix`, `test`, `refactor`, `docs` or `chore`; area is `app`, `db`, `functions`, `ci` or `docs`. For example `feat(app): add new job form with weight parsing`.
   - No attribution lines in the message: no `Co-Authored-By:`, no "Generated with Claude Code".
   - Add one line on what to look for: after the commit, `git status` should say "nothing to commit, working tree clean"; after the push, the top line of `git log` is this step's commit. If anything unusual is needed (a pull first, a new branch), say so and give those commands instead.
5. Wait for Hemesh to confirm the commit and push worked before starting the next step.

## Document every step in docs/BUILD_LOG.md

Before handing over each step, add an entry to the **top** of `docs/BUILD_LOG.md` (newest first); it goes into that step's commit. Use this exact format:

```
### <YYYY-MM-DD HH:MM> · <App | Backend> · <one-line title>
**What:** what was built or changed, in 1–3 plain sentences.
**Why:** the reason, and any alternative considered and rejected.
**Files:** each file created or changed, with one line on its purpose.
**How to check:** the commands run and their result (e.g. `flutter test`: 24 passed).
**Learned:** for Flutter, Dart, Supabase or Lyzr concepts used for the first time, a short plain explanation for a beginner. Write "—" if nothing new.
**Problems:** errors hit and how they were fixed, with the key error line. Write "—" if none.
```

Also record any decision that changes the plan (a package swapped, a feature cut, a schema change) under a `**Decision:**` line in that entry, and update `docs/ARCHITECTURE.md` to match in the same step.

`docs/BUILD_LOG.md` is the full history: never rewrite or delete old entries, only add. `docs/PROGRESS.md` stays the short end-of-day status.

Never put `app/env.json`, API keys, the service_role key, or anything in `.gitignore` into the commit commands.

## Definition of done (every task)

1. `flutter analyze` shows no errors (run in `app/`).
2. `flutter test` passes (run in `app/`).
3. For database changes: the database tests pass.
4. **Show the actual command output** in your reply. Never say something works without running it.
5. Every step touches only your own folder plus `docs/BUILD_LOG.md`, and has its build-log entry.
6. Every step ends with the "Commit and push this step" commands for Hemesh. Claude never commits or pushes.

If a test fails and you can't fix it in two tries, stop and explain. Don't weaken or delete a test to make it pass.
