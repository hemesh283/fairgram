# FairGram

**A trust and reconciliation platform for the jewellery job-work ecosystem.**

Every gram a jeweller gives a karigar (artisan goldsmith), and every gram that comes back, is confirmed by both sides, reconciled to the milligram, and explained in the karigar's own language.

> Built for **Tech4Bharat 2026** (GAVS Hackathon) · Theme 2: Jeweltech · Problem 2.2: *Gold given to karigars for job-work is tracked on trust, and disputes follow.*

| | |
|---|---|
| **Live web app** | https://hemesh283.github.io/fairgram/ (no install, works on a phone's browser too) |
| **Android app** | [FairGram-1.0.0.apk](https://github.com/hemesh283/fairgram/releases/download/v1.0.0/FairGram-1.0.0.apk) (about 56 MB, Android 7 or newer) |
| **Demo video** | *link added at submission* |
| **Status** | Working prototype on real cloud services (database, AI agents, voice), with demo data. [What's built](#whats-built-and-whats-planned) and what's planned are listed separately. |

---

## In 30 seconds

- **The problem:** gold worth lakhs moves between jewellers and karigars every day, recorded on slips, in notebooks and on trust. Each side keeps its own numbers, wastage is agreed by word of mouth, and deadlines slip. When things don't match, there is no shared record to settle on.
- **What FairGram does:** one shared ledger that **both sides sign**. An entry counts only when the jeweller **and** the karigar confirm it, and nothing can be edited or deleted. A **calculation engine** reconciles every job to the milligram. **AI agents** explain the result in plain words and help both sides settle a disagreement fairly, but they never calculate and never decide.
- **Who it's for:** jewellers who give out gold for job-work, and the karigars who make the pieces, including people with low literacy (voice in four languages, large buttons).

## Try it in 2 minutes

1. Open the **[live app](https://hemesh283.github.io/fairgram/)** and tap **Reset demo** for a fresh job, A-214 (50.000 g of 22K gold issued to the karigar, 3% agreed wastage).
2. Tap **Try as Karigar**. The issue is waiting for him: tap **Listen** to hear it, then **Confirm**.
3. **Switch role** to the jeweller, open A-214 and record the return: **47.700 g** of pieces and **0.550 g** of scrap.
4. Switch back to the karigar and confirm both returns.
5. Open **Reconcile** on A-214: **0.250 g of 22K** more than the agreed wastage, the AI's plain explanation, and the options to settle.

**See both sides at once:** open the app in a normal window as the jeweller and in an incognito window as the karigar. Each confirmation appears on the other side after a refresh.

The globe button switches between **English, Kannada, Hindi and Tamil**; the sun/moon button switches light and dark themes. Everyone shares the same two demo accounts, so please don't enter real names or business data.

---

## The problem, and what we heard in the field

A jeweller hands a karigar gold by weight and expects finished pieces back, less an agreed wastage allowance (gold lost in melting, filing and polishing). Today:

| Step | How it's handled | What goes wrong |
|---|---|---|
| Issue | Weight written on a slip or in a notebook | Each side keeps its own numbers |
| Wastage | Agreed by word of mouth, per karigar | Nobody can prove what was agreed |
| Deadline | Chased by phone | Pieces miss the customer's wedding date |
| Accounts | Squared at month end | Disputes, and karigars paid weeks late |

Jewellery ERPs (Tally, OMGOLD, Joolet and others) have karigar job-work modules, but they keep **only the jeweller's record**. The karigar has no copy and no say, which is exactly where disputes start.

### Field research

Our team member Jenosh had an in-depth conversation with a **Coimbatore-based gold jewellery dealer with about 20 years in the trade**. He supplies many jewellers in **Chennai, Salem and nearby towns**, and works with karigars from **Tamil Nadu and Bihar** who make that stock.

| What we heard | What it means | How FairGram responds |
|---|---|---|
| The business runs on **trust**: long-standing karigars work within an accepted **range of price and wastage** | Terms are informal and differ from karigar to karigar; nothing written settles a disagreement | The agreed wastage is recorded for each jeweller–karigar pair and each job, and **both confirm it** |
| **Late delivery** is the most common problem, and it causes friction between store owners and dealers | The shared record must carry **commitments** (due dates), not just grams | Each job stores a **due date**, shown on the job to both sides, and an optional **occasion date** (for example the wedding). Reminders are planned |
| Dealers protect themselves by telling karigars an **earlier deadline** than the real one | A workaround for missing trust: neither side can rely on what was agreed | A deadline both sides confirmed is one both can rely on, with no need to pad it |
| Karigars come from **Tamil Nadu and Bihar** | The karigar's language is rarely the shop's language | The karigar side works in **Tamil, Hindi, Kannada and English**, with voice |

**Being honest about the evidence:** this is one in-depth conversation with an experienced person who sees many jewellers and karigars, not a survey. It changed our thinking: we expected gold loss to be the main pain, but late delivery came first. That is why we see FairGram as a platform for **trust and reconciliation of the whole job**, not only a gold tracker. Talking to karigars directly is the first step of our pilot.

---

## What FairGram is: three layers

```
┌───────────────────────────────────────────────────────────┐
│ 3. AI assistance        explains, lays out fair options   │  Lyzr agents, Sarvam voice
│                         never calculates, never decides   │
├───────────────────────────────────────────────────────────┤
│ 2. Reconciliation       one exact answer per job,         │  weight engine + database
│    engine               to the milligram                  │
├───────────────────────────────────────────────────────────┤
│ 1. Shared record        both sides sign every entry;      │  append-only ledger,
│                         nothing edited or deleted          │  hash chain, row security
└───────────────────────────────────────────────────────────┘
```

Gold tracking is the first use. The shared, verified record is the real asset: the same record can later carry payments, delivery commitments and a karigar's verified work history.

## How one job flows

This is the demo job, A-214, as the app runs it today.

```mermaid
sequenceDiagram
    autonumber
    participant J as Jeweller
    participant F as FairGram
    participant K as Karigar
    J->>F: Issues 50.000 g of 22K, wastage 3%, due date
    F-->>K: Entry waiting (he can listen in his language)
    K->>F: Confirms
    J->>F: Records the return: pieces 47.700 g, scrap 0.550 g
    K->>F: Confirms both (or flags one: "Something's wrong")
    F-->>J: Engine: 0.250 g of 22K over the agreed wastage
    F-->>K: The same result, in his language
    F-->>J: AI explains it and lays out fair options
    J->>F: Proposes a settlement
    K->>F: Confirms the settlement
    F-->>J: Settled, signed by both
```

---

## Calculation engine vs AI: a strict separation

Gold is money, so the numbers must be exact and the same for both sides. **Every number comes from the calculation engine. The AI only explains.**

### The engine

- Weights are stored as **whole milligrams** and purity as **parts per thousand** (22K = 916). No floating point, so no rounding drift.
- Everything is reconciled in **fine (pure) gold**, so pieces and scrap of any purity add up correctly.
- The **same formulas** run in the app (`app/lib/core/weight_engine.dart`) and in the database (`job_balances` view), and both are tested against the same numbers.
- Only entries **both sides confirmed** are counted.

### Worked example: job A-214

| | Calculation | Fine gold |
|---|---|---|
| Issued | 50.000 g × 916 / 1000 | 45.800 g |
| Returned | pieces 47.700 g + scrap 0.550 g, each × 916 / 1000 | 44.197 g |
| Loss | issued − returned | 1.603 g |
| Allowance | 3% of issued | 1.374 g |
| **Excess** | loss − allowance (zero if within the allowance) | **0.229 g fine = 0.250 g of 22K** |

Only the excess needs settling.

### The AI

The AI is given these numbers by the server and writes a plain explanation. If its reply contains **any decimal number it wasn't given**, the server rejects the reply and the user sees nothing made up. The AI's answers are saved, so both sides see the same explanation.

---

## The AI agents: what they understand, do and don't do

FairGram uses AI agents (built on Lyzr) at two specific moments of the workflow, not as a chat window.

| | Reconcile agent | Dispute agent |
|---|---|---|
| **When it acts** | When either side opens Reconcile on a job | When an entry has been flagged and someone asks for help to settle |
| **What it understands** | The job's verified numbers, which entries are still waiting or flagged, and the reader's language | The same numbers, **what each side said** about the flagged entries, and the karigar's usual agreed wastage across his other jobs |
| **What it produces** | A plain explanation in English, Kannada, Hindi or Tamil | Each side's position stated neutrally; fair options from a fixed list (*karigar returns the gold*, *deduct from labour*, *accept with a reason*) and when each is fair; a reminder that both must approve |
| **What it can't do** | Calculate: replies with new numbers are rejected | Decide or settle: a settlement still needs both people to confirm |

**Voice** (Sarvam AI) reads any ledger entry aloud in the four languages. The sentence itself comes from a fixed template filled with the engine's numbers, not from AI, so what the karigar hears is exactly what was recorded.

### How this differs from a chatbot or voice assistant

1. **No chat box.** The agents are called at a defined point in the workflow, with data the **server** pulls from the ledger. A user can't feed them numbers or steer them with a prompt.
2. **Grounded and checked.** Replies have a fixed structure; numbers not in the record are rejected; settlement options must come from the allowed list.
3. **Part of the record.** Answers are stored append-only with the job, so both sides read the same explanation.
4. **Neutral by design.** We tested the agents against attempts to manipulate them (for example a comment telling the AI to call the jeweller a cheat), in all four languages, and fixed wording that leaned to one side.

### Honest limit, and where the agents go next

Today's agents **understand and assist, but don't initiate**: they act when a person opens Reconcile or asks for help. We built the trust layer first on purpose, because agents that act on their own are only safe on a record both sides already trust. The planned agents are the ones that initiate:

| Planned agent | Would initiate | Would never |
|---|---|---|
| **Deadline** | Check in with the karigar before the due date and warn the jeweller early | Change a due date |
| **Intake** | Turn a scale photo or a voice note into a draft entry | Save an entry without both confirmations |
| **Payment** | Send a UPI request once both approve a settlement | Move money without both approvals |

---

## Trust and safety by design

| Rule | How it's enforced |
|---|---|
| An entry counts only when both confirm | The database works out each entry's status from both decisions; the app can't override it |
| Nothing is edited or deleted | Database triggers and permissions block every update and delete on the ledger; a mistake is flagged and a new entry is recorded |
| Tampering is visible | Each entry carries a SHA-256 hash of the one before it. If a weight is changed directly in the database, the job's timeline shows a warning |
| Each person sees only their own jobs | Row level security in the database, not just in the app |
| The karigar sees his full account | His side lists all his jobs and every entry, not only what the jeweller chooses to show |
| Secret keys never reach the phone | AI and voice calls go through server functions that hold the keys; the app only carries the public key that row level security protects |
| AI can't change the record | AI answers are stored separately and append-only; they never write a weight or an amount |

### What happens when…

- **…the karigar disagrees with an entry?** He taps **Something's wrong** and says why. The entry stays flagged and doesn't count; the jeweller records a corrected entry, which both confirm. The flagged one stays in the history.
- **…one side never confirms?** The entry stays pending and doesn't count in the balance. Both sides can see what is waiting.
- **…someone edits the database directly?** The hash chain breaks and the timeline shows which entries were altered.
- **…the AI makes something up?** A reply with a number that isn't in the record is rejected; a reply with an option that isn't allowed is rejected. The ledger is never touched by AI.
- **…someone tries to talk the AI into taking sides?** Comments are treated as data, not instructions; the agent still lays out both positions and doesn't decide.
- **…the returned gold is more than was issued?** The engine marks the job as looking wrong instead of showing a negative loss.
- **…there's no internet?** The prototype needs a connection to save an entry, and says so. Offline recording with later sync is planned.
- **…the karigar can't read?** Every entry can be played aloud in Tamil, Hindi, Kannada or English, and the karigar screens use large buttons with icons and labels.

---

## Built for the people who will use it

| Need | In the prototype |
|---|---|
| **Low literacy** | Voice for every entry; icons with labels; one main action per card; buttons at least 56 px tall |
| **Many languages** | English, Kannada, Hindi and Tamil for screens, AI explanations and voice; switch any time with the globe button |
| **Low-cost phones** | Android 7 or newer, plus a web version that works in any phone browser |
| **Limited connectivity** | Honest gap: saving an entry needs a connection. Saved AI answers and voice clips are reused instead of fetched again; offline recording with later sync is planned |

---

## Adoption: how both sides join and stay

**How they join**
1. **The jeweller joins first.** He has the problem at scale and already works with the karigars.
2. **He brings his karigars on board.** Karigars use FairGram **free**: confirm with a tap, listen in their own language.
3. **Karigars spread it.** A karigar works for several jewellers and dealers, so each karigar on FairGram is a reason for the next shop to join.
4. **Start through people the trade already trusts.** Dealers like the one we interviewed sit between many jewellers and karigars, and are the natural first partners for a pilot.

**Why they would trust it**
- The karigar sees the **same full account** as the jeweller.
- **Nothing can be edited or deleted**, and tampering shows.
- Numbers come from a **tested engine**, never from AI.
- The AI **never takes sides**, and nothing is settled without both.

**Why they would keep using it**
- **Jeweller:** fewer disputes, faster month-end settlement, early warning when a job runs over its wastage, deadlines both sides confirmed.
- **Karigar:** proof of what he returned, faster and fairer settlement, and (planned) a verified work history he owns.

### Business model (planned)

- **Karigar:** free, always.
- **Shop:** ₹499/month, up to 15 karigars.
- **Manufacturer or dealer:** ₹1,499/month, unlimited karigars and counters.

Later revenue, only with the karigar's consent: credit partners using verified work records, refiner scrap tracking, and a HUID and stock module.

**Running cost today:** the prototype runs on free tiers (Supabase, GitHub Pages) plus pay-per-use AI and voice. AI answers and audio are saved and reused, so repeated views cost nothing.

---

## What's built and what's planned

### Built and working

| Feature | What it does |
|---|---|
| **Two-party ledger** | Issues, returns and settlements each need both confirmations; either side can flag an entry with a reason |
| **Exact reconciliation** | Loss, allowance and excess to the milligram, in fine gold |
| **Tamper check** | Hash-linked entries; altered entries are shown on the timeline |
| **Job commitments** | Due date (shown on the job) and optional occasion date stored with each job |
| **AI explanation** (Lyzr) | Plain-language explanation of the balance |
| **AI help to settle** (Lyzr) | Both positions and fair options; never decides |
| **Listen** (Sarvam AI) | Any entry read aloud |
| **Four languages** | English, Kannada, Hindi and Tamil, chosen per person |
| **Web and Android** | One Flutter app; light and dark themes |
| **Demo tools** | One-tap demo logins for both roles, Switch role, Reset demo |

**Limits of the prototype:** two demo accounts and no sign-up yet; needs an internet connection; weights are typed in; the agents assist but don't yet initiate.

### Planned (not in the app yet)

- **Deadline, intake and payment agents** (see above)
- **WhatsApp for karigars:** confirm jobs and raise disputes by voice note, with no app; phone calls (IVR) and SMS for basic phones (the database already has a channel field for this)
- **Scale photos:** read the weight from a photo of the scale and keep the photo with the entry
- **Offline use:** record without signal, sync later
- **Sign-up** for real shops and karigars, and more languages
- **Verified work record** that belongs to the karigar

---

## Architecture

```mermaid
flowchart LR
    App["Flutter app<br/>web + Android<br/>screens and weight engine"]
    subgraph Supabase["Supabase (Mumbai region)"]
        Auth["Auth<br/>logins"]
        DB[("Postgres<br/>append-only ledger<br/>and its rules")]
        Fn["Edge Functions<br/>hold the secret keys"]
        St["Storage<br/>saved voice clips"]
    end
    Lyzr["Lyzr agents<br/>explain, help settle"]
    Sarvam["Sarvam AI<br/>voice"]
    App --> Auth
    App --> DB
    App --> Fn
    Fn --> DB
    Fn --> St
    Fn --> Lyzr
    Fn --> Sarvam
```

The rules live in the database, so even a modified app can't get around them.

## Tech stack

| Layer | Used |
|---|---|
| App | Flutter (web and Android), Riverpod, go_router, localisation in four languages |
| Backend | Supabase: Postgres (triggers, views, row level security), Auth, Edge Functions (TypeScript), Storage |
| AI agents | Lyzr Agent Studio (reconcile and dispute agents) |
| Voice | Sarvam AI text-to-speech (Bulbul) |
| Testing and delivery | GitHub Actions (CI on every pull request), GitHub Pages (web), GitHub Releases (APK) |

**Data:** no external dataset. The demo uses one jeweller, one karigar and job A-214, whose numbers are used in the tests, the demo and this README.

## Quality and evidence

- **517 app tests** (weight engine, data layer, every screen, small screens in Kannada, Hindi and Tamil), **database tests** in 11 files (two-party rules, append-only, outsiders blocked, hash chain, adjustments) and **66 tests** for the server functions.
- **CI** runs the app and database tests on every pull request.
- **Mutation checks:** for key rules we broke the code on purpose to make sure a test fails.
- **Every step recorded** in the [build log](docs/BUILD_LOG.md): what was built, why, how it was checked and what went wrong.
- **Tested end to end** on the live services: web in Chrome and a phone browser, and the APK on a phone.

## Repository map

| Path | What's there |
|---|---|
| `app/` | The Flutter app; `app/lib/core/weight_engine.dart` is the calculation engine |
| `supabase/migrations/` | The database: tables, rules, views, row level security |
| `supabase/functions/` | Server functions: AI agents, voice, Reset demo |
| `supabase/tests/` | Database tests |
| `docs/BUILD_LOG.md` | Every step of the build |
| `docs/FIELD_INTERVIEW_GUIDE.md` | The questions we use with jewellers and karigars |
| `docs/PROJECT_OVERVIEW.md` | The plan as of 8 December |

## Team

Team Igniteex · Sri Krishna College of Engineering and Technology

- Hemesh Prasad S: Team Lead & Developer
- Karthik S: App screens
- Jenosh Immanuvel C: Field research

## Licence

© 2026 Team Igniteex. All rights reserved. The code is public so the Tech4Bharat 2026 judges can review it; see [LICENSE](LICENSE).
