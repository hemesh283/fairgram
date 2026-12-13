# FairGram: project overview

> **Snapshot from 8 December 2026.** This was the plan and status when the build started. For what is built now, see the [README](../README.md); for every step since, see the [build log](BUILD_LOG.md).

**Fair to the gram, for both sides of the counter.**
Team Igniteex (Sri Krishna College of Engineering and Technology) · Tech4Bharat 2026 · Theme 2 Jeweltech · Problem 2.2
Status as of 8 Dec 2026. Prototype due 15 Dec 2026.

## 1. The problem

Jewellers give gold to karigars (artisan goldsmiths) by weight to make jewellery. The weight goes on a slip or in a notebook, the wastage allowance is agreed by word of mouth, deadlines are chased by phone, and accounts are settled at month end. Each side keeps its own numbers, so when a piece comes back a little short there's no shared record to check against. The result: disputes, gold nobody can explain, pieces late for weddings, and karigars paid weeks late.

Existing jewellery software (Tally, OMGOLD, Joolet) keeps only the jeweller's record. The karigar has no copy and no say.

## 2. Our solution

**One shared gold ledger that both the jeweller and the karigar confirm.**

1. The jeweller records gold issued to the karigar.
2. The karigar sees the entry (and can hear it read aloud in Kannada) and confirms it, or flags a mistake.
3. When the work comes back, pieces and scrap are weighed and recorded, and confirmed by both.
4. FairGram compares the actual loss with the agreed wastage, to the milligram.
5. An AI agent explains the result in plain words and, if there's a dispute, sets out both sides and fair options. It never decides.
6. Both approve the settlement.

Nothing counts until both sides confirm, and no entry can ever be edited or deleted, only corrected by a new entry. Every entry is linked to the one before it by a hash, so any tampering is detected.

## 3. Architecture

```mermaid
flowchart LR
    App["Flutter app<br/>Android + web<br/>screens + weight engine"]
    subgraph Supabase["Supabase (backend)"]
        Auth["Auth<br/>demo logins"]
        DB["Database<br/>ledger + rules"]
        Fn["Edge Functions<br/>hold secret keys"]
    end
    Lyzr["Lyzr agents<br/>explain, settle"]
    Sarvam["Sarvam AI<br/>Kannada voice"]
    App --> Auth
    App --> DB
    App --> Fn
    Fn --> DB
    Fn --> Lyzr
    Fn --> Sarvam
```

| Part | What it does | Why it exists |
|---|---|---|
| **Flutter app** | The screens for jeweller and karigar, on Android and in a browser from one codebase. Contains the **weight engine**, which turns "47.7 g" into exact milligrams and calculates fine gold, loss, allowance and excess | One app for phones and for judges in a browser; all gold maths in one tested place |
| **Supabase Auth** | Logs people in | So each person sees only their own jobs |
| **Supabase Database** | Stores the ledger and enforces the rules: append-only, two-party confirmation, hash chain, privacy (row level security), and the balance calculation | Rules in the database can't be bypassed by a modified app |
| **Edge Functions** | Small server programs the app calls for AI and voice | The Lyzr and Sarvam keys are secret; on a phone anyone could extract them |
| **Lyzr agents** | Explain balances in plain language; summarise disputes with fair options | The hackathon's agentic-AI track; Lyzr is the AI partner |
| **Sarvam AI** | Reads entries aloud in Kannada | Many karigars are more comfortable listening than reading |

**Key design rule: AI never calculates weights or money.** Numbers come only from the weight engine and the database; AI only explains them.

**Example flow: issuing gold.** The jeweller types 50.000 g → the weight engine makes it 50000 mg → saved to the database (hash added) → the karigar's app shows it → he taps Confirm → the database records his confirmation → the entry now counts. Tapping ▶ asks an Edge Function, which asks Sarvam for Kannada audio.

**Units.** Weights are whole milligrams, purity is parts per thousand (22K = 916), wastage is basis points (3% = 300), money is paise. No decimals anywhere, so no rounding surprises.

