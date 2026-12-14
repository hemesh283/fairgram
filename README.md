# FairGram

**Fair to the gram, for both sides of the counter.**

FairGram is a gold ledger that a jeweller and a karigar (artisan goldsmith) share. Both confirm every entry, AI explains the result in plain words, and entries can be heard aloud in the karigar's language.

> Built for **Tech4Bharat 2026** (GAVS Hackathon) · Theme 2: Jeweltech · Problem 2.2: *Gold given to karigars for job-work is tracked on trust, and disputes follow.*
>
> **Status:** working prototype, live on the web and running on Android, with demo data. [What's built](#whats-built) and [what's planned](#whats-planned) are listed separately below.

---

## Try it

**Live demo: https://hemesh283.github.io/fairgram/**

**Android app: [download FairGram-1.0.0.apk](https://github.com/hemesh283/fairgram/releases/download/v1.0.0/FairGram-1.0.0.apk)** (about 56 MB, Android 7 or newer)

The web link is best in Chrome. It also works in a phone's browser, with nothing to install. The Android app isn't on the Play Store, so your phone will ask you to allow the install, and Play Protect may offer to scan the app first.

1. Tap **Try as Jeweller** to see the shop's side: the gold given out and job A-214.
2. Tap **Try as Karigar** to see the same job from the artisan's side, in Kannada. **Switch role** changes sides at any time, and the globe button changes the language (English, Kannada, Hindi or Tamil).
3. **Reset demo**, on the first screen, starts again with a fresh A-214.

To see the whole idea, start from a fresh A-214. As the jeweller, record a return of **47.700 g** pieces and **0.550 g** scrap. As the karigar, confirm everything that is waiting. Then open **Reconcile** on the job.

Everyone who opens the link shares the same two demo accounts, so someone else may be trying or resetting the demo at the same time. Please don't enter real names or business data.

---

## The problem

A jeweller hands a karigar gold by weight and expects finished pieces back, less an agreed wastage allowance. Today:

| Step | How it's handled | What goes wrong |
|---|---|---|
| Issue | Weight written on a slip or in a notebook | Each side keeps its own numbers |
| Wastage | Agreed verbally | Nobody can prove what was agreed |
| Deadline | Chased by phone | Pieces miss the customer's wedding date |
| Accounts | Squared at month end | Disputes, and artisans paid weeks late |

Jewellery ERPs (Tally, OMGOLD, Joolet and others) already have karigar job-work modules, but they keep **only the jeweller's record**. The karigar has no copy and no say, and that is where disputes start.

## The idea

**One shared ledger that both parties sign.** An entry counts only when the jeweller *and* the karigar have confirmed it. Nobody can edit or delete an entry; a mistake is flagged and a new entry is added.

## What's built

| Feature | What it does |
|---|---|
| **Two-party ledger** | Issues, returns and settlements each need both confirmations. Either side can tap "Something's wrong" and say why |
| **Exact gold maths** | Loss, agreed allowance and excess, to the milligram |
| **Tamper check** | Entries are linked by hashes, so a weight changed directly in the database shows up as a warning on the job's timeline |
| **AI explanation** (Lyzr) | Says in plain words why the balance is what it is |
| **AI help to settle** (Lyzr) | Sets out both sides and fair options. It never decides |
| **Listen** (Sarvam AI) | Reads a ledger entry aloud |
| **Four languages** | Screens, AI help and voice in English, Kannada, Hindi and Tamil |
| **Web and Android** | One Flutter app for both, with light and dark themes |

**Limits of the prototype:** it has two demo logins and no sign-up yet, it needs an internet connection, and weights are typed in by hand.

## What's planned

None of this is in the app yet:

- **WhatsApp for karigars:** confirm jobs and raise disputes by voice note, with no app to open; phone calls (IVR) and SMS for basic phones
- **Scale photos:** read the weight from a photo of the scale and keep the photo with the entry
- **Deadline reminders:** check in before the due date and warn the jeweller early
- **UPI payment:** a payment request once both sides approve the settlement
- **Offline use:** record entries without signal and sync later
- **Bengali**, and sign-up for real shops and karigars
- **Verified work record:** a history that belongs to the karigar

## How one job flows

This is the demo job, A-214, as the app runs it today.

```mermaid
sequenceDiagram
    autonumber
    participant J as Jeweller
    participant F as FairGram
    participant K as Karigar
    J->>F: Issues 50.000 g of 22K, wastage 3%
    F-->>K: Entry waiting (he can listen to it in Kannada)
    K->>F: Confirms
    J->>F: Records the return: pieces 47.700 g, scrap 0.550 g
    K->>F: Confirms both
    F-->>J: 0.250 g of 22K more than the agreed wastage
    F-->>K: The same result, in his language
    F-->>J: AI explains it and offers fair options
    J->>F: Proposes a settlement
    K->>F: Confirms the settlement
    F-->>J: Settled, signed by both
```

## Architecture

```mermaid
flowchart LR
    App["Flutter app<br/>web + Android<br/>screens and weight engine"]
    subgraph Supabase
        Auth["Auth<br/>logins"]
        DB[("Postgres<br/>append-only ledger<br/>and its rules")]
        Fn["Edge Functions<br/>hold the secret keys"]
    end
    Lyzr["Lyzr agents<br/>explain, help settle"]
    Sarvam["Sarvam AI<br/>voice"]
    App --> Auth
    App --> DB
    App --> Fn
    Fn --> DB
    Fn --> Lyzr
    Fn --> Sarvam
```

The rules live in the database, so a modified app can't get around them. Each person sees only their own jobs (row level security). The Lyzr and Sarvam keys stay on the server.

### The AI agents

| Agent | Job | Never does |
|---|---|---|
| **Reconcile** (built) | Explains the balance in plain language | Calculate a weight |
| **Dispute** (built) | Shows both sides and suggests fair options | Decide who is right |
| **Intake** (planned) | Turns a scale photo or voice note into a draft entry | Write an entry without both confirmations |
| **Deadline** (planned) | Checks in before the due date and warns the jeweller | Change a due date |
| **Payment** (planned) | Sends a UPI request once both approve | Move money without both approvals |

### The one rule: AI never does the arithmetic

Language models are good at explaining things and bad at exact arithmetic. So every number comes from a small weight engine in the app and the same formulas in the database:

- Weights are stored as **whole milligrams** and purity as **parts per thousand** (22K = 916), so there is no floating-point error.
- Everything is reconciled in **fine gold**: `fine = (gross weight − stones) × purity / 1000`.
- `loss = issued − (pieces + scrap returned)`
- `allowance = issued × agreed wastage`
- `excess = loss − allowance`, or zero when the loss is within the allowance. Only the excess needs settling.

If an agent's reply contains a decimal number it wasn't given, the server refuses the reply.

### Ledger design

Entries are append-only. Each one carries:

- its job, its number and who added it
- gross weight and stone weight (mg), purity, fine weight (mg)
- the time it was saved
- `prev_hash` and `hash`, which link it to the entry before it

Each side's decision (confirmed, or flagged with a comment) is saved separately with its time.

## Tech stack

| Layer | Used today | Planned |
|---|---|---|
| App | Flutter (web and Android) | Offline storage |
| Backend | Supabase: Postgres, Auth, Edge Functions | |
| AI agents | Lyzr | Intake, deadline and payment agents |
| Voice | Sarvam AI, text to speech | Speech to text for voice notes |
| Scale photos | | Google ML Kit |
| Messaging | | WhatsApp Business Cloud API, IVR, SMS |
| Payments | | UPI payment requests |
| Tests and publishing | GitHub Actions, GitHub Pages | |

## Business model (planned)

- **Karigar:** free, always.
- **Shop:** ₹499/month, up to 15 karigars.
- **Manufacturer:** ₹1,499/month, unlimited karigars and counters.

Each karigar works for several jewellers, so every karigar onboarded can bring in the next shop. Possible later revenue: credit partners using verified work records (with the karigar's consent), refiner scrap tracking, and a HUID and stock module.

## More about the project

- [Build log](docs/BUILD_LOG.md): every step, with why it was done and how it was checked
- [Project overview](docs/PROJECT_OVERVIEW.md): the plan as of 8 December
- [Field interview guide](docs/FIELD_INTERVIEW_GUIDE.md): the questions we asked jewellers and karigars

## Team

Team Igniteex · Sri Krishna College of Engineering and Technology

- Hemesh Prasad S: Team Lead & Developer
- Karthik S: App screens
- Jenosh Immanuvel C: Field research

## Licence

© 2026 Team Igniteex. All rights reserved. The code is public so the Tech4Bharat 2026 judges can review it; see [LICENSE](LICENSE).
