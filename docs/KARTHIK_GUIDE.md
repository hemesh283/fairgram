# Karthik's guide: working on FairGram with Antigravity

You build FairGram's screens. Antigravity writes most of the code; you decide, check and commit. This page covers setup, the daily git routine, how to give Antigravity a task, and what to do when something goes wrong.

Read first (15 minutes): `docs/PROJECT_OVERVIEW.md` for what FairGram is, then your tasks (K0–K6) in `docs/TEAM_PLAN.md`.

## 1. One-time setup (morning of 9 Dec)

1. **GitHub access.** Accept the collaborator invite Hemesh sends to your GitHub account (check your email or github.com/notifications).
2. **Git.** Install [Git for Windows](https://git-scm.com/downloads/win). Then, in PowerShell:
   ```
   git config --global user.name "Karthik S"
   git config --global user.email "<the email on your GitHub account>"
   ```
3. **Flutter.** Download the stable Windows zip from [Install Flutter manually](https://docs.flutter.dev/install/manual) and extract it to `C:\Users\<you>\dev\flutter` (no spaces, no OneDrive). Add `%USERPROFILE%\dev\flutter\bin` to your user **Path** (Start → "Edit environment variables for your account"). Open a new PowerShell and run `flutter doctor`. You only need **Chrome** to be green; Android isn't needed for your work.
4. **Get the code:**
   ```
   cd D:\Projects
   git clone https://github.com/hemesh283/fairgram.git FairGram
   cd FairGram
   git switch -c karthik
   git push -u origin karthik
   ```
   The last two lines create your branch, `karthik`, and put it on GitHub. You do this once.
5. **Check the app runs:**
   ```
   cd app
   flutter pub get
   flutter run -d chrome
   ```
   The FairGram login screen should open in Chrome. Press `q` in the terminal to stop.
6. **Antigravity.** Open the `FairGram` folder (the repo root, not `app/`). Antigravity reads `AGENTS.md` there automatically. Check it: ask the agent *"What are the rules for this repo, and which files am I allowed to change?"* It should mention your branch, your folders, and that it must never commit or push.
7. **Make the agent ask before running commands.** In Antigravity's settings, set terminal command execution to require your approval, so you see every command before it runs.

## 2. Your daily git routine

You always work on **your branch, `karthik`**. `main` is the shared, working version; nobody commits to it directly.

**Every morning, and after Hemesh tells you he merged something:**
```
cd D:\Projects\FairGram
git switch karthik
git pull origin main
```
This brings the latest shared work into your branch. If it prints `CONFLICT`, see section 5.

**After each step Antigravity finishes:**
1. Check it yourself (section 4).
2. Run the "Commit and push this step" commands the agent gives you. They look like:
   ```
   git status
   git add app/lib/features/jobs/jeweller_home_screen.dart docs/BUILD_LOG_KARTHIK.md
   git commit -m "feat(app): show job list on jeweller home"
   git push origin karthik
   ```
3. Before running them, read `git status`: every file listed should be one of yours (see `docs/TEAM_PLAN.md` → Ownership). If a file belongs to Hemesh, **don't add it**. Ask the agent why it changed it and tell it to undo that change.

**When a task (K1, K2…) is finished:**
1. On GitHub, open the repo. A yellow banner offers **"Compare & pull request"** for `karthik`; click it (or go to **Pull requests → New**, base `main`, compare `karthik`).
2. Title it with the task ID, e.g. `K1: jeweller job list`. In the description, write two lines on what it does and how you checked it.
3. Wait for the CI check to turn green ✓. If it's red ✗, click **Details**, copy the error, and give it to Antigravity: *"CI failed with this error: … Fix it."*
4. Message Hemesh. He reviews and merges. Then run the morning commands again to bring `main` back into your branch.

## 3. Giving Antigravity a task

One task per conversation. Start each one with this prompt, changing the task ID:

```
Read AGENTS.md, docs/PROJECT_OVERVIEW.md and docs/TEAM_PLAN.md. Do task K1 from docs/TEAM_PLAN.md, and only that task.

Before writing any code:
1. Run `git branch --show-current` and confirm it says karthik.
2. Explain in 3–4 lines what you will build, which files you will create or change, and why.
3. Wait for my OK.

While building:
- Use only the repositories and models in app/lib/data/ (the fake ones are fine). Don't change anything in app/lib/data/.
- Use weight_engine.dart for every weight or money calculation.
- All text goes in the .arb files (English, and the same English text in Kannada and Hindi for now).

When done:
- Run `flutter analyze` and `flutter test` in app/ and show me the real output.
- Add an entry to docs/BUILD_LOG_KARTHIK.md in the format AGENTS.md gives.
- Explain in plain words what you built and how it fits the app.
- Give me the "Commit and push this step" commands. Don't run them yourself.
```

If a task is big, ask the agent to split it into steps and do one step at a time, each with its own commit.

## 4. How to check the agent's work

In PowerShell, from `D:\Projects\FairGram\app`:

| Check | Command | Good result |
|---|---|---|
| Code problems | `flutter analyze` | `No issues found!` |
| Tests | `flutter test` | `All tests passed!` |
| See the screen | `flutter run -d chrome` | Your screen works with the demo data (job A-214) |

While `flutter run` is going: `r` reloads after a change, `R` restarts, `q` quits.

Also check by eye: does the screen do what the task's "Done when" says? Is the text readable, and are the buttons big enough on the karigar screens?

## 5. When something goes wrong

| Problem | What to do |
|---|---|
| `git pull` says **CONFLICT** | Don't try to fix it, and don't ask Antigravity to. Run `git merge --abort` and message Hemesh with the output. |
| `git push` is rejected | Run `git pull origin karthik`, then push again. If that conflicts, see above. |
| You committed a file that isn't yours | Don't push. Message Hemesh. |
| Agent wants to change `app/lib/data/`, `pubspec.yaml`, `router.dart` or `supabase/` | Say no. Ask it to write down the change it needs; send that to Hemesh. |
| Agent wants to add a package | Ask Hemesh first. |
| `flutter test` fails and the agent can't fix it in two tries | Stop and message Hemesh with the output. |
| You're stuck for more than 30 minutes | Message Hemesh. Asking early saves the day. |

## 6. Do and don't

**Do**
- Work only on the `karthik` branch.
- Pull `main` into your branch every morning and after every merge.
- Commit after every step, with the agent's message.
- Read `git status` before every `git add`.
- Keep your build log, `docs/BUILD_LOG_KARTHIK.md`, filled in. It's how you'll explain your work to the mentor and judges.

**Don't**
- Commit or push to `main`.
- Use `git add .` or `git add -A`.
- Let the agent run git commands, or edit files outside your folders.
- Put passwords or keys anywhere in the code. You don't need any: you build against fake data.
- Calculate weights or money in a screen; always call `weight_engine.dart`.
