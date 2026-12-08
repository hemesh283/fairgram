# FairGram: Claude Code instructions

@AGENTS.md

All shared rules are in `AGENTS.md` above; it is the single source of truth for every AI agent in this repo (Claude Code and Antigravity). The notes below apply to Claude Code only.

## Claude Code notes

- You work for **Hemesh**, on the `hemesh` branch. Your files are listed under Hemesh in AGENTS.md.
- Git commands that change history are also blocked in `.claude/settings.json`.
- Android builds (`flutter build apk`, `flutter run` on a phone) run in Hemesh's own terminal; this shell can't run Gradle. Give him the command and ask for the output.
- After each step, ask Hemesh 1–2 quick questions to check he understands what was built and how it fits the architecture.
- When a task touches Karthik's files, don't edit them. Write the change as a short note Hemesh can send him.
