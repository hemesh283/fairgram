# FairGram architecture and build plan

> **Update 8 Dec:** the day plan and ownership in this file are replaced by [`docs/TEAM_PLAN.md`](TEAM_PLAN.md). For the current overview, see [`docs/PROJECT_OVERVIEW.md`](PROJECT_OVERVIEW.md).

## What we're building

A jeweller gives gold to a karigar by weight. FairGram records each handover once, both sides confirm it, and when the work comes back the app checks the loss against the agreed wastage. AI agents explain results, help settle disputes and chase deadlines. Settlements need both approvals, then the karigar is paid by UPI.

## The demo flow (build in this order)

1. **Login:** "Try as Jeweller" / "Try as Karigar" buttons (demo accounts), plus "Reset demo".
2. **Jeweller: job list.**
3. **New job and issue:** karigar, description, purity, wastage %, due date, occasion date. Weight from a scale photo (Android) or typed (web).
4. **Karigar: confirm.** Big card per pending entry, a ▶ button plays the entry in Kannada, then ✓ Confirm or ⚑ Flag.
5. **Job timeline:** every entry in order, ✓✓ once both confirmed, and a red warning if the hash chain is broken.
6. **Return:** pieces and scrap, each weighed and confirmed.
7. **Reconcile:** issued, returned, loss, allowance, excess (from `job_balances`); the agent's explanation; settlement options; both approve.
8. **Payment:** UPI link for the labour amount.

## Repo layout

```
fairgram/
├── CLAUDE.md
├── README.md
├── docs/ARCHITECTURE.md, DEMO_SCRIPT.md
├── app/                         Flutter (Android + web)
│   ├── lib/
│   │   ├── main.dart
│   │   ├── core/                weight_engine.dart, theme, l10n
│   │   ├── data/                supabase client, models, repositories
│   │   └── features/
│   │       ├── login/
│   │       ├── jobs/            list, timeline
│   │       ├── issue/           new job + scale photo
│   │       ├── returns/
│   │       ├── reconcile/       result, agent explanation, settlement
│   │       ├── karigar/         big-button home, voice, confirm or flag
│   │       └── payment/
│   ├── test/                    unit + widget tests
│   └── integration_test/        the whole demo flow
├── supabase/
│   ├── migrations/              schema, ledger rules, row level security
│   ├── functions/               agent-reconcile, agent-dispute, agent-deadline, tts, reset-demo
│   ├── seed.sql                 demo accounts and data
│   └── tests/                   database tests (plain SQL, run in CI)
└── .github/workflows/ci.yml     flutter analyze + test, database tests
```

## Packages (keep to these unless there's a strong reason)

| Package | Purpose |
|---|---|
| `supabase_flutter` | database, auth, Edge Function calls |
| `flutter_riverpod` | state |
| `go_router` | navigation |
| `google_mlkit_text_recognition`, `image_picker` | scale photo → weight (Android only) |
| `just_audio` | play Kannada voice |
| `url_launcher` | UPI payment link |
| `flutter_localizations`, `intl` | English, Kannada, Hindi |

## Data model (Supabase Postgres)

- `profiles`: id, role (jeweller | karigar), name, phone, language
- `relationships`: jeweller ↔ karigar, default wastage, labour rate
- `jobs`: code, relationship, description, purity, wastage (copied from the relationship's default when not given), due date, occasion date, status, archived_at (set by Reset demo; nothing is deleted)
- `ledger_entries`: append-only; entry_no (1, 2, 3… per job), kind (issue | return_piece | return_scrap | adjustment | settlement | payment), gross_mg, stone_mg, purity_ppt (defaults to the job's), generated fine_mg, amount_paise (settlement and payment only), photo, note, corrects_entry (adjustments only), created_by, created_at, prev_hash, hash. entry_no, created_by, created_at and both hashes are set by the database, not the app.
- `entry_confirmations`: append-only; entry, party, confirmed | flagged, channel, comment. One per party per entry; the person who creates an entry confirms it with a separate row.
- Adjustments: an adjustment holds the corrected weights of an issue or return entry. Once both agree to it, it counts as that entry's kind and the original stops counting; if there are several, the newest agreed one wins.
- Views: `entry_status` (agreed when both confirmed; flagged if either flagged), `job_balances` (the numbers, agreed entries only)
- Reconcile rules (same in `job_balances` and `app/lib/core/weight_engine.dart`): fine gold is rounded per entry, then summed; loss = issued − returned (may be negative); excess = loss − allowance, never below 0; within allowance when loss ≤ allowance; looks wrong when returned > issued
- Function: `verify_job_chain(job)` returns tampered entries

Database rules: no update/delete on the two append-only tables (trigger + revoked privileges), a SHA-256 hash chain per job set by a trigger, row level security so only the two parties see or touch a job.

## AI (Lyzr) and voice

The app never calls Lyzr or Sarvam directly. It calls a Supabase Edge Function, which reads numbers from the database, calls the service with its secret key, and returns text or audio.

| Agent (Lyzr) | Input | Output |
|---|---|---|
| Reconcile explainer | `job_balances` row, job details, language | 2–3 plain sentences in the reader's language |
| Dispute mediator | both versions, photos, karigar's past wastage | side-by-side summary and 2–3 options; never a verdict |
| Deadline nudge | due date, occasion date, last update | message to the karigar, warning to the jeweller |

Voice: Sarvam text-to-speech for Kannada and Hindi read-backs, stored in Supabase Storage, played with `just_audio`.

Plain code, not AI: reading the scale (ML Kit + number parsing), all arithmetic, UPI links.

## Testing

| Layer | Where | Proves |
|---|---|---|
| Weight engine unit tests | `app/test/` | every formula, the demo numbers |
| Database tests | `supabase/tests/`, run in CI on a temporary Postgres | append-only, two-party agreement, row level security, tamper detection, demo numbers |
| Widget tests | `app/test/` | reconcile screen shows the right numbers and options |
| Integration test | `app/integration_test/` | the whole demo flow on the emulator |
| Manual | cheap Android phone, every evening | the real thing works |

## Finale moments

1. The karigar's phone reads the entry aloud in Kannada.
2. A weight edited directly in the database turns the timeline red: "Entry #2 was changed after both parties signed it."

## Day plan

| Date | Done by evening (shown on the phone) |
|---|---|
| 4 Dec | Flutter project in `app/` builds for Android + web; database migration live; demo logins |
| 5 Dec | Create a job, issue gold; it appears in the list |
| 6 Dec | Karigar confirms; ✓✓ on the timeline |
| 7 Dec | Return and reconcile with real numbers |
| 8 Dec | Scale photo fills the weight (Android) |
| 9 Dec | Lyzr reconcile + dispute agents |
| 10 Dec | Kannada voice, deadline agent, UPI |
| 11 Dec | Tamper detection on screen, web deploy, Reset demo, integration test |
| 12 Dec | Feature freeze; record demo video (scrcpy) |
| 13 Dec | Buffer, APK release, submit by 6 PM |

## Out of scope for the prototype (roadmap only)

IVR/SMS, full offline sync, multi-shop dashboards, lending/trust score, refiner tracking, HUID module, WhatsApp (only if 10 Dec finishes early).