## 4. What's built (8 Dec)

| Part | Status | Evidence |
|---|---|---|
| Flutter app foundation: login screen, navigation, theme, English/Kannada/Hindi setup | ✅ | Builds for Android and web |
| Weight engine: parsing, fine gold, allowance, excess | ✅ | 89 automated tests; demo numbers exact |
| Database: tables, append-only ledger, hash chain, two-party agreement, balances, privacy rules, demo data | ✅ | 7 database test files covering the demo numbers, append-only, outsiders blocked, adjustments and tamper detection |
| CI: all tests run on GitHub for every change | ✅ | `.github/workflows/ci.yml` |
| Supabase project live with demo data | ✅ | Done 9 Dec: job A-214 in the live database |
| App screens after login | ⬜ | Starting 9 Dec |
| AI (Lyzr) and voice (Sarvam) | ⬜ | 10–11 Dec |
| Web link for judges | ⬜ | 11 Dec |

Full step-by-step history: `docs/BUILD_LOG.md`.

## 5. What's next (9–13 Dec)

The work is split by layer so two people can build in parallel (details: `docs/TEAM_PLAN.md`):

- **Hemesh**: the app's data layer (how the app talks to Supabase), Reset demo, the Lyzr agents, Kannada voice, the web link, final integration.
- **Karthik**: the screens: jeweller job list, new job and issue gold, karigar confirm, job timeline, returns, reconcile and settlement.

They meet at an agreed **app contract** (data models and repositories). Karthik builds screens against a fake version with demo data while Hemesh builds the real one, then the real one is switched in.

| Date | Milestone |
|---|---|
| 9 Dec | App contract + fake data; jeweller job list |
| 10 Dec | Real logins; new job; karigar confirm; Reset demo; Lyzr agents |
| 11 Dec | Timeline, returns, reconcile; Kannada voice; web link |
| 12 Dec | Integration, feature freeze, APK, demo video |
| 13 Dec | Submit by 6 PM |

## 6. The final outcome (13 Dec)

What the judges get:
- **A working app**: Android APK and a web link with "Try as Jeweller" / "Try as Karigar" demo logins.
- **The demo flow**: jeweller issues 50.000 g of 22K gold → karigar hears it in Kannada and confirms → pieces (47.700 g) and scrap (0.550 g) returned → FairGram shows 0.250 g more than the agreed 3% wastage → the AI explains it and offers fair options → both approve the settlement.
- **The tamper moment**: a weight edited directly in the database is flagged on screen as "changed after both parties signed".
- **The repo**: code, tests passing in CI, architecture and build log.
- **A 2–3 minute demo video**, plus the deck.

If time runs short, we cut in this order: dispute help, web link, voice. The core demo flow and the ledger rules are never cut.

## 7. Team

| Member | Role |
|---|---|
| Hemesh Prasad S | Lead developer: backend, data layer, AI integration, integration |
| Karthik S | App screens |
| Jenosh Immanuvel C | Field research: interviews with jewellers and karigars |

User research: Jenosh carried out the field interviews, using the [field interview guide](FIELD_INTERVIEW_GUIDE.md).

## 8. How we use AI to build

We use Claude (Claude Code) and Google Antigravity as coding assistants. The team chooses the problem, makes the decisions, reviews every change, runs the tests and makes every commit. Rules for the AI tools are in `AGENTS.md`. Every step is recorded in the build logs.

## 9. Risks we're managing

| Risk | How we handle it |
|---|---|
| Little time; both developers new to Flutter and Supabase | Work split by layer; fake data so screens don't wait for the backend; daily merges; a clear cut list |
| Two people and two AI tools changing the same code | File ownership rules, separate branches, pull requests with CI, one shared rules file (`AGENTS.md`) |
| Wrong numbers | All gold maths in one place with tests; database and app tested against the same demo numbers |
| AI making up numbers | AI never calculates; it only explains numbers our code produced |
