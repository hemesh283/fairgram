# FairGram build log

Every step of the build, newest first. Written by the Claude Code sessions as they work (see "Document every step" in CLAUDE.md), one entry per commit. Old entries are never edited or deleted.

Use it to look back at what was built and why, to explain any part of the app to judges, and to find when something changed.

---

### 2026-12-14 21:50 · Hemesh · R3 · README rewritten for the judges, after mentor feedback
**What:** Rewrote README.md around our mentor's review: FairGram positioned as a trust and reconciliation platform for jewellery job-work; Jenosh's field research and what it changed; a strict "calculation engine vs AI" section with the A-214 worked example; what the agents understand, do and don't do, how that differs from a chatbot, and the honest limit that they don't yet initiate; trust and safety rules with "what happens when…" cases; adoption (how jewellers and karigars join, trust it and stay); built vs planned; quality evidence.
**Why:** Mentor feedback (14 Dec): show the two-sided value and the engine/AI split clearly, strengthen problem validation, explain what makes the solution agentic, and think about adoption. No new features.
- Every claim was checked against the code: e.g. due dates are shown on the job timeline, flagged entries don't count, the AI number guard, the database channel field for WhatsApp/IVR. Things not in the app are listed under "Planned".
- The AI usage section is still held until the mentor approves it.
**Files:**
- `README.md`: rewritten
- `docs/BUILD_LOG.md`: this entry
**How to check:** Open README.md on GitHub after the push: the Mermaid diagrams render, and the links to the live app, the APK, the build log, the interview guide and LICENSE work.
**Learned:** —
**Problems:** —

### 2026-12-14 21:15 · Hemesh · R2 · All-rights-reserved licence notice
**What:** Added a `LICENSE` file stating that the code is copyright Team Igniteex, all rights reserved, and shared publicly only so the Tech4Bharat organisers and judges can review it. The README ends with a short Licence section linking to it.
**Why:** With no licence file the code was already "all rights reserved" by default, but saying it explicitly means nobody can claim they assumed it was free to reuse.
- **Rejected:** an open-source licence such as MIT or Apache, because it would allow anyone to reuse the code; and making the repo private, because the judges must be able to read it and GitHub Pages on a free account needs a public repo.
- Still to confirm with the organisers: the hackathon rules contain contradictory lines about who owns the IP.
**Files:**
- `LICENSE`: the notice (third-party fonts and packages keep their own licences)
- `README.md`: Licence section
- `docs/BUILD_LOG.md`: this entry
**How to check:** No code changed. GitHub's repo page shows the licence file in the sidebar after the push.
**Learned:** Code without a licence is still protected by copyright; a licence only grants permissions, so "all rights reserved" grants none.
**Problems:** —

### 2026-12-13 16:20 · Hemesh · R1 · Repo tidy-up before the v1.0.0 release
**What:** Docs-only clean-up from a pre-release review of the whole repo. Android Studio's `.idea/` settings are no longer tracked; the README credits each team member's real role; the empty interview template at the root became `docs/FIELD_INTERVIEW_GUIDE.md` (questions and template only); placeholders in the project overview are filled; the old progress log is marked archived.
**Why:** Judges will read the repo. Editor files, an empty summary table and `[status]` placeholders look unfinished, and the README listed Karthik as "Research" although he built the app screens.
- **Rejected:** deleting `docs/PROJECT_OVERVIEW.md` and `docs/PROGRESS.md`. They are history; a note at the top now says what they are and where the current status is.
- The AI usage page (AI_USAGE.md and a README section) is drafted but deliberately **not** included until our mentor has reviewed it.
**Files:**
- `.gitignore`: ignores `.idea/`
- `.idea/` (8 files): removed from Git only; they stay on Hemesh's PC
- `README.md`: Team roles (Karthik: App screens; Jenosh: Field research) and a link to the interview guide
- `Field Interviews.md` → `docs/FIELD_INTERVIEW_GUIDE.md`: same questions and template, retitled, without the empty summary table
- `docs/PROJECT_OVERVIEW.md`: a "snapshot from 8 December" note, Supabase status, Jenosh's role, the research line, and the prototype deadline corrected to 15 Dec
- `docs/PROGRESS.md`: marked archived, pointing to this log
- `docs/BUILD_LOG.md`: this entry
**How to check:** No code changed, so the app and its tests are unaffected. Secret scan of every commit on every branch: nothing found. After the commit, `git ls-files .idea` prints nothing.
**Learned:** `git rm --cached` stops Git tracking a file without deleting it from your PC; the `.gitignore` line then keeps it from coming back.
**Problems:** —

### 2026-12-13 15:50 · Hemesh · H7.3b · Final 1.0.0 APK tested on a phone; download link in the README
**What:** Hemesh deployed the `read-aloud` fix, rebuilt the APK with the border fix, installed it on his phone and reported "it's all good". The README's "Try it" section now has the APK's download link next to the web link. The GitHub Release itself is made by Hemesh on github.com after the merge, so the link works only from then on.
**Why:**
- **GitHub Release, not a file in the repo:** a 56 MB file in Git would stay in its history for good and slow down every clone.
- **A fixed version in the link** (`v1.0.0`): it always gives the tested file, even if there is a newer release later.
- **File name `FairGram-1.0.0.apk`:** a copy of `app-release.apk`, so people can tell what they downloaded.
- **Still version 1.0.0 (code 1):** the APK from H7.2 was never published, so this is the first 1.0.0 anyone gets.
**Files:**
- `README.md`: the download link, and what the phone asks when installing (shared file; edited at Hemesh's request)
- `docs/BUILD_LOG.md`: this entry
- Not in Git: `app/build/app/outputs/flutter-apk/FairGram-1.0.0.apk`
**How to check:**
- On the phone (reported by Hemesh): Listen on the settlement is right after the deploy, and the new APK is all good. The full flow was tested in H7.3a with the first APK; with the new one he was asked to check the border in both themes, Listen and Switch role.
- The APK was built on 13 Dec at 15:34, after the fix was committed. `aapt2`: "FairGram", `com.igniteex.fairgram`, 1.0.0 (code 1), arm64-v8a, armeabi-v7a and x86_64. `apksigner`: "Verifies", with the same debug key as in H7.2.
- **SHA-256 of the file to publish:** `43966566d44d734a547d11bd4dcd11e0602f11e2bca895b47fe46fb18af14710`. It replaces the one in H7.2.
- The code checks from H7.3a still stand (517 app tests, 66 function tests); no code changed since.
- As recorded in H7.2, the APK contains the publishable key and the demo logins, so **the demo accounts must never hold real data.**
**Learned:** A fix on the server reaches every installed app at once. A fix in the app reaches people only when they install a new build.
**Problems:** The first deploy failed with "Entrypoint path does not exist", because it was run inside `app/`. `supabase functions deploy` must be run from the project's root folder. It also left an `app/supabase/` folder of temporary files, which was deleted.

### 2026-12-13 15:18 · Hemesh · H7.3a · Fixes from the phone test: settlement voice and the result card's border
**What:** Hemesh installed the 1.0.0 APK on a Samsung S22 (Android 15, One UI 7) and went through the H7.3 checklist. Everything worked as intended except two bugs, fixed here:
- **Listen on a settlement** said "settlement of 0 rupees" when the choice was "Karigar returns extra gold". It now says what was chosen, in all four languages.
- **The gold border** of the result card on Reconcile disappeared at the rounded top corners. It now goes all the way round.
**Why:**
- **Voice:** the sentence only used the entry's rupee amount, which is 0 for every choice except "Deduct value from labour". The app already saves the choice at the start of the settlement's note, so the function reads it from there. No database change.
  - **The weight is not spoken.** A settlement entry doesn't store one, and working it out in the function would break the rule that gold is calculated only in the weight engine and `job_balances`.
  - **A written reason is not read out.** It can be in any language, and the voice speaks only one. The voice says the reason is in the app.
  - A settlement without a known choice is still read as before, with its rupees.
- **Border:** the coloured band was painted over the border at the corners. The border is now drawn on top (`foregroundDecoration`).
**Files:**
- `supabase/functions/read-aloud/speech.ts`: the settlement sentences and `settlementChoiceOf`
- `supabase/functions/read-aloud/index.ts`: reads the entry's note for the choice
- `supabase/functions/read-aloud/read_aloud_test.ts`: 2 new tests
- `app/lib/features/reconcile/reconcile_screen.dart`: the border
- `app/test/features/reconcile/reconcile_redesign_test.dart`: 1 new test that looks at the painted pixels of all four corners
- `docs/BUILD_LOG.md`: this entry
**How to check:**
- `npx deno test supabase/functions/`: "ok | 66 passed | 0 failed" (64 + 2 new). `npx deno check` on `read-aloud/index.ts`: no errors.
- `flutter analyze`: "No issues found!" `flutter test`: "All tests passed!" (517 = 516 + 1 new)
- **Mutation check:** with the old border back, the new test fails at "top left". Restored.
- **Installing on the phone:** from Google Drive, after allowing Drive to install apps. Play Protect offered to scan the app because it hadn't seen it before, said it looks safe, and it installed.
- **Not done yet:** deploying `read-aloud`, hearing the new sentences, and a new APK. The APK recorded in H7.2 still has the old border, so it must not be published.
**To check (Jenosh, Kannada text):**
- "ಇತ್ಯರ್ಥ, ಕಾರಿಗರ್ ಹೆಚ್ಚುವರಿ ಚಿನ್ನವನ್ನು ಜ್ಯುವೆಲರ್‌ಗೆ ಹಿಂತಿರುಗಿಸುತ್ತಾರೆ." (the karigar will return the extra gold to the jeweller)
- "ಇತ್ಯರ್ಥ, ಕೂಲಿಯಿಂದ … ರೂಪಾಯಿ ಕಡಿತಗೊಳಿಸಲಾಗುತ್ತದೆ." (… rupees will be deducted from the labour payment)
- "ಇತ್ಯರ್ಥ, ಹೆಚ್ಚುವರಿ ನಷ್ಟವನ್ನು ಒಪ್ಪಿಕೊಳ್ಳಲಾಗಿದೆ. ಕಾರಣವನ್ನು ಆ್ಯಪ್‌ನಲ್ಲಿ ಬರೆಯಲಾಗಿದೆ." (the extra loss is accepted; the reason is written in the app)
- "ಇತ್ಯರ್ಥ, ಹೆಚ್ಚುವರಿ ನಷ್ಟ ಇಲ್ಲ. ಏನೂ ಬಾಕಿ ಇಲ್ಲ." (there is no extra loss; nothing is owed)

The new Hindi and Tamil sentences also need a reader who speaks them.
**Learned:** `decoration` is painted behind a widget's content and `foregroundDecoration` in front of it.
**Problems:** Hemesh asked why the AI help says "18 other jobs". They are the A-214s hidden by earlier Reset demo runs: `otherJobsWastageBp` counts archived jobs too, as decided in H4. Not changed in this step.

### 2026-12-12 23:50 · Hemesh · H7.2 · Release APK built (1.0.0, one file for any phone)
**What:** Hemesh built the release APK in his own terminal, and the file was then checked from here: the right name, ID and version, signed, and it contains the code for every common phone type. It hasn't been installed on a phone yet; that's H7.3.
**Why:**
- **One universal APK** (56.3 MB) and not one per phone type: a judge can't pick the wrong file. The price is a bigger download.
- **Debug signing kept on purpose** (decided by Hemesh): no keystore to lose or leak. What that means:
  - The debug key is on Hemesh's PC. An APK built on another PC has another key, so phones refuse it as an update until the old app is uninstalled. Build every release on the same PC.
  - The Play Store doesn't accept debug signing. We share the file directly, so that doesn't matter now.
  - Phones warn about installing apps from outside the Play Store. That happens with any key.

**Security: the APK gives away the same things as the web app.** It contains the publishable key and both demo logins, and anyone who has the file can take them out. That's acceptable for the same reasons as in H6.2: row level security, demo accounts that only see the demo pair, an append-only ledger and Reset demo. The service_role, Lyzr and Sarvam keys are not in it. The limits listed in H6.2 apply here too, and **the demo accounts must never hold real data.**
**Files:**
- `app/android/app/build.gradle.kts`: a comment that the debug signing is on purpose, in place of the TODO (nothing else changed)
- `docs/BUILD_LOG.md`: this entry
- Not in Git: `app/build/app/outputs/flutter-apk/app-release.apk` (the `build/` folder is ignored)
**How to check:**
- `flutter build apk --release --dart-define-from-file=env.json` (Hemesh's terminal): "√ Built build\app\outputs\flutter-apk\app-release.apk (56.3MB)", 295 s
- `aapt2 dump badging`: `com.igniteex.fairgram`, versionCode 1, versionName 1.0.0, label "FairGram", Android 7 (API 24) or newer. Permissions: INTERNET, plus one that an Android library adds for the app's own use, which asks the user nothing.
- Phone types in the file: arm64-v8a, armeabi-v7a, x86_64
- `apksigner verify`: "Verifies", signed by "Android Debug"
- The Kannada, Devanagari and Tamil fonts are inside, and `env.json` is not in it as a file (its values are compiled into the app).
- SHA-256 of this file: `6413bf504b68a716440f21de20f8342770397ca6a2b398ad7af163424d0fc30d`
- `flutter analyze` and `flutter test` passed in H7.1 (516). Only a Gradle comment changed since then.
**Learned:** Android checks the signature to decide whether a new APK may replace an installed app: same ID and same key means an update, the same ID with another key is refused.
**Problems:** —

### 2026-12-12 23:41 · Hemesh · H7.1 · Android app name and FairGram launcher icon
**What:** On a phone the app is now called "FairGram" and has the gold coin mark as its icon, in place of "fairgram" and Flutter's blue logo. The application ID, version and internet permission were already right, so they didn't change.
**Why:** Judges install this APK, so the name and icon are the first thing they see.
- **Application ID stays `com.igniteex.fairgram`:** the task expected `com.example.*`, but the project already had a proper ID, and nothing in the repo uses `com.example`. The suggested `in.igniteex.fairgram` was rejected: it gains nothing, and `in` is a reserved word in Kotlin.
- **Adaptive icon (Android 8 and newer):** two layers, the coin and a dark background (`#111113`, as on the web). The phone cuts them into its own shape, so the coin is kept small enough to never be cut. Android 7 uses the plain coin image.
- **Same source as the web icons:** a temporary Flutter test drew `FairGramMark` in the dark theme at every size and was then deleted.
**Files:**
- `app/android/app/src/main/AndroidManifest.xml`: `android:label="FairGram"`
- `app/android/app/build.gradle.kts`: only a comment, in place of the "specify your own ID" TODO
- `app/android/app/src/main/res/mipmap-*/ic_launcher.png` (5 sizes): the coin, replacing Flutter's logo
- `app/android/app/src/main/res/mipmap-*/ic_launcher_foreground.png` (new, 5 sizes): the coin layer
- `app/android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml` (new): joins the two layers
- `app/android/app/src/main/res/values/ic_launcher_background.xml` (new): the background colour
- `docs/BUILD_LOG.md`: this entry
**How to check:**
- `flutter analyze`: "No issues found!" `flutter test`: "All tests passed!" (516)
- Android's resource tool (`aapt2`) on the main manifest and resources: label "FairGram", package `com.igniteex.fairgram`, versionCode 1, versionName 1.0.0 (the version numbers were given to the tool by hand, from `version: 1.0.0+1` in `pubspec.yaml`), the INTERNET permission, and the new adaptive icon.
- The icon was looked at in a circle, a rounded square and at small sizes.
- **Not checked yet:** a real Android build and the icon on a phone (H7.2 and H7.3).
**Learned:** The application ID is an app's identity on a phone. The same ID updates the installed app; a different ID installs a second app next to it.
**Problems:** —

### 2026-12-12 23:24 · Hemesh · H6.4 · Page title, link preview and FairGram icons for the web app
**What:** The web page no longer has Flutter's default details. It has a proper title and description, tags for link previews, FairGram's name and dark colours in the manifest, and the gold coin mark as favicon and app icons.
**Why:** Judges may see the link in a chat or a browser tab before they open it, and it said "A new Flutter project" with Flutter's blue logo.
- **Icons from the app's own mark:** `FairGramMark` is drawn in code, so there was no image to copy. A temporary Flutter test drew that widget in the dark theme and saved the PNGs, then was deleted. Redrawing it in an image editor was rejected: it could differ from the app.
- **Two kinds of icon:** the favicon and normal icons are the coin on a transparent background. The "maskable" ones have the coin at 70% of the width on the dark background, because Android cuts icons into circles or other shapes.
- **iPhone home screen icon:** now uses the maskable one, because iPhones don't support see-through icons.
- **Link preview image:** besides `og:title` and `og:description`, added `og:image` (the 512 px dark icon), `og:url`, `og:type` and `og:site_name`, so previews can show a picture.
- **Manifest colours:** `#111113`, the dark theme's `surface`, for both background and theme.
**Files:**
- `app/web/index.html`: title, description, link preview tags, iPhone name and icon
- `app/web/manifest.json`: name, short name, description, colours
- `app/web/favicon.png` (now 48 px, was 16 px) and `app/web/icons/Icon-192.png`, `Icon-512.png`, `Icon-maskable-192.png`, `Icon-maskable-512.png`: the FairGram mark
- `docs/BUILD_LOG.md`: this entry. The README entry below, not committed yet, was renamed from H6.4 to H6.3b because this task is H6.4.
**How to check:**
- `flutter analyze`: "No issues found!" `flutter test`: "All tests passed!" (516)
- `flutter build web --release --base-href /fairgram/ --dart-define-from-file=env.json`: "√ Built build\web". Served under `/fairgram/` in the built-in browser: title, description, preview tags and manifest values are right, all four manifest icons load, no console errors.
- The icons were looked at on light and dark backgrounds, the favicon at 16, 32 and 48 px, and the maskable one cut to a circle.
- **Not checked yet:** a real link preview. Chat apps read the live page, so that works only after the merge.
**Learned:** Link previews are made by a program that reads only `index.html` and doesn't run the app. So the preview text must be in that file, with full web addresses.
**Problems:** The tab shows the long title only while the app loads. Then it becomes "FairGram", because the app sets its own title (`appTitle` in the `.arb` files). Left as it is: search results and link previews use the long one.

### 2026-12-12 23:12 · Hemesh · H6.3b · README says what is built and what is only planned
**What:** Rewrote the README to match the app. It now says "working prototype", lists what's built, the prototype's limits and what's planned in separate sections, and shows the real job flow and architecture. The old text described WhatsApp, scale photos, offline use, deadline reminders and UPI payments as if they worked today.
**Why:** Judges may read the README next to the live demo, so it must not promise anything the app doesn't do. The planned features stay, clearly marked, because they are part of the idea.
- **Agents:** only Reconcile and Dispute are marked as built; Intake, Deadline and Payment as planned.
- **Removed:** the old build plan table (its dates are over) and the claims of a photo and a WhatsApp/IVR channel on each entry. The database has columns for them, but the app doesn't use them.
- **Unchanged:** the problem section, the prices and the team list.
**Files:**
- `README.md`: rewritten (shared file; edited at Hemesh's request)
- `docs/BUILD_LOG.md`: this entry
**How to check:**
- A search of `app/lib`, `pubspec.yaml`, the Edge Functions and the migrations for WhatsApp, ML Kit, offline storage, UPI and camera code finds only an unused `whatsapp`/`ivr` value in the database's channel type.
- The formulas match `weight_engine.dart` and the `job_balances` view; the "refuses the reply" sentence matches `numbersNotGiven` in `supabase/functions/_shared/`.
- Both diagrams drawn with Mermaid in the built-in browser without errors. The linked files exist.
- No code changed, so the app tests were not run again.
**Learned:** GitHub draws a `mermaid` code block as a diagram, so the architecture can be kept as text next to the code.
**Problems:** —

### 2026-12-12 23:10 · Hemesh · H6.3 · The web app is live on GitHub Pages
**What:** FairGram is live at https://hemesh283.github.io/fairgram/. Hemesh merged `hemesh` into `main`, "Deploy web" built and published the app, and Hemesh then went through the H6.3 checklist on the live link and reported "All okay". H6's done-when ("The public link works in an incognito window") is met.
**Why:** Only the real link shows that the GitHub secrets, the `/fairgram/` path, Supabase, Lyzr and Sarvam all work together from a public web address.
**Hand test (the H6.3 checklist, for Chrome incognito and then the phone's browser):**
- Reset demo, and login as both roles with Switch role
- theme switch, language switch, Listen in Kannada
- karigar confirms the issue; a wrong return of 47.500 g is flagged; 47.700 g pieces and 0.550 g scrap are returned and confirmed
- Reconcile shows 0.250 g of 22K excess; explanation and Help us settle in English and Tamil
- settlement proposed by the jeweller and confirmed by the karigar
- a page reload keeps the login and Switch role

Hemesh reported the whole checklist as okay, without a separate result for each line or device.
**Files:**
- `docs/BUILD_LOG.md`: this entry (no code changed in H6.3)
**How to check:**
- Actions: "Deploy web" on `main` (1dae9de) completed with success, and so did CI on the same commit.
- Checked by Claude Code: the live page, `main.dart.js`, the font list and the Tamil font answer 200; `/fairgram/env.json` answers 404 (the file itself isn't published); the login screen opens with no console errors.
- The rest is the hand test above, reported by Hemesh.
**Still to do:**
- Before judging: log in as both demo roles on the live link, then tap Reset demo so judges start with a fresh A-214.
- Every merge into `main` publishes again, so near the deadline merge only what has been tested.
**Learned:** Merging into `main` is now also releasing: the workflow puts whatever is on `main` in front of the public a few minutes later.
**Problems:** None reported.

### 2026-12-12 22:48 · Hemesh · H6.2 · Workflow that publishes the web app to GitHub Pages
**What:** A new GitHub Actions workflow, "Deploy web", builds the Flutter web app on every push to `main` (or by hand) and publishes it at https://hemesh283.github.io/fairgram/. The README has the live link and a "Try it" section. Nothing is live yet: that's H6.3, after the merge into `main`.
**Why:**
- **`env.json` from GitHub secrets:** the file is git-ignored, so the workflow writes it from six Actions secrets. It prints only the names of missing ones. If one is missing the build stops; otherwise the app would go live on fake data without anyone noticing.
- **Small permissions:** the build job can only read the code. Only the deploy job has `pages: write` and `id-token: write`. Started by hand on another branch, it does nothing: only `main` goes live.
- **One deploy at a time** (concurrency group `pages`): a running deploy finishes, and only the newest one waits.
- **Not tied to CI:** Deploy web and CI both start on a push to `main`, and neither waits for the other. Merge only when the pull request's CI is green.

**Security: what the public web app gives away.** The web build contains the publishable key and both demo passwords. Anyone who opens the link can read them in `main.dart.js`; keeping them in GitHub secrets only keeps them out of the code and the logs. Why that's acceptable for the demo:
- The publishable key is made to be public. Row level security decides what each login can see.
- The demo accounts can only see their own pair's data, and nobody can change or delete ledger entries or confirmations.
- Reset demo gives a fresh A-214 at any time.
- The service_role, Lyzr and Sarvam keys are not in the app. They stay in Supabase's Edge Function secrets.

**The demo accounts must never hold real data:** no real names, phone numbers, weights or business details.

What this does not protect against:
- **Sign-ups:** if sign-ups are on in Supabase, a stranger can register as a jeweller and link themselves to the demo karigar. Turn new sign-ups off in the Authentication settings.
- **Demo passwords:** someone logged in as a demo account may be able to change its password, which would lock everyone out. Test both logins shortly before judging; if one fails, set the password back in Supabase.
- **Demo names:** a demo login can change its own name, and Reset demo doesn't put it back.
- **Credits:** our functions have no usage limit, so a visitor could use up the Lyzr or Sarvam credits.
- **Shared demo:** everyone uses the same two accounts, so one visitor's Reset demo archives the job another is looking at.
**Files:**
- `.github/workflows/deploy-web.yml` (new): the build and deploy jobs
- `README.md`: the live link and "Try it" (shared file; edited at Hemesh's request)
- `docs/BUILD_LOG.md`: this entry
**How to check:**
- The workflow file parses as YAML, and its secret names match `app/env.example.json`.
- The `env.json` step was run on Hemesh's PC with dummy values: the file holds exactly the values given (including quotes, `$` and `\`), and none were printed. With two left empty it stopped with "Missing GitHub Actions secrets: SUPABASE_URL, DEMO_KARIGAR_EMAIL".
- The build command is the one checked in H6.1.
- `flutter analyze`: "No issues found!" `flutter test`: "All tests passed!" (516; no app code changed).
- **Not run yet:** the workflow itself. It can only run on GitHub, from `main` (H6.3).
**Learned:** A GitHub secret is hidden in the code and the logs, but a value built into a web app is public, because the browser downloads the whole app. Only values that are safe to publish may go into `env.json`.
**Problems:** —

### 2026-12-12 22:08 · Hemesh · H6.1b · A page reload keeps the person's language and Switch role
**What:** Fixed the reload problem found in H6.1. When the app starts and Supabase still has a saved login, the app now reads that person's profile before the first screen. After a reload the karigar's screens stay in Kannada and "Switch role" is still there.
**Why:** Supabase saves the login in the browser, but the app only read the profile (name, role, language) inside `signInAsDemo`. After a reload it had a login but no profile. Phone browsers often reload tabs, so judges could hit this.
- **Read once in `main()`**, the same way as the saved language, and passed in through a provider. The `AuthRepository` contract doesn't change, so no screen or fake changes either. Rejected: a new "restore" method in the contract.
- **Never blocks opening:** if the profile can't be read within 5 seconds (no internet, expired login), the app opens as it did before.
- **Never the wrong person:** the profile is only used while the saved login has the same user id (the check that was already in `currentProfile`).
**Files:**
- `app/lib/data/supabase_repositories.dart`: `loadSavedProfile` and `fetchProfileRow` (shared with `signInAsDemo`); `SupabaseAuthRepository` takes an optional `savedProfile`
- `app/lib/data/providers.dart`: `savedProfileProvider`, passed to the auth repository
- `app/lib/main.dart`: loads the saved profile at startup; the first screen opens in that person's language
- `app/test/data/saved_profile_test.dart` (new, 6 tests): no login, a saved login, a failed or endless request, the same or another user id, and the app starting with a saved karigar login
- `docs/BUILD_LOG.md`: this entry
**How to check:**
- `flutter analyze`: "No issues found!" `flutter test`: "All tests passed!" (516 = 510 + 6 new)
- **Mutation check:** without passing `savedProfile` to the repository, the app-start test fails. Restored.
- Release build under `/fairgram/` in the built-in browser, real project: karigar home, reload → still Kannada with Switch role; Switch role → jeweller home in English. No console errors. Not checked on the phone app, which uses the same startup code.
**Learned:** A web page reload starts the whole app again from `main()`, so anything held only in memory is gone. Only what was saved in the browser (here Supabase's login and the picked language) is still there.
**Problems:** The first version of the app-start test never finished: it created the Supabase client inside `testWidgets`, which runs on a fake clock. Creating it in `setUp` fixed it.

### 2026-12-12 21:49 · Hemesh · H6.1 · The release web build works under /fairgram/
**What:** Built the web app the way GitHub Pages will serve it (release mode, base path `/fairgram/`, real `env.json`), served it locally and opened it in a browser against the real Supabase project. Nothing broke because of release mode or the sub-path, so no code changed.
**Why:** GitHub Pages serves the app from `/fairgram/`, not from the site root, so a wrong base path would show up there as a blank page or missing fonts. Serving `build/web` at the root would hide that. A folder `build/pages` with a link (junction) `fairgram` → `build/web` gives the same path as Pages, and the link keeps pointing at the newest build. Both are inside the git-ignored `build/` folder.
**Files:**
- `docs/BUILD_LOG.md`: this entry (no code changed)
**How to check:**
- `flutter build web --release --base-href /fairgram/ --dart-define-from-file=env.json`: "√ Built build\web". `index.html` has `<base href="/fairgram/">`.
- `python -m http.server 8080 --bind 127.0.0.1 --directory build/pages`, then http://localhost:8080/fairgram/ in the built-in browser:
  - `main.dart.js`, the icon fonts, Inter and the Kannada, Devanagari and Tamil fonts all load from `/fairgram/…` with 200
  - Try as Jeweller and Try as Karigar log in to the real project and show A-214; the karigar home is in Kannada with the right letters
  - the A-214 timeline opens, and the browser's Back returns to the home screen
  - no errors in the browser console
- **Hash URLs, no 404 page needed:** screens are at `/fairgram/#/jeweller` and `/fairgram/#/karigar`. The server only ever sees `/fairgram/`, and a reload on both home screens came back to the same screen.
- `flutter analyze`: "No issues found!" `flutter test`: "All tests passed!" (510).
- **Not tried in this step:** Reset demo, return / flag / settle, AI help and Listen on the web build (they change the demo data or use credits). They are in the H6.3 checklist.
**Learned:** The part of a web address after `#` is never sent to the server; only the app in the browser reads it. That is why a plain file host like GitHub Pages can serve every screen from one `index.html`.
**Problems:** Found, not fixed (it isn't caused by release mode or the path): after a page reload the Supabase login is kept, but the app forgets the profile, because `SupabaseAuthRepository` only loads it in `signInAsDemo`. The jobs still load, but "Switch role" disappears, and the karigar's screens go from Kannada to the browser's language. Log out, or opening the link again and picking a demo role, puts it right.

### 2026-12-12 01:20 · Hemesh · H5.3 · Voice works on the phone against the real project
**What:** H5 checked end to end. Hemesh ran the voice-bucket migration in the SQL Editor, set `SARVAM_API_KEY` as a Supabase secret himself, and deployed `read-aloud` with `npx supabase functions deploy read-aloud --use-api`. Then he ran the app on his phone (`flutter run --dart-define-from-file=env.json`) as the karigar and listened to the A-214 issue entry. He reported that it "works perfectly as intended". H5's done-when ("The karigar hears the A-214 issue entry in Kannada") is met.
**Why:** The tests in H5.1 and H5.2 use a fake Sarvam, a fake bucket and a fake player. Only the real project and a real phone show that the key, the model, the speakers, the private bucket, the signed link and Android playback all work together.
**Hand test (from the H5.3 handover):**
- Kannada (heard by ear), then Tamil, English and Hindi: Listen on the A-214 issue entry plays the summary
- the button shows ■ "Playing · tap to stop", and a tap stops it
- a second Listen on the same entry comes back from the saved file (one file per language in Storage → `voice`, no new Sarvam call)
- Listen on the job timeline

Hemesh reported the whole test as working, without a separate result for each line.
**Model and speakers in use:** `bulbul:v4-flash`:
- en: `ishita_en_numbers`
- kn: `chaitra_kn_narration`
- hi: `ishita_hi_numbers`
- ta: `vijay_ta_narration`

Request settings: `enable_preprocessing: true`, `output_audio_codec: "wav"`, Sarvam's default 22050 Hz. No fallback to `bulbul:v3` was needed. Grams are spoken without trailing zeros, as built in H5.1; nothing needed changing after listening.
**Files:**
- `docs/BUILD_LOG.md`: this entry (no code changed in H5.3)
**How to check:** As above, on the phone with `env.json` (reported by Hemesh). The code checks from H5.1/H5.2 still stand: `npx deno test supabase/functions/` "ok | 64 passed | 0 failed", `flutter analyze` "No issues found!", `flutter test` "All tests passed!" (510).
**Still to check:**
- **Jenosh** reads the Kannada templates listed in the H5.1 entry ("To check (Jenosh, Kannada text)"). Hemesh has judged them only by ear.
- `AppConfig.voiceEnabled` stays `true`. Set it to `false` to hide voice if Sarvam quota or the network fails on demo day.
**Learned:** A secret set with `npx supabase secrets set` reaches a function the next time it starts; it is never in the code, the app or Git. The app only ever sees a signed link that works for 10 minutes.
**Problems:** None reported.

### 2026-12-12 00:52 · Hemesh · H5.2 · The app plays the read-aloud voice; Listen on the karigar home and the timeline
**What:**
- **Voice is on:** `AppConfig.voiceEnabled = true`.
- **Real `readAloud`:** `SupabaseAiRepository.readAloud` calls the `read-aloud` Edge Function with `{ entryId, language }`, starts playing the returned link and returns it.
- **New Listen button:** one shared `ListenButton` replaces the karigar home's own button and is also on every entry card in the job timeline. It has three looks, all at least 56 px tall:
  - ▶ "Listen"
  - a spinner while the audio is being made or fetched
  - ■ "Playing · tap to stop" while it plays; a second tap stops it
- **Snackbars:** the old "Voice summary ready" snackbar is gone. Errors still show `listenFailedMessage`.
- **Android:** the manifest now asks for the INTERNET permission.
**Why:**
- **Package: `audioplayers` 6.8.1.** It plays a URL on both Android and web from one API, `play(UrlSource(url))`, and tells us when playback ends (`onPlayerComplete`).
  - `just_audio` was rejected: it is bigger, and its web and Android setup has more moving parts than "play a WAV link".
  - Decoding the audio ourselves was rejected: we'd need platform code.
- **Screens never import `audioplayers`:** a small `VoicePlayer` in `app/lib/data/voice_player.dart` wraps it, read through `voicePlayerProvider`.
  - The repository uses the player to start playback.
  - The button uses it to stop playback and to know when it ends (`player.done`).
  - Tests swap in a fake player, so there's no sound and no plugin.
  - The real player only creates the platform player on the first `play`, so building screens and tests never touches the plugin.
- **One player for the whole app:** only one summary plays at a time. Listen on another entry stops the first, and leaving the screen stops what that button was playing.
- **The contract doesn't change:** `readAloud(entryId, language)` still returns a `Uri`, and the fake repository is unchanged (it plays nothing, so on fake data the button is ready again at once). The language is the one from the L1 switch (`aiLanguage`), as for the AI explanations.
- **Errors:** read-aloud failures are an `AiException`, and so are a 200 without a proper http(s) link and audio the player can't open ("Could not play the voice summary."). The button shows `listenFailedMessage` for all of them.
- **The timeline too:** on every entry, not just the karigar's waiting ones, because both sides may want to hear an entry. It was simple once the button was its own widget.
**Files:**
- `app/pubspec.yaml`, `app/pubspec.lock`: `audioplayers: ^6.8.1` (added with `flutter pub add`, `PUB_CACHE=D:\PubCache`)
- `app/android/app/src/main/AndroidManifest.xml`: `<uses-permission android:name="android.permission.INTERNET"/>`
- `app/lib/data/voice_player.dart` (new): `VoicePlayer` and `AudioplayersVoicePlayer`
- `app/lib/data/supabase_repositories.dart`: `SupabaseAiRepository(client, player)`, the real `readAloud`. The function call shared with `_ask` is now `_call`. The import of the fake for the sample voice is gone.
- `app/lib/data/providers.dart`: `voicePlayerProvider`; `aiRepositoryProvider` passes it in
- `app/lib/data/app_config.dart`: `voiceEnabled = true`
- `app/lib/widgets/listen_button.dart` (new): `ListenButton`
- `app/lib/features/karigar/karigar_home_screen.dart`: uses `ListenButton`; its own listen code and state are removed
- `app/lib/features/jobs/job_timeline_screen.dart`: `ListenButton` on each entry card when voice is on
- `app/lib/l10n/app_{en,kn,hi,ta}.arb` and the generated `app_localizations*.dart`: `listenPlayingButton`:
  - en: "Playing · tap to stop"
  - kn: "ಕೇಳಿಸುತ್ತಿದೆ · ನಿಲ್ಲಿಸಲು ಒತ್ತಿ"
  - hi: "चल रहा है · रोकने के लिए दबाएँ"
  - ta: "ஒலிக்கிறது · நிறுத்த அழுத்தவும்"
- `app/test/helpers/fake_voice_player.dart` (new): records what was played and how often it was stopped; a test can end playback with `finish()`
- `app/test/data/supabase_ai_repository_test.dart`: the fake player is passed in. The old "readAloud is still a sample" test is replaced by 5 tests:
  - the right function, entry id and language are sent, the URL plays once and is returned
  - a cached answer plays the same way
  - 0/400/401/404/502/503 are `AiException` with nothing played
  - six bad 200 answers, including a `file://` link, are errors
  - audio that can't play is an error
- `app/test/features/karigar/karigar_home_screen_test.dart`:
  - "voice is off by default" is now "voice is on since H5.2" (the switch changed on purpose)
  - the spy test no longer expects "Voice summary ready."
  - new tests with the real repository, a fake function call and the fake player:
    - success plays the URL once and shows ■ "Playing · tap to stop" at least 56 px tall; when playback ends, the button is back to ▶ Listen
    - a tap while playing stops it, with no second function call
    - a function error and audio that can't play both show `listenFailedMessage`
    - en/kn/hi/ta: his chosen language is sent
- `app/test/features/jobs/job_timeline_screen_test.dart`: voice on shows Listen (56 px); voice off hides it; Listen on the timeline plays the entry and a second tap stops it
- `app/test/data/fake_repositories_test.dart`: the real-data wiring test checks that the real AI repository uses the app's one voice player, in place of the old sample-link line
- `docs/BUILD_LOG.md`: this entry
**How to check:**
- `flutter analyze`: "No issues found!"
- `flutter test`: "All tests passed!" (510 = 495 + 15 new)
- **Mutation check:** with the stop on a second tap removed, "a tap while playing stops it" fails. Restored.
- Not yet on the phone or against the real project: that's H5.3. The Android build runs in Hemesh's terminal.
**Learned:**
- A `Future` that completes "when playback ends" (`player.done`) lets the button wait in one `await` and reset itself afterwards, whether the audio finished, was stopped or a new summary took over.
- Riverpod's `ref` can't be used in `dispose`, so the button reads the player once when it's built (`late final`) and stops it from there.
**Problems:**
- The new timeline test first tapped Listen while the list was still scrolling it into view, so the tap missed. A `pumpAndSettle()` after `ensureVisible` fixed it.
- `dart format` on two test files rewrapped the whole files, as in H3.2. They were restored from the last commit and only the intended changes were applied again.

### 2026-12-12 00:18 · Hemesh · H5.1 · Voice bucket and Edge Function read-aloud (Sarvam)
**What:**
- **New migration:** adds a private Storage bucket `voice` (WAV only, 5 MB per file) and the service_role rights read-aloud relies on.
- **New Edge Function `read-aloud`:** takes `{ entryId, language }` from a logged-in user. It builds a sentence from a fixed template, has Sarvam speak it, saves the WAV in `voice/<entryId>/<language>-<hash>.wav` and returns `{ ok: true, url, cached }`. The URL is a signed link that works for 10 minutes. It isn't deployed or used by the app yet (H5.2, H5.3).
**Why:**
- **No AI and no maths in the sentence:** `speech.ts` has one template per language (en, kn, hi, ta) and entry kind (issue, pieces, scrap, adjustment, settlement, and labour payment, because the database allows it). The numbers come from the database and are written with `formatMg` / `purityLabel`. The app sends only the entry id and language.
- **Numbers for speaking:** grams are cut from `formatMg`'s text without trailing zeros ("50.000 g" → "50", "47.700 g" → "47.7", "0.550 g" → "0.55"), so there's no float maths. This is done from the start, not only if Sarvam reads "50.000" badly, because "fifty point zero zero zero" is never wanted. The purity is spoken as "22 carat" (karat taken from `purityLabel`), money as rupees from paise ("1250.50"), and the job code's dash becomes a space ("A 214") so it isn't read as "minus".
- **Status from the caller's side:** "waiting for your confirmation", "waiting for the jeweller's / karigar's confirmation", "confirmed by both", "marked as wrong".
- **Who may hear it:** the entry is read with the caller's own token, so row level security decides. Someone else's entry gives "Entry not found" (404), as in H4. Only Storage uses the service role key.
- **Reuse:** the file name has the SHA-256 of model + speaker + sentence. The same sentence gives the same file, so no second Sarvam call. A status change ("waiting" → "confirmed by both") is a new sentence and a new file. If the file is there, the function signs it and returns `cached: true`.
- **Errors:** 401 (no or bad login), 400 (`entryId` not a UUID, or a language other than en/kn/hi/ta, using `isLanguage`), 503 (no `SARVAM_API_KEY`), 404, 502 (a Sarvam failure with a plain message, nothing saved), 500 "Voice failed" (details only in the server log). The key is only sent in Sarvam's `api-subscription-key` header. It never appears in an answer or a log line, and a Sarvam error body (which might echo it) is thrown away unread.
- **Rejected:** a public bucket (anyone with the file name could listen); a policy letting the app upload (a modified app could store fake audio).
**Sarvam API: what differs from the task note (docs.sarvam.ai, "Text to Speech", read today):**
- The language field is `language_code` (not `target_language_code`). The text goes in `text`.
- Current models are `bulbul:v3` (the default) and `bulbul:v4-flash` ("recommended for new integrations", with voices made for each language). `bulbul:v2` isn't on the page.
- Errors are 400/403/422/429/500 with `{ error: { message, code } }`. A bad key is a 403.
**Model and speakers:** `bulbul:v4-flash`:
- en: `ishita_en_numbers`
- kn: `chaitra_kn_narration`
- hi: `ishita_hi_numbers`
- ta: `vijay_ta_narration`

The "numbers" voices are Sarvam's voices tuned for numbers. Kannada and Tamil have no "numbers" voice, so a "narration" voice was chosen. The request also sends `enable_preprocessing: true`, which the docs say normalises numbers before speaking, and `output_audio_codec: "wav"`. If v4-flash misbehaves in H5.3, the fallback is `bulbul:v3` with one of its 37 speakers (the docs say they all speak all 11 languages). That's a change to two constants in `read_aloud.ts`.
**Storage rights, honestly:**
- On Supabase, service_role already has rights on the storage tables. The migration grants `select` on `storage.buckets` and `select, insert` on `storage.objects` anyway, so the file says what read-aloud needs and the tests check it.
- Table rights can't be limited to one bucket. The "voice bucket only" limit is in read-aloud's code.
- There's no update or delete grant, because a saved file is never replaced.
- read-aloud needs no service_role rights on the public tables.
**Files:**
- `supabase/migrations/20261212100000_voice_bucket.sql` (new): the private bucket and the grants
- `supabase/tests/auth_stub.sql`: a stand-in for `storage.buckets` and `storage.objects`. RLS is on and anon/authenticated have table rights, as on Supabase. service_role gets nothing here, so the migration's grants are what's tested (the lesson from H3.1).
- `supabase/tests/97_voice_bucket.test.sql` (new):
  - the bucket is private, WAV only, 5 MB
  - service_role finds the bucket, finds and saves audio, and can't replace or delete it
  - the karigar can't list or upload voice files; anon can't list them
- `supabase/functions/read-aloud/speech.ts` (new): the templates, `spokenGrams`, `spokenRupees`, `karatOf`
- `supabase/functions/read-aloud/read_aloud.ts` (new): the request steps, the Sarvam call, the voices, the file name
- `supabase/functions/read-aloud/index.ts` (new): the caller's reads (`ledger_entries` with its job and pair, `entry_status`), the bucket (sign, upload), CORS, 405
- `supabase/functions/read-aloud/read_aloud_test.ts` (new): 14 tests:
  - every kind in all four languages, word for word, plus labour payment and "waiting for the karigar"
  - grams, rupees and purity for speaking
  - the first call sends the Kannada sentence, kn-IN, the model, the speaker and the key header, saves `<entryId>/kn-<64 hex>.wav` and signs it for 600 s
  - the second call is `cached: true` with no Sarvam call
  - each language has its own voice and file
  - a status change gives a new file
  - 401 (none and forged), 400 (bad id, `fr`, no body), 503 and 404, all without asking Sarvam
  - eight Sarvam failures each give a 502 with their own message, and nothing is saved
  - the key is in no answer and no log line, including when Sarvam echoes it and when saving fails (500)
- `docs/BUILD_LOG.md`: this entry
**How to check:**
- `PGHOST=localhost PGPORT=54329 PGUSER=postgres bash supabase/tests/run.sh` on a throwaway local Postgres 18: PASS for all eleven files, "All database tests passed."
- Mutation checks on the migration (each restored afterwards):
  - without the `storage.objects` grant, 97 fails with "permission denied"
  - with `public = true`, 97 fails on "voice bucket is private"
- `npx deno test supabase/functions/`: "ok | 64 passed | 0 failed" (50 + 14 new).
- Mutation check on the function: with the cache check switched off, "the same entry again is cached" fails. Restored.
- `npx deno check supabase/functions/read-aloud/index.ts`: no errors. `npx deno lint` on the folder: clean. `npx deno fmt` applied.
- No app files changed (`app_config.dart` and `fake_repositories.dart` show in `git status` only as line-ending changes; `git diff` is empty).
**To check (Jenosh, Kannada text):**
1. `A 214 ಕೆಲಸದ ನಮೂದು 1: 22 ಕ್ಯಾರೆಟ್ ಚಿನ್ನ 50 ಗ್ರಾಂ ನೀಡಲಾಗಿದೆ. ನಿಮ್ಮ ದೃಢೀಕರಣಕ್ಕಾಗಿ ಕಾಯುತ್ತಿದೆ.` (issue)
2. `A 214 ಕೆಲಸದ ನಮೂದು 2: 22 ಕ್ಯಾರೆಟ್ ಆಭರಣ 47.7 ಗ್ರಾಂ ಹಿಂತಿರುಗಿಸಲಾಗಿದೆ, ಇದರಲ್ಲಿ 1.2 ಗ್ರಾಂ ಕಲ್ಲು ಸೇರಿದೆ. ಇಬ್ಬರೂ ಒಪ್ಪಿದ್ದಾರೆ.` (pieces, with stones)
3. `A 214 ಕೆಲಸದ ನಮೂದು 3: 22 ಕ್ಯಾರೆಟ್ ತುಣುಕು 0.55 ಗ್ರಾಂ ಹಿಂತಿರುಗಿಸಲಾಗಿದೆ. ತಪ್ಪು ಎಂದು ಗುರುತಿಸಲಾಗಿದೆ.` (scrap, flagged)
4. `A 214 ಕೆಲಸದ ನಮೂದು 4: ಹಿಂದಿನ ನಮೂದಿಗೆ ತಿದ್ದುಪಡಿ, 22 ಕ್ಯಾರೆಟ್ ಚಿನ್ನ 0.6 ಗ್ರಾಂ. ಜ್ಯುವೆಲರ್ ದೃಢೀಕರಣಕ್ಕಾಗಿ ಕಾಯುತ್ತಿದೆ.` (adjustment)
5. `A 214 ಕೆಲಸದ ನಮೂದು 5: 1250.50 ರೂಪಾಯಿಗೆ ಇತ್ಯರ್ಥ. ಇಬ್ಬರೂ ಒಪ್ಪಿದ್ದಾರೆ.` (settlement)
6. `… 500 ರೂಪಾಯಿ ಕೂಲಿ ಪಾವತಿ. ಕಾರಿಗರ್ ದೃಢೀಕರಣಕ್ಕಾಗಿ ಕಾಯುತ್ತಿದೆ.` (labour payment)

Hemesh will judge the Kannada audio by ear in H5.3.

**To check (Hemesh, Tamil):**
1. `வேலை A 214, பதிவு 1: 22 கேரட் தங்கம் 50 கிராம் கொடுக்கப்பட்டது. உங்கள் உறுதிப்படுத்தலுக்காகக் காத்திருக்கிறது.` (issue)
2. `வேலை A 214, பதிவு 2: 22 கேரட் நகைகள் 47.7 கிராம் திரும்ப வந்தன, இதில் 1.2 கிராம் கற்கள் அடங்கும். இருவரும் ஒப்புக்கொண்டனர்.` (pieces, with stones)
3. `வேலை A 214, பதிவு 3: 22 கேரட் கழிவு 0.55 கிராம் திரும்ப வந்தது. தவறு எனக் குறிக்கப்பட்டது.` (scrap, flagged)
4. `வேலை A 214, பதிவு 4: முந்தைய பதிவுக்குத் திருத்தம், 22 கேரட் தங்கம் 0.6 கிராம். நகைக்கடைக்காரரின் உறுதிப்படுத்தலுக்காகக் காத்திருக்கிறது.` (adjustment)
5. `வேலை A 214, பதிவு 5: 1250.50 ரூபாய்க்குத் தீர்வு. இருவரும் ஒப்புக்கொண்டனர்.` (settlement)
6. `… 500 ரூபாய் கூலி செலுத்தப்பட்டது. பொற்கொல்லரின் உறுதிப்படுத்தலுக்காகக் காத்திருக்கிறது.` (labour payment)

**Learned:**
- Supabase Storage keeps each file as a row in `storage.objects`, so the same rules apply as for our tables: row level security for app users, plain grants for service_role.
- A *signed URL* is a link with a built-in expiry. Anyone holding it can play the file until it expires, without logging in, which is what an audio player needs.
- Asking Storage to sign a file that isn't there fails. read-aloud uses that one call as "is it saved already?".
**Problems:** The first database test run failed with "permission denied for schema tests": as in 80_service_role, service_role can't call the test helpers. The results are now kept in variables and checked after switching back, the same pattern as 90_agent_notes.

### 2026-12-12 00:10 · Hemesh · L1.3 · Tamil on the live project: try-agents.ps1 checks Tamil
**What:** `try-agents.ps1` now calls both agents in Tamil and uses `fr` as its "unknown language" example. The functions' 400 message now lists Tamil ("en, kn, hi or ta"). On the live project Tamil worked once Hemesh redeployed both functions.
**Why:** In the app, the karigar's Reconcile showed no Tamil explanation. The script showed both Tamil calls answering `400 "language must be en, kn or hi"`, which is the old message, so the deployed functions were still the pre-L1.3 code. After `npx supabase functions deploy agent-reconcile --use-api` and `... agent-dispute --use-api`, Tamil came back.
**Files:**
- `supabase/scripts/try-agents.ps1`:
  - "reconcile, Tamil" and "dispute, Tamil" calls, with a note on what each status means
  - prints Kannada, Hindi and Tamil text as letters (UTF-8 console)
  - unknown language is `fr`
- `supabase/functions/_shared/agent.ts`: the 400 message names Tamil
- `docs/BUILD_LOG.md`: this entry
**How to check:** `npx deno test supabase/functions/`: "ok | 50 passed | 0 failed". Hemesh ran `try-agents.ps1` before the redeploy: both Tamil calls gave 400 with the old message. After the redeploy he reported that Tamil works.
**Learned:** The text of an error message shows which version of a function is running: the old wording meant the old code.
**Problems:** The functions hadn't been redeployed after the L1.3 change; redeploying fixed it.

### 2026-12-11 23:55 · Hemesh · L1.3 · Tamil in the backend: language checks, Edge Functions, number guard
**What:**
- **New migration `20261211234500_tamil_language.sql`:** `profiles.language` and `agent_notes.language` now allow `'ta'` as well as en/kn/hi. Each check is dropped and added again under the same name; old migrations are untouched.
- **Edge Functions:** `ta: "Tamil"` is in `LANGUAGES` (`_shared/format.ts`), so `agent-reconcile` and `agent-dispute` accept `language: "ta"`, tell Lyzr "Tamil (ta)" and save the answer as a Tamil note.
- **Number guard:** `normaliseDigits` now also reads Tamil digits (௦-௯) as 0-9. A Tamil reply that repeats "௦.௨௨௯" passes, and one that works out its own number ("௦.௨௫") is refused, exactly as for Kannada and Hindi.
**Why:**
- **Without the migration** a Tamil profile can't be saved, and a Tamil explanation from Lyzr would fail to save in `agent_notes` (the function would answer 500).
- **Without the digit rule** a Lyzr reply written in Tamil digits would slip past the "AI never calculates" guard, because the guard would see no numbers at all.
- **The check is replaced, not loosened:** French and other languages are still refused, and `agent_notes` stays append-only (its trigger is about rows, not checks).
- **Rejected: dropping the language checks.** A check is the database's guarantee that every note and profile is in a language the app can show.
**Files:**
- `supabase/migrations/20261211234500_tamil_language.sql` (new): the two checks with `'ta'`
- `supabase/tests/95_tamil_language.test.sql` (new):
  - the karigar changes his own profile to Tamil
  - a new profile can start in Tamil
  - an unknown language is still refused for profiles and notes
  - service_role saves a Tamil note and the karigar reads it
  - a Tamil note still can't be changed or deleted
- `supabase/tests/90_agent_notes.test.sql`: its "unknown language" example is now `'fr'` (it was `'ta'`, which is now allowed). Same rule, same check.
- `supabase/functions/_shared/format.ts`: `ta: "Tamil"` in `LANGUAGES`; `normaliseDigits` handles Devanagari, Tamil and Kannada digits through one list of where each script's zero sits
- `supabase/functions/_shared/format_test.ts`:
  - `isLanguage` accepts ta (fr is the unknown example now)
  - Tamil digits are normalised, all ten of them
  - the guard accepts repeated Tamil-digit numbers and catches new ones
- `supabase/functions/agent-reconcile/reconcile_test.ts`:
  - Tamil is sent as "Tamil (ta)" and saved as `ta`
  - a Tamil reply with a worked-out number is refused (502, nothing saved)
  - the bad-language example is now `fr`
- `supabase/functions/agent-dispute/dispute_test.ts`: Tamil is sent as "Tamil (ta)" and saved as `ta`
- `docs/BUILD_LOG.md`: this entry
**How to check:**
- `PGHOST=localhost PGPORT=54329 PGUSER=postgres bash supabase/tests/run.sh` on a throwaway local Postgres 18: PASS for all ten files, "All database tests passed."
- **Mutation check:** without the new migration, 95_tamil_language fails with `new row for relation "profiles" violates check constraint "profiles_language_check"`.
- `npx deno test supabase/functions/`: "ok | 50 passed | 0 failed" (46 + 4 new).
- `npx deno check` on both `index.ts` files: no errors.
- `npx deno lint` on the changed files: clean.
- `npx deno fmt` applied to the changed files.
- No app files changed.
**Still to do (Hemesh, against the real project):**
- run the migration in the SQL Editor
- redeploy `agent-reconcile` and `agent-dispute`
- add the Tamil word list to both Lyzr agents' instructions in Lyzr Studio
**To check (Hemesh, Tamil):** the Lyzr word list in this step's handover message uses the same Tamil words as `app_ta.arb` (L1.2).
**Learned:** Postgres names an unnamed column check `<table>_<column>_check`, so a later migration can drop and re-add it by that name. Changing a check with `alter table` checks every existing row against the new rule; they all pass here because the list only grew.
**Problems:** Two old tests used Tamil as their "unknown language" example. Now that Tamil is allowed they use French instead. They check the same rule, so this isn't a weakened test.

### 2026-12-11 23:46 · Hemesh · L1.2 · Tamil in the app: app_ta.arb, Noto Sans Tamil, Tamil small-screen checks
**What:**
- **Tamil (`ta`) is now a full app language:** `app_ta.arb` has all 199 strings, in everyday Tamil. It shows up in the globe button's list as தமிழ் (L1.1 lists only languages that have an `.arb` file), and a Tamil phone or a Tamil profile opens in Tamil.
- **Noto Sans Tamil** (variable font, SIL OFL, 333 KB) is bundled like the Kannada and Devanagari fonts and added to the theme's font fallback.
- **Every screen is checked in Tamil at 360 × 640:** Tamil was added to the existing kn/hi small-screen test loops (login, jeweller home and dashboard, new job, karigar home, timeline, return, Reconcile, progress stepper).
**Why:**
- **Same terms everywhere,** so a goldsmith reads one word for one thing:

| Meaning | Tamil | Note |
|---|---|---|
| jeweller | நகைக்கடைக்காரர் | **proposed, please confirm** (alternatives: நகை வியாபாரி, ஜுவல்லர்) |
| karigar | பொற்கொல்லர் | **proposed, please confirm** (alternatives: நகைத் தொழிலாளி, காரிகர்) |
| wastage | சேதாரம் | the word used in Tamil jewellery shops |
| fine gold | சுத்தத் தங்கம் | |
| purity | தரம் | |
| weight / grams | எடை / கிராம் | weights themselves stay "47.700 g" from `formatMg` |
| entry | பதிவு | |
| ledger / account / balance | கணக்கு | |
| confirm | உறுதி செய் | |
| flag / flagged | புகார் | "Something's wrong" = ஏதோ தவறு |
| job | வேலை | |
| issued / returned | கொடுத்தது / திரும்ப வந்தது | |
| pieces / scrap | நகைகள் / கழிவு | filings = அரத்தூள் |
| labour | கூலி | |
| settlement | தீர்வு | |
| excess / loss / allowance | கூடுதல் / இழப்பு / அனுமதி | |
| reconcile | கணக்கு சரிபார்ப்பு | |
| timeline | வரலாறு | |

- **Rejected: ஆசாரி for karigar.** It is common in speech but is also a caste name, so it doesn't belong in an app label.
- **The role words are spelled out in Tamil script,** not transliterated as in Kannada (ಕಾರಿಗರ್) and Hindi (कारीगर), because "karigar" is not an everyday word in Tamil Nadu. This is easy to change if you prefer the transliteration.
**Files:**
- `app/lib/l10n/app_ta.arb` (new): every key, in the same order as `app_en.arb`. A script checked that no key is missing and every `{placeholder}` matches English.
- `app/lib/l10n/app_localizations_ta.dart` (new, generated), `app/lib/l10n/app_localizations.dart` (generated): Tamil added
- `app/assets/fonts/NotoSansTamil.ttf`, `app/assets/fonts/NotoSansTamil-OFL.txt` (new): from github.com/google/fonts (`ofl/notosanstamil`), with its licence
- `app/pubspec.yaml`: the `NotoSansTamil` font family
- `app/lib/core/theme.dart`: `NotoSansTamil` added to `fallbackFonts`
- Tests:
  - `app/test/l10n_test.dart`: Tamil is supported; a Tamil text check for the two role words
  - `app/test/app_locale_test.dart`: a Tamil profile gets Tamil; a Tamil device shows Tamil before login; "a language we lack" now uses French (it used Tamil, which we now have)
  - `app/test/language_switch_test.dart`: the sheet lists தமிழ், and picking it changes the login text and shows "TA"
  - `app/test/core/theme_test.dart`: the fallback includes `NotoSansTamil`
  - `app/test/helpers/profile_language.dart`: a Tamil test device gives the demo profiles Tamil
  - `'ta'` added to the language loops in `app_test.dart`, `login_hero_test.dart`, `features/forms_redesign_test.dart`, `features/k6_polish_test.dart`, `features/issue/new_job_screen_test.dart`, `features/jobs/jeweller_dashboard_test.dart`, `features/jobs/jeweller_dashboard_wide_test.dart`, `features/jobs/jeweller_home_screen_test.dart`, `features/jobs/job_timeline_screen_test.dart`, `features/karigar/karigar_home_redesign_test.dart`, `features/karigar/karigar_home_screen_test.dart`, `features/reconcile/reconcile_screen_test.dart`, `features/returns/return_screen_test.dart`, `widgets/progress_stepper_test.dart`
- `docs/BUILD_LOG.md`: this entry
**How to check:** `flutter analyze`: "No issues found!". `flutter test`: "All tests passed!" (495 = 472 + 23: the Tamil runs of the looped tests plus the new Tamil checks). No Tamil overflow at 360 × 640.
**To check (Hemesh, Tamil):** please confirm the two role words above, then read every string:

| Key | English | Tamil |
|---|---|---|
| `appTitle` | FairGram | FairGram |
| `loginTagline` | One gold ledger for jeweller and karigar | நகைக்கடைக்காரருக்கும் பொற்கொல்லருக்கும் ஒரே தங்கக் கணக்கு |
| `tryAsJeweller` | Try as Jeweller | நகைக்கடைக்காரராகப் பார்க்க |
| `tryAsKarigar` | Try as Karigar | பொற்கொல்லராகப் பார்க்க |
| `jewellerHomeTitle` | Jeweller | நகைக்கடைக்காரர் |
| `karigarHomeTitle` | Karigar | பொற்கொல்லர் |
| `comingSoon` | Jobs will appear here soon. | வேலைகள் விரைவில் இங்கே தெரியும். |
| `logOut` | Log out | வெளியேறு |
| `newJob` | New job | புதிய வேலை |
| `noJobsYet` | No jobs yet | இன்னும் வேலைகள் இல்லை |
| `noJobsSubtitle` | Create a job to issue gold to a karigar. | பொற்கொல்லருக்குத் தங்கம் கொடுக்க ஒரு வேலையை உருவாக்குங்கள். |
| `dueDateLabel` | Due {date} | கெடு {date} |
| `jobStatusOpen` | Open | நடப்பில் |
| `jobStatusReturned` | Returned | திரும்ப வந்தது |
| `jobStatusSettled` | Settled | முடிந்தது |
| `waitingBadge` | Waiting ({count}) | நிலுவை ({count}) |
| `couldNotLoadJobs` | Could not load jobs. Please try again. | வேலைகளைக் காட்ட முடியவில்லை. மீண்டும் முயலுங்கள். |
| `retry` | Try again | மீண்டும் முயல்க |
| `couldNotLoadKarigars` | Could not load karigars. Please try again. | பொற்கொல்லர்களைக் காட்ட முடியவில்லை. மீண்டும் முயலுங்கள். |
| `noKarigarsYet` | No karigars available. | பொற்கொல்லர்கள் யாரும் இல்லை. |
| `karigarLabel` | Karigar | பொற்கொல்லர் |
| `jobCodeLabel` | Job code | வேலை எண் |
| `jobCodeHint` | e.g. A-215 | எ.கா. A-215 |
| `jobCodeRequired` | Enter a job code. | வேலை எண்ணை உள்ளிடுங்கள். |
| `jobCodeTooLong` | Job code must be 20 characters or less. | வேலை எண் 20 எழுத்துகளுக்குள் இருக்க வேண்டும். |
| `jobDescriptionLabel` | Description | விவரம் |
| `jobDescriptionHint` | e.g. Gold bangles | எ.கா. தங்க வளையல்கள் |
| `purityLabel` | Purity | தரம் |
| `purity22k` | 22K (916) | 22K (916) |
| `purity18k` | 18K (750) | 18K (750) |
| `purity24k` | 24K (999) | 24K (999) |
| `wastagePercentLabel` | Agreed wastage (%) | ஒப்புக்கொண்ட சேதாரம் (%) |
| `wastagePercentHint` | e.g. 3 | எ.கா. 3 |
| `wastagePercentInvalid` | Enter wastage between 0% and 100% (up to 2 decimals). | சேதாரத்தை 0% முதல் 100% வரை உள்ளிடுங்கள் (2 தசம இடங்கள் வரை). |
| `dueDateFieldLabel` | Due date (optional) | கெடு தேதி (விருப்பம்) |
| `occasionDateFieldLabel` | Occasion date (optional) | விசேஷ தேதி (விருப்பம்) |
| `dateNotSet` | Not set | அமைக்கவில்லை |
| `clearDateTooltip` | Clear date | தேதியை நீக்கு |
| `goldWeightLabel` | Gold weight (g) | தங்க எடை (கிராம்) |
| `goldWeightHint` | e.g. 20.000 | எ.கா. 20.000 |
| `goldWeightInvalid` | Enter a valid weight with up to 3 decimals (e.g. 20.000). | சரியான எடையை 3 தசம இடங்கள் வரை உள்ளிடுங்கள் (எ.கா. 20.000). |
| `goldWeightMustBePositive` | Gold weight must be greater than 0. | தங்க எடை 0-ஐ விட அதிகமாக இருக்க வேண்டும். |
| `stoneWeightLabel` | Stone weight (g, optional) | கல் எடை (கிராம், விருப்பம்) |
| `stoneWeightHint` | e.g. 0.000 | எ.கா. 0.000 |
| `stoneWeightInvalid` | Enter a valid stone weight with up to 3 decimals. | சரியான கல் எடையை 3 தசம இடங்கள் வரை உள்ளிடுங்கள். |
| `stoneWeightExceedsGold` | Stone weight cannot exceed gold weight. | கல் எடை தங்க எடையை விட அதிகமாக இருக்கக் கூடாது. |
| `enteredWeightPreview` | Weight: {weight} | எடை: {weight} |
| `stoneWeightPreview` | Stones: {weight} | கற்கள்: {weight} |
| `fineGoldPreview` | Fine gold: {weight} | சுத்தத் தங்கம்: {weight} |
| `issueGoldButton` | Create job & issue gold | வேலையை உருவாக்கித் தங்கம் கொடு |
| `createJobFailed` | Could not create job: {reason} | வேலையை உருவாக்க முடியவில்லை: {reason} |
| `couldNotLoadWaitingEntries` | Could not load waiting entries. Please try again. | நிலுவைப் பதிவுகளைக் காட்ட முடியவில்லை. மீண்டும் முயலுங்கள். |
| `karigarAllCaughtUp` | All caught up | எல்லாம் முடிந்தது |
| `karigarNoWaitingEntries` | Nothing is waiting for your confirmation. | நீங்கள் உறுதி செய்ய எதுவும் இல்லை. |
| `jobEntryLabel` | {jobCode} · Entry #{entryNo} | {jobCode} · பதிவு #{entryNo} |
| `entryKindIssue` | Gold issued | தங்கம் கொடுக்கப்பட்டது |
| `entryKindReturnPiece` | Pieces returned | நகைகள் திரும்ப வந்தன |
| `entryKindReturnScrap` | Scrap returned | கழிவு திரும்ப வந்தது |
| `entryKindAdjustment` | Adjustment | திருத்தம் |
| `entryKindSettlement` | Settlement | தீர்வு |
| `entryKindPayment` | Payment | கூலி செலுத்தல் |
| `purityOtherPpt` | {ppt} ppt | {ppt} ppt |
| `listenButton` | Listen | கேளுங்கள் |
| `voiceReadyMessage` | Voice summary ready. | குரல் சுருக்கம் தயார். |
| `listenFailedMessage` | Could not load voice summary. Please try again. | குரல் சுருக்கத்தைக் கொண்டுவர முடியவில்லை. மீண்டும் முயலுங்கள். |
| `confirmButton` | Confirm | உறுதி செய் |
| `flagButton` | Something's wrong | ஏதோ தவறு |
| `flagDialogTitle` | What's wrong? | என்ன தவறு? |
| `flagCommentLabel` | Explain what looks wrong | எது தவறாகத் தெரிகிறது என்று எழுதுங்கள் |
| `flagCommentHint` | e.g. Scale showed 49.500 g | எ.கா. தராசில் 49.500 g காட்டியது |
| `flagCommentRequired` | Please write what is wrong. | என்ன தவறு என்று எழுதுங்கள். |
| `cancelButton` | Cancel | ரத்து |
| `sendFlagButton` | Send flag | புகார் அனுப்பு |
| `entryConfirmedMessage` | Confirmed. | உறுதி செய்யப்பட்டது. |
| `entryFlaggedMessage` | Flagged for correction. | திருத்தத்துக்காகக் குறிக்கப்பட்டது. |
| `entryActionFailed` | Could not save your decision. Please try again. | உங்கள் முடிவைச் சேமிக்க முடியவில்லை. மீண்டும் முயலுங்கள். |
| `jobTimelineTitle` | Job timeline | வேலையின் வரலாறு |
| `couldNotLoadTimeline` | Could not load job timeline. Please try again. | வேலையின் வரலாற்றைக் காட்ட முடியவில்லை. மீண்டும் முயலுங்கள். |
| `noEntriesYet` | No ledger entries yet | இன்னும் பதிவுகள் இல்லை |
| `noEntriesSubtitle` | Entries for this job will appear here. | இந்த வேலையின் பதிவுகள் இங்கே தெரியும். |
| `recordVerified` | Record verified | பதிவு சரிபார்க்கப்பட்டது |
| `tamperWarningTitle` | Record tampered | பதிவு மாற்றப்பட்டுள்ளது |
| `tamperWarningMessage` | Changed after saving: {entries} | சேமித்த பின் மாற்றப்பட்டவை: {entries} |
| `entryNumberLabel` | Entry #{entryNo} | பதிவு #{entryNo} |
| `wastageSummary` | {percent}% wastage | {percent}% சேதாரம் |
| `statusBothAgreed` | ✓✓ Both agreed | ✓✓ இருவரும் ஒப்புக்கொண்டனர் |
| `statusWaitingForKarigar` | Waiting for karigar | பொற்கொல்லருக்காகக் காத்திருக்கிறது |
| `statusWaitingForJeweller` | Waiting for jeweller | நகைக்கடைக்காரருக்காகக் காத்திருக்கிறது |
| `statusWaitingForBoth` | Waiting for both | இருவருக்காகவும் காத்திருக்கிறது |
| `statusFlagged` | ⚑ Flagged | ⚑ புகார் உள்ளது |
| `flaggedReasonLabel` | Reason: {comment} | காரணம்: {comment} |
| `returnGoldButton` | Return | திருப்பிக் கொடு |
| `reconcileButton` | Reconcile | கணக்கு சரிபார் |
| `returnScreenTitle` | Record return | திருப்பிக் கொடுத்ததைப் பதிவு செய் |
| `couldNotLoadJob` | Could not load job details. Please try again. | வேலை விவரங்களைக் காட்ட முடியவில்லை. மீண்டும் முயலுங்கள். |
| `returnKindLabel` | What is being returned? | எதைத் திருப்பித் தருகிறீர்கள்? |
| `returnPiecesOption` | Pieces | நகைகள் |
| `returnScrapOption` | Scrap | கழிவு |
| `returnNoteLabel` | Note (optional) | குறிப்பு (விருப்பம்) |
| `returnNoteHint` | e.g. 2 bangles or filings | எ.கா. 2 வளையல்கள் அல்லது அரத்தூள் |
| `saveReturnButton` | Record return | திருப்பிக் கொடுத்ததைப் பதிவு செய் |
| `returnSavedMessage` | Return recorded. Waiting for confirmation. | பதிவு செய்யப்பட்டது. உறுதிக்காகக் காத்திருக்கிறது. |
| `saveReturnFailed` | Could not record return: {reason} | பதிவு செய்ய முடியவில்லை: {reason} |
| `reconcileScreenTitle` | Reconcile | கணக்கு சரிபார்ப்பு |
| `couldNotLoadBalance` | Could not load balance. Please try again. | கணக்கைக் காட்ட முடியவில்லை. மீண்டும் முயலுங்கள். |
| `verdictNoAgreedEntriesTitle` | No agreed entries yet | இன்னும் ஒப்புக்கொண்ட பதிவுகள் இல்லை |
| `verdictNoAgreedEntriesSubtitle` | Confirm entries on the timeline to calculate the balance. | கணக்கிட, வரலாற்றில் உள்ள பதிவுகளை உறுதி செய்யுங்கள். |
| `verdictLooksWrongTitle` | Check entries — more returned than issued | பதிவுகளைச் சரிபாருங்கள் — கொடுத்ததை விட அதிகம் திரும்ப வந்துள்ளது |
| `verdictLooksWrongSubtitle` | Returned fine gold is more than issued fine gold. | திரும்ப வந்த சுத்தத் தங்கம் கொடுத்ததை விட அதிகம். |
| `verdictWithinAllowanceTitle` | Within agreed wastage | ஒப்புக்கொண்ட சேதாரத்துக்குள் |
| `verdictWithinAllowanceSubtitle` | No excess gold loss beyond the agreed allowance. | ஒப்புக்கொண்ட அளவுக்கு மேல் தங்க இழப்பு இல்லை. |
| `verdictExcessTitle` | Excess loss: {weight} ({purity}) | கூடுதல் இழப்பு: {weight} ({purity}) |
| `verdictExcessSubtitle` | {fineWeight} fine gold above the {wastage} allowance | {wastage} சேதார அளவை விட {fineWeight} சுத்தத் தங்கம் அதிகம் |
| `pendingEntriesNotice` | {count} pending entries are not counted until both sides confirm. | இருவரும் உறுதி செய்யும் வரை {count} நிலுவைப் பதிவுகள் கணக்கில் சேராது. |
| `balanceTableTitle` | Agreed balance | ஒப்புக்கொண்ட கணக்கு |
| `balanceIssuedLabel` | Issued | கொடுத்தது |
| `balanceReturnedLabel` | Returned | திரும்ப வந்தது |
| `balanceLossLabel` | Actual loss | உண்மை இழப்பு |
| `balanceAllowanceLabel` | Agreed allowance | ஒப்புக்கொண்ட சேதாரம் |
| `balanceExcessLabel` | Excess | கூடுதல் |
| `balanceFineColumn` | Fine gold | சுத்தத் தங்கம் |
| `balanceJobPurityColumn` | {purity} | {purity} |
| `explanationCardTitle` | Explanation | விளக்கம் |
| `explanationLoadFailed` | Could not load explanation right now. | இப்போது விளக்கத்தைக் காட்ட முடியவில்லை. |
| `helpUsSettleButton` | Help us settle | தீர்வுக்கு உதவுங்கள் |
| `helpUsSettleTitle` | Help us settle | தீர்வுக்கு உதவி |
| `disputePositionsLabel` | Both sides | இரு தரப்பும் |
| `disputeOptionsLabel` | Fair options | நியாயமான வழிகள் |
| `disputeHelpLoadFailed` | Could not load settlement help. Please try again. | தீர்வு உதவியைக் காட்ட முடியவில்லை. மீண்டும் முயலுங்கள். |
| `settlementSectionTitle` | Settlement | தீர்வு |
| `settlementChoiceReturnGold` | Karigar returns extra gold | பொற்கொல்லர் கூடுதல் தங்கத்தைத் திருப்பித் தருவார் |
| `settlementChoiceDeductLabour` | Deduct value from labour | மதிப்பைக் கூலியில் கழி |
| `settlementChoiceAcceptReason` | Accept excess with reason | காரணத்துடன் கூடுதலை ஏற்றுக்கொள் |
| `settlementChoiceNoExcess` | Settle with no excess | கூடுதல் இல்லாமல் தீர்வு |
| `goldRatePerGramLabel` | Fine gold rate (₹ / g) | சுத்தத் தங்க விலை (₹ / கிராம்) |
| `goldRatePerGramHint` | e.g. 8000 | எ.கா. 8000 |
| `goldRateInvalid` | Enter a valid gold rate greater than 0. | 0-ஐ விட அதிகமான சரியான தங்க விலையை உள்ளிடுங்கள். |
| `deductionAmountPreview` | Deduction amount: {amount} | கழிக்கும் தொகை: {amount} |
| `settlementNoteLabel` | Reason or note (optional) | காரணம் அல்லது குறிப்பு (விருப்பம்) |
| `settlementReasonRequiredLabel` | Reason (required) | காரணம் (கட்டாயம்) |
| `settlementNoteHint` | e.g. Heavy filigree needed extra filing | எ.கா. நுணுக்கமான வேலைக்குக் கூடுதல் அராவுதல் தேவைப்பட்டது |
| `settlementReasonRequiredError` | Please write a reason for accepting the excess. | கூடுதலை ஏற்கக் காரணத்தை எழுதுங்கள். |
| `proposeSettlementButton` | Propose settlement | தீர்வை முன்மொழி |
| `settlementProposedMessage` | Settlement proposed. Waiting for confirmation. | தீர்வு முன்மொழியப்பட்டது. உறுதிக்காகக் காத்திருக்கிறது. |
| `settlementSubmitFailed` | Could not propose settlement: {reason} | தீர்வை முன்மொழிய முடியவில்லை: {reason} |
| `settlementEntryTitle` | Proposed settlement | முன்மொழிந்த தீர்வு |
| `settlementAgreedTitle` | Settlement agreed | தீர்வு ஒப்புக்கொள்ளப்பட்டது |
| `settlementDeductionAmount` | Amount: {amount} | தொகை: {amount} |
| `karigarWaitingSectionTitle` | Waiting for you | உங்களுக்காகக் காத்திருப்பவை |
| `karigarMyJobsTitle` | My jobs | என் வேலைகள் |
| `karigarNoJobs` | No jobs yet. | இன்னும் வேலைகள் இல்லை. |
| `karigarHomeLoadFailed` | Could not load your entries and jobs. Please try again. | உங்கள் பதிவுகளையும் வேலைகளையும் காட்ட முடியவில்லை. மீண்டும் முயலுங்கள். |
| `karigarOpenJob` | Open job | வேலையைத் திற |
| `resetDemoButton` | Reset demo | டெமோவை மீண்டும் தொடங்கு |
| `resetDemoDialogTitle` | Reset the demo? | டெமோவை மீண்டும் தொடங்கவா? |
| `resetDemoDialogBody` | The demo jobs are hidden and a fresh A-214 starts, waiting for the karigar. Nothing is deleted from the ledger. | டெமோ வேலைகள் மறைக்கப்பட்டு, புதிய A-214 பொற்கொல்லருக்காகக் காத்திருக்கும். கணக்கிலிருந்து எதுவும் நீக்கப்படாது. |
| `resetDemoConfirm` | Reset | மீண்டும் தொடங்கு |
| `resetDemoDone` | Demo reset. A fresh A-214 is ready. | டெமோ மீண்டும் தொடங்கியது. புதிய A-214 தயார். |
| `resetDemoFailed` | Could not reset the demo: {reason} | டெமோவை மீண்டும் தொடங்க முடியவில்லை: {reason} |
| `switchRoleButton` | Switch role | பங்கை மாற்று |
| `themeUseDark` | Dark theme | இருண்ட தோற்றம் |
| `themeUseLight` | Light theme | வெளிர் தோற்றம் |
| `stepIssued` | Issued | கொடுத்தது |
| `stepReturned` | Returned | திரும்ப வந்தது |
| `stepBothConfirmed` | Both confirmed | இருவரும் உறுதி செய்தனர் |
| `stepSettled` | Settled | முடிந்தது |
| `stepDone` | done | முடிந்தது |
| `stepNow` | now | இப்போது |
| `stepNeedsAttention` | needs attention | கவனம் தேவை |
| `dashboardOpenJobs` | Open jobs | நடப்பு வேலைகள் |
| `dashboardGoldOut` | Gold out with karigars | பொற்கொல்லர்களிடம் உள்ள தங்கம் |
| `dashboardGoldOutCaption` | fine gold, agreed entries | சுத்தத் தங்கம், ஒப்புக்கொண்ட பதிவுகள் |
| `dashboardFlagged` | Entries flagged | புகார் உள்ள பதிவுகள் |
| `dashboardFlaggedChip` | Flagged | புகார் |
| `dashboardJobsTitle` | Jobs | வேலைகள் |
| `jobStageStep` | Step {step} of 4 · {stage} | படி {step} / 4 · {stage} |
| `timelineOverviewTitle` | Overview | சுருக்கம் |
| `timelineEntriesTitle` | Timeline | வரலாறு |
| `partyJeweller` | Jeweller | நகைக்கடைக்காரர் |
| `partyConfirmed` | {party} confirmed | {party} உறுதி செய்தார் |
| `partyNotYet` | {party}: not yet | {party}: இன்னும் இல்லை |
| `verdictOverAllowanceTitle` | Over the agreed wastage | ஒப்புக்கொண்ட சேதாரத்தை விட அதிகம் |
| `heroExcessCaption` | Excess loss in {purity} | {purity}-இல் கூடுதல் இழப்பு |
| `gaugeTitle` | Loss against allowance | சேதார அளவுக்கு எதிரான இழப்பு |
| `gaugeLossValue` | Loss {weight} | இழப்பு {weight} |
| `gaugeAllowanceValue` | Allowance {weight} | அனுமதி {weight} |
| `nothingReturnedTitle` | Nothing returned yet | இன்னும் எதுவும் திரும்ப வரவில்லை |
| `nothingReturnedSubtitle` | The result appears once a return is confirmed by both of you. | நீங்கள் இருவரும் ஒரு திருப்பித் தருதலை உறுதி செய்ததும் முடிவு தெரியும். |
| `nothingReturnedIssued` | Gold out: {weight} of {purity} | வெளியே உள்ள தங்கம்: {purity}-இல் {weight} |
| `formSectionJob` | Job details | வேலை விவரம் |
| `formSectionTerms` | Gold and terms | தங்கமும் நிபந்தனைகளும் |
| `formSectionWeight` | Weight | எடை |
| `formSectionReturnKind` | What is coming back | என்ன திரும்ப வருகிறது |
| `languageButton` | Language | மொழி |
| `languageSheetTitle` | Choose language | மொழியைத் தேர்ந்தெடுங்கள் |
| `languageNameEn` | English | English |
| `languageNameKn` | ಕನ್ನಡ | ಕನ್ನಡ |
| `languageNameHi` | हिन्दी | हिन्दी |
| `languageNameTa` | தமிழ் | தமிழ் |

**Learned:**
- **Adding a language to a Flutter app** is one `.arb` file: `flutter gen-l10n` (or `flutter pub get`) makes `app_localizations_ta.dart` and adds `ta` to `supportedLocales`. Flutter's own texts (back button, date picker) already come in Tamil from `flutter_localizations`.
- **Font fallback:** Inter has no Tamil letters, so Flutter tries each font in `fontFamilyFallback` in turn and draws Tamil with Noto Sans Tamil.
**Problems:** Two old tests used Tamil as the example of "a language the app has no text for". Now that Tamil exists they would test the wrong thing, so they use French instead. They check the same rule, so this isn't a weakened test.

### 2026-12-11 23:37 · Hemesh · L1.1 · Language switch: globe button, remembered on the device
**What:**
- **A globe button with the current language code** ("EN", "KN", "HI") on the login screen (next to the sun/moon) and in both home app bars. On phones it stays in the bar, outside the ⋮ menu, so the language is always one tap away.
- **Tapping it opens a sheet** listing each language in its own script (English, ಕನ್ನಡ, हिन्दी), with the current one ticked; each row is 64 px tall. தமிழ் is already in the list and appears automatically once `app_ta.arb` exists (L1.2), because the sheet only offers languages the app has text for.
- **The pick wins over the profile language** for every screen and is the language sent to `explainBalance`, `disputeHelp` and `readAloud`. With nothing picked it is the profile language, then the device's, as before.
- **The pick is saved on the device** with `shared_preferences` and read in `main()` before the first screen, so it survives a restart. No database change.
**Why:**
- **One order everywhere:** the screen and the AI use the same rule (pick, then profile, then device), so the AI never answers in a different language from the screen.
- **Read once at startup instead of loading in the background:** the first screen is already in the right language, with no flash of English.
- **`shared_preferences`** was already in the app (Supabase uses it for the login session), so `pubspec.yaml` now just names it directly; no new download. It works on Android and web.
- **Rejected:** saving the pick to `profiles.language`. It would need a database write and would change the language on the other person's phone too; the brief says device only.
**Files:**
- `app/lib/data/language_choice.dart` (new): `languageChoiceProvider` (the pick, saved with `choose`), `savedLanguageProvider` and `loadSavedLanguage` (startup), `availableLanguages`, `resolveLanguage` / `aiLanguage` (pick → profile → device), `deviceLanguage`
- `app/lib/widgets/language_button.dart` (new): `LanguageButton` and `showLanguageSheet`
- `app/lib/main.dart`: reads the saved pick before `runApp`; the pick overrides the profile's language in `MaterialApp.locale`
- `app/lib/features/login/login_screen.dart`: language button next to the theme switch
- `app/lib/features/login/home_account_actions.dart`: language button in both home app bars, on every width
- `app/lib/features/reconcile/reconcile_screen.dart`, `app/lib/features/karigar/karigar_home_screen.dart`: the AI calls use `aiLanguage(ref)`
- `app/lib/l10n/app_en.arb`, `app_kn.arb`, `app_hi.arb` and the generated `app_localizations*.dart`: 6 new strings
- `app/pubspec.yaml`, `app/pubspec.lock`: `shared_preferences: ^2.5.6` as a direct dependency
- `app/test/language_switch_test.dart` (new, 14 tests):
  - the sheet lists the languages in their own script, the current one ticked; the button and rows are ≥ 56 px; only languages with text are offered
  - picking changes the login text (kn, then hi), wins over the jeweller's English profile and the karigar's Kannada profile (at 360 × 640, no overflow); with nothing picked the profile still applies
  - the AI calls get the pick: `explainBalance` and `disputeHelp` on Reconcile, `readAloud` on the karigar home; nothing picked → the profile language
  - restart: the pick is saved in (fake) preferences, `loadSavedLanguage` returns it and a fresh app opens in it, even over the jeweller's English profile; nothing saved or an unknown language → null; the pick → profile → device order
- `docs/BUILD_LOG.md`: this entry
**How to check:** `flutter analyze`: "No issues found!". `flutter test`: "All tests passed!" (472 = 458 + 14 new). No existing test changed; the existing kn/hi small-screen tests pass with the new button in the bar.
**To check (Hemesh):** new strings: "Language" / ಭಾಷೆ / भाषा (button tooltip), "Choose language" / ಭಾಷೆ ಆರಿಸಿ / भाषा चुनें (sheet title). The language names are the same in every file.
**Learned:**
- **`shared_preferences`** stores small key–value settings on the device (Android's SharedPreferences, the browser's localStorage on web). Tests replace it with `SharedPreferences.setMockInitialValues({...})`.
- **Overriding a provider in `main()`** (`savedLanguageProvider.overrideWithValue(saved)`) hands a value read before the app started to every screen, and tests can give their own value the same way.
**Problems:**
- The Reconcile test couldn't find "Help us settle": Reconcile is a lazy list, so the button isn't built until it is scrolled near. The test uses `scrollUntilVisible`.
- Running `dart format lib` also reformatted `weight_engine.dart`, `app_config.dart` and `fake_repositories.dart` (formatting only). They were put back as in the last commit and are not part of this step.

### 2026-12-11 23:21 · Hemesh · P2.5 · Wide screens: two-column jeweller dashboard
**What:**
- **From 1000 px wide,** the jeweller dashboard has two columns: the three number tiles stacked in a 340 px left column (gold out on top, the two counts side by side) and the "Jobs" list filling the right. The whole dashboard is at most 1200 px wide and centred.
- **600–999 px** keeps one column with the three tiles in a row; **phones** keep one column with gold out on top. Both are unchanged.
- **Every other screen** was already centred with a maximum width (login 440, forms 640, karigar home 640, timeline and Reconcile 720). This step tests that on a 1920 px screen.
**Why:**
- **The brief:** wide screens centred, the jeweller dashboard in two columns, phones unchanged. Judges will likely see the web build on a laptop, where one 720 px column leaves most of the screen empty.
- **Rejected: a two-column grid of job cards.** With the one demo job it would show a half-width card and an empty gap; numbers-left, jobs-right fills the screen with one job or many.
- **The left column reuses `_StatTiles`.** At 340 px its own phone layout applies, so no new tile layout was needed.
**Files:**
- `app/lib/features/jobs/jeweller_home_screen.dart`: `twoColumnWidth` (1000), `wideMaxWidth` (1200), `statsColumnWidth` (340); `_buildBody` picks two columns or one with a `LayoutBuilder`. Cards keep their fade-in and tilt.
- `app/test/features/jobs/jeweller_dashboard_wide_test.dart` (new, 8 tests):
  - 1280 px: tiles in the left column and A-214 in the right
  - 1920 px: at most 1200 px and centred
  - 360 and 800 px: single column as before
  - 999 px is one column and 1000 px is two
  - kn and hi render cleanly in two columns
  - the new job form at 1920 px is centred and ≤ 640 px
- `app/test/features/jobs/jeweller_dashboard_test.dart`: **one test changed** (see Problems)
- `docs/BUILD_LOG.md`: this entry
**How to check:** `flutter analyze`: "No issues found!". `flutter test`: "All tests passed!" (458 = 450 + 8 new).
**To check (Hemesh):** no new strings.
**Learned:** A `Row` inside a `ListView` is fine (the list gives it a fixed width); an `Expanded` in that row then takes the width left after the fixed 340 px column.
**Problems:**
- **Changed test:** my own P2.3(b) test "wide screen: the three tiles sit in one row" used a 1000 × 800 window. From 1000 px the tiles now go into the left column, so the one-row layout applies between 600 and 999 px. The test now uses 800 px (renamed "tablet width") and still checks the same one-row layout; the new tests cover 1000 px and above.
- A new test first checked that the new job form's scroll area was narrower than the screen. The form scrolls across the full window and centres its content inside, so the test now checks the form's section cards are centred and ≤ 640 px.

### 2026-12-11 23:13 · Hemesh · P2.4 · Motion: page transitions, fade-ins, dashboard tilt, success tick
**What:** Short motion, all in one new file (`app/lib/widgets/motion.dart`) plus the theme. Every effect switches off when the device asks for reduced motion.
- **Page transitions:** every screen change fades in while rising 4% (300 ms in, 250 ms back), on all platforms. It is set in the theme, so `router.dart` is untouched.
- **Fade-ins (`FadeSlideIn`):** cards fade in and rise 16 px when they first appear, staggered by 30 ms, so a whole list is in place within 390 ms. Used on the dashboard tiles and job cards, the timeline entries, and Reconcile's hero, table and AI card.
- **Tilt (`TiltOnHover`):** jeweller dashboard tiles and job cards lean up to 3° towards the mouse (web and desktop) and shrink to 98% while pressed.
- **Success tick (`showSuccessTick`):** a gold ✓ pops in at the centre (330 ms), holds, then fades out (1.1 s in all). It shows after confirming an entry on the timeline and after proposing or confirming a settlement. It never blocks taps and is hidden from screen readers; the snackbar still says what happened.
- **The Reconcile gauge** already animates (P2.3d).
**Why:**
- **The brief:** motion under 400 ms; the "wow" on the jeweller side; karigar screens calm. So the karigar home has no fade-ins, tilt or tick (a test checks this). The karigar still gets the tick when confirming on a job's timeline, because that screen is shared with the jeweller.
- **Off with reduced motion:** each widget checks `MediaQuery.disableAnimationsOf`. Things then simply appear, and the tick isn't shown at all, because the snackbar already gives the same feedback.
- **The timeline's fade-ins are keyed by entry,** so a refresh after confirming doesn't replay them.
- **Rejected:** a looping shimmer on gold (it never ends, so it breaks the "under 400 ms" rule and `pumpAndSettle` in tests) and Hero animations between screens (they need matching tags on two routes; more moving parts than the demo needs).
**Files:**
- `app/lib/widgets/motion.dart` (new): `reduceMotion`, `FadeSlideIn`, `TiltOnHover` / `TiltOnHoverState`, `showSuccessTick` / `SuccessTick`
- `app/lib/core/theme.dart`: `FairGramPageTransitionsBuilder` and `pageTransitionsTheme` for every platform
- `app/lib/features/jobs/jeweller_home_screen.dart`: tiles and job cards wrapped in `FadeSlideIn` + `TiltOnHover`
- `app/lib/features/jobs/job_timeline_screen.dart`: entries in `FadeSlideIn`; `showSuccessTick` after confirm
- `app/lib/features/reconcile/reconcile_screen.dart`: hero, table and AI card in `FadeSlideIn`; `showSuccessTick` after propose and confirm
- `app/test/widgets/motion_test.dart` (new, 13 tests):
  - `FadeSlideIn`: whole list ≤ 400 ms; starts hidden and fully in after its time; a later item waits its turn; reduced motion is in on the first frame
  - `TiltOnHover`: leans towards the mouse and back; press shrinks and release restores; reduced motion has no tilt or press
  - tick: in within 400 ms then removes itself; never blocks taps; reduced motion shows nothing
  - page transitions: the builder is on every platform, under 400 ms; fades in and is done after 300 ms; reduced motion just appears
- `app/test/features/motion_screens_test.dart` (new, 4 tests): dashboard tiles and job cards fade and tilt; timeline entries fade in and confirm shows the tick, which then goes; reduced motion shows no tick but still shows "Confirmed."; the karigar home has none of it
- `docs/BUILD_LOG.md`: this entry
**How to check:** `flutter analyze`: "No issues found!". `flutter test`: "All tests passed!" (450 = 433 + 17 new). No existing test changed.
**To check (Hemesh):** no new strings.
**Learned:**
- **`PageTransitionsTheme`** in the theme decides how every `MaterialPage` animates, so the transition changes without touching the router.
- **`OverlayEntry`** draws something on top of the whole app (like the tick) without changing any screen's layout. The entry removes itself when its animation completes.
- **`Interval`** delays an animation's start inside a longer controller, which makes the stagger.
**Problems:** Two mistakes in the new tests:
- The confirm message is "Confirmed.".
- "Nothing still animating" also caught the test app's own startup animations, so that test checks the fade's opacity instead.

### 2026-12-11 23:04 · Hemesh · P2.3(f) · Calm karigar home
**What:** The karigar home uses the shared widgets, kept calm.
- **"Waiting for you" cards:** an `AppCard` with a gold border, the entry kind as a chip with an icon ("Gold issued"), the jeweller, the date and the big weight (unchanged).
- **Actions:** Confirm is the one gold button, full width. "Something's wrong" is a calm red-outlined button below it. Listen still shows above them when voice is on.
- **Section headings:** "Waiting for you" and "My jobs" show a small count badge.
- **"All caught up":** a quiet card with a green tick.
- **Job cards:** they use the shared `JobStatusChip` and an amber "Waiting (n)" chip; the whole card still opens the job.
**Why:**
- **The brief:** karigar screens stay calm, with one main action per card, 56 px targets, icons with labels and big numbers. So this screen has no gradient backdrop, no animation and no stepper; the "wow" stays on login, the dashboard and Reconcile.
- **"Waiting" is amber now, not red:** red means a problem (flagged); waiting is just a to-do.
- **Same pieces as the jeweller's screens,** so both sides of the ledger look like one app.
- **Rejected:** a progress bar on karigar job cards. It would need every job's entries loaded on the home screen, adding load time and visual noise for little gain; the timeline shows the full stepper.
**Files:**
- `app/lib/features/karigar/karigar_home_screen.dart`:
  - `_SectionHeader` gets a count badge
  - `_WaitingEntryCard` is now an `AppCard` with `StatusChip`, `GoldButton` and `SecondaryButton`
  - `_AllCaughtUpCard` and `_KarigarJobCard` are now `AppCard`s
  - the private `_JobStatusChip` and `_Chip` were removed (replaced by the shared chips)
- `app/test/features/karigar/karigar_home_redesign_test.dart` (new, 8 tests):
  - waiting card: gold border, info kind chip, one gold Confirm and a destructive flag button
  - Confirm is full width with the flag below
  - count badges are "1" and "1"
  - nothing waiting: "All caught up" and no badge
  - job card chips: shared status chip, amber waiting chip
  - nothing animating once loaded
  - kn/hi at 360 px: buttons ≥ 56 px, no overflow
- `docs/BUILD_LOG.md`: this entry
**How to check:** `flutter analyze`: "No issues found!". `flutter test`: "All tests passed!" (433 = 425 + 8 new). No existing test changed: the old tests find Confirm and the flag as `FilledButton` / `OutlinedButton`, which the shared buttons still are, and the status chips keep the same icons.
**To check (Hemesh):** no new strings.
**Learned:** `tester.hasRunningAnimations` is true while anything on screen is still animating. It's a simple way to test that a screen is "calm".
**Problems:** —

### 2026-12-11 22:54 · Hemesh · P2.3(e) · New job and return forms: sections, choice tiles, gold preview
**What:** Both forms are grouped into titled cards (`FormSection`).
- **New job:** "Job details" (karigar, code, description), "Gold and terms" (purity, wastage, due and occasion dates) and "Weight" (gold, stone, live preview).
- **Return:** the job card at the top, then "What is coming back" (Pieces / Scrap side by side, then purity) and "Weight" (gold, stone, note, live preview).
- **Choice tiles:** purity and Pieces/Scrap are now large tiles. Each is at least 56 px, and the chosen one has a gold border, a gold tint and a ✓.
- **Live preview:** a gold-tinted card with the fine gold in large gold text.
- **Submit:** "Create job & issue gold" and "Record return" are `GoldButton`s with the busy spinner.
**Why:**
- **The return form is used by karigars,** so its choices need 56 px targets with an icon and a word; the old `ChoiceChip`s were smaller.
- **Sections** make a long form easier to scan on a phone.
- **No new maths:** the preview still shows `formatMg(fineMg(...))` from the engine, now in `WeightPreviewCard` (shared, instead of a copy in each screen). Validation is unchanged.
- **Rejected:** a step-by-step wizard. It would add navigation inside a fixed route and more taps for the demo.
**Files:**
- `app/lib/widgets/form_parts.dart` (new): `FormSection`, `FieldLabel`, `ChoiceTiles<T>` (wrap or equal-width row, selected semantics), `WeightPreviewCard`
- `app/lib/features/issue/new_job_screen.dart`: three sections, `ChoiceTiles` for purity, `GoldButton`; private `_WeightPreviewCard` removed
- `app/lib/features/returns/return_screen.dart`: two sections, `ChoiceTiles` for kind and purity, job card on `AppCard`, `GoldButton`; private `_ReturnKindButton` and `_WeightPreviewCard` removed
- `app/lib/l10n/app_en.arb`, `app_kn.arb`, `app_hi.arb` and the generated `app_localizations*.dart`: 4 new strings
- `app/test/widgets/form_parts_test.dart` (new, 8 tests):
  - `ChoiceTiles`: tiles ≥ 56 px and a tap picks the value; ✓ on the chosen tile; screen readers hear "selected"; disabled ignores taps; equal width and height in a scrolling form with a wrapping Kannada label
  - `FormSection`: heading semantics and order
  - `WeightPreviewCard`: fine gold large and gold; no fine line until it can be worked out
- `app/test/features/forms_redesign_test.dart` (new, 8 tests):
  - new job: three sections in order with the right fields; typing 50 shows "Fine gold: 45.800 g" in Weight; gold submit button
  - return: sections; ✓ moves from Pieces to Scrap; gold submit button; karigar phone in en/kn/hi has Pieces and Scrap side by side, equal and ≥ 56 px
- `docs/BUILD_LOG.md`: this entry
**How to check:** `flutter analyze`: "No issues found!". `flutter test`: "All tests passed!" (425 = 409 + 16 new). No existing test changed.
**To check (Hemesh):** new Kannada strings:
- `formSectionJob` "Job details": ಕೆಲಸದ ವಿವರ
- `formSectionTerms` "Gold and terms": ಚಿನ್ನ ಮತ್ತು ಷರತ್ತುಗಳು
- `formSectionWeight` "Weight": ತೂಕ
- `formSectionReturnKind` "What is coming back": ಏನು ಹಿಂತಿರುಗುತ್ತಿದೆ

Hindi (best effort): काम का विवरण · सोना और शर्तें · वज़न · क्या वापस आ रहा है
**Learned:** A `Row` with `crossAxisAlignment: stretch` inside a scroll view has no height limit, so Flutter can't stretch its children ("forces an infinite height"). `IntrinsicHeight` measures the tallest tile first, then stretches the others to match. It works here because the tiles contain no `LayoutBuilder` (see P2.3c).
**Problems:**
- The Pieces/Scrap row first crashed with "BoxConstraints forces an infinite height" in every return test, and one full run hung on it. I stopped that run and fixed it with `IntrinsicHeight`.
- Three new tests had mistakes:
  - the preview text is "Weight: …", not "Entered: …"
  - the field label is "Gold weight (g)"
  - "selected" in screen-reader data is a `Tristate` from `dart:ui`, not a `bool`

### 2026-12-11 22:33 · Hemesh · P2.3(d) · Reconcile: hero result card, animated wastage gauge, "Nothing returned yet"
**What:** Reconcile opens with a hero result card.
- **The card:** a coloured band with the verdict (amber "Over the agreed wastage", green "Within agreed wastage", red "Check entries"), then the excess in the job's purity as the big number ("0.250 g", caption "Excess loss in 22K"), the one-line explanation, and a gauge. The gauge runs from no loss to twice the allowance, with the allowance marked in the middle: gold up to the mark, red past it. It grows in over 380 ms, or appears at once with reduced motion.
- **Below it:** the balance table, the AI explanation (now in a gold-edged card with a sparkle badge, so the AI's words look different from the ledger's numbers), "Help us settle" (outlined) and the settle options with a gold "Propose settlement". The settlement card uses the gold Confirm and red-outlined flag buttons.
- **New "Nothing returned yet" state:** until a return is agreed by both sides, Reconcile shows only a calm card with the agreed gold out ("Gold out: 50.000 g of 22K"). There is no verdict, gauge, table, AI text, dispute help or settle options. With nothing agreed at all, it shows the existing "No agreed entries yet".
**Why:**
- **"Nothing returned yet":** the demo showed 44.426 g "excess" before anything was returned. The maths is right under rule A, but it misleads judges and users. A settlement now needs an agreed return (`returnedFineMg > 0`) instead of any agreed weight.
- **How full the gauge is, is gold maths, so it lives in the weight engine.** The new `wastageGaugePermille(lossMg, allowanceMg)` returns 0–1000, with 500 at the allowance, rounded half up. A-214 gives 583. The screen only turns 583 into 0.583 to draw it.
- **The big number** is `formatMg(fineToGrossMg(excess, purity))`, the same value as before. It is drawn as a large "0.250" with a small " g".
- **The verdict sentence** ("Excess loss: 0.250 g (22K)") is now what screen readers hear for the big number, so it isn't shown twice on screen.
- **Rejected:** a round dial gauge. A straight bar with the allowance in the middle reads faster and fits a phone.
**Files:**
- `app/lib/core/weight_engine.dart`: `wastageGaugePermille`
- `app/test/weight_engine_test.dart`: 8 tests (A-214 → 583; equal → 500; within → 333; double or more → 1000; no or negative loss → 0; zero allowance; rounding half up; negative allowance refused)
- `app/lib/features/reconcile/reconcile_screen.dart`: `_ResultHero`, `_BigWeight`, `_WastageGauge` and `_GaugePainter`, `_NothingReturnedCard` (replacing `_VerdictBanner`); a gold-edged explanation card; `AppCard` for the table, settle form and settlement card; `GoldButton` / `SecondaryButton` for propose, help and confirm/flag; `_EntryStatusPill` now uses `StatusChip`. Settlement now needs an agreed return.
- `app/lib/l10n/app_en.arb`, `app_kn.arb`, `app_hi.arb` and the generated `app_localizations*.dart`: 8 new strings
- `app/test/features/reconcile/reconcile_redesign_test.dart` (new, 10 tests):
  - Nothing returned: issue only (gold out shown, nothing else); returns not yet agreed (plus the pending notice); in Kannada
  - hero: A-214 big "0.250" in 22K; gauge labels and 0.583; grows in and is done within 400 ms; reduced motion is instant; within allowance shows 0.000 and 0.333; "more returned" shows no number or gauge
  - Help is outlined and Propose is gold
- `app/test/features/reconcile/reconcile_screen_test.dart` and `app/test/features/k6_polish_test.dart`: **changed tests** (see Problems)
- `docs/BUILD_LOG.md`: this entry
**How to check:** `flutter analyze`: "No issues found!". `flutter test`: "All tests passed!" (409 = 391 + 18 new).
**To check (Hemesh):** new Kannada strings:
- `verdictOverAllowanceTitle` "Over the agreed wastage": ಒಪ್ಪಿದ ತ್ಯಾಜ್ಯ ಮಿತಿ ಮೀರಿದೆ
- `heroExcessCaption` "Excess loss in {purity}": {purity} ನಲ್ಲಿ ಹೆಚ್ಚುವರಿ ನಷ್ಟ
- `gaugeTitle` "Loss against allowance": ಮಿತಿಗೆ ಹೋಲಿಸಿದರೆ ನಷ್ಟ
- `gaugeLossValue` "Loss {weight}": ನಷ್ಟ {weight}
- `gaugeAllowanceValue` "Allowance {weight}": ಮಿತಿ {weight}
- `nothingReturnedTitle` "Nothing returned yet": ಇನ್ನೂ ಏನೂ ಹಿಂತಿರುಗಿಲ್ಲ
- `nothingReturnedSubtitle` "The result appears once a return is confirmed by both of you.": ಹಿಂತಿರುಗಿಸಿದ ಚಿನ್ನವನ್ನು ನೀವಿಬ್ಬರೂ ದೃಢೀಕರಿಸಿದ ನಂತರ ಫಲಿತಾಂಶ ಕಾಣಿಸುತ್ತದೆ.
- `nothingReturnedIssued` "Gold out: {weight} of {purity}": ಹೊರಗಿರುವ ಚಿನ್ನ: {purity} ನ {weight}

"Allowance" uses ಮಿತಿ, as in the existing "Agreed allowance" (ಒಪ್ಪಿದ ಮಿತಿ).

Hindi (best effort): तय छीजत से ज़्यादा · {purity} में अतिरिक्त नुकसान · छीजत की तुलना में नुकसान · नुकसान {weight} · छीजत {weight} · अभी कुछ वापस नहीं आया · वापसी की दोनों के पुष्टि करने के बाद नतीजा दिखेगा। · बाहर सोना: {purity} का {weight}
**Learned:** `TweenAnimationBuilder` animates a value from where it is to a new target whenever it builds. It suits a one-off gauge fill without writing an `AnimationController`. Giving it `Duration.zero` (reduced motion) jumps straight to the end.
**Problems:** Two kinds of existing test changed, both because the UI changed on purpose:
- **The verdict sentence is no longer visible text.** Three tests looked for "Excess loss: 0.250 g (22K)" on screen: `reconcile_screen_test.dart` ×2 (A-214 and 360 px) and the kn/hi locale loop in `k6_polish_test.dart`. They now check that this exact sentence is the screen-reader label of the big number, and that the visible "Over the agreed wastage" heading and "Excess loss in 22K" caption are shown. Same coverage, matched to the new layout.
- **The hero is taller than the old banner.** `k6_polish_test.dart` ("reconcile screen renders cleanly on 360 px", kn and hi) now scrolls to the balance table before checking it, as it already did for "Help us settle".

### 2026-12-11 22:18 · Hemesh · P2.3(c) · Job timeline: Overview and Timeline sections, stepper, who-confirmed entry cards
**What:** The job timeline is redesigned into two sections.
- **Overview:** the heading with the green "Record verified" badge on the same line (or the full red tamper banner below it), then the job card: description, status chip, the four-step `ProgressStepper` (Issued → Returned → Both confirmed → Settled, red ⚑ if something is flagged), karigar/jeweller, purity, wastage and due date.
- **Timeline:** entries as cards on a vertical rail whose dots are green / amber / red by status.
  - Each card shows its number, a kind chip with an icon, a status chip, who entered it and when, the weight (larger now), and any note or flag reason.
  - A new line at the bottom of each card says who has confirmed: "✓ Jeweller confirmed · ○ Karigar: not yet".
  - A card waiting for you gets a gold border, with Confirm as the gold button and "Something's wrong" as a red-outlined button (stacked on phones, side by side from 420 px).
- **Bottom bar:** Return (outlined) and Reconcile (gold).
**Why:**
- **Sections instead of tabs:** tabs would hide the entries behind a tap and only build the visible tab. Reconcile is already its own screen (fixed route), so it stays the gold button in the bottom bar instead of becoming a tab.
- **The stepper's stage** comes from `jobStageOf` on the job's status and the entries' statuses (P2.2), so no maths in the screen.
- **"Who confirmed" is always visible** because product rule 3 (an entry counts only when both confirm) is the heart of FairGram. Judges should see both sides on every entry.
- **One main action per card** for karigar screens: Confirm is gold, the flag is secondary.
- **Phone height:** the "verified" badge moved onto the heading's line and the details text is a little smaller, so the overview takes less of a phone screen.
**Files:**
- `app/lib/features/jobs/job_timeline_screen.dart`: `_SectionTitle`, `_JobHeaderCard` (now `AppCard` + `JobStatusChip` + `ProgressStepper`), `_TimelineRail`, `_TimelineEntryCard` (now `AppCard`), `_WhoConfirmed` / `_PartyConfirmation`, `_EntryActions` (Confirm / flag, stacked or side by side), `_EntryStatusBadge` now returns a `StatusChip`, bottom bar on `SecondaryButton` / `GoldButton`; `_JobStatusBadge` and `_PillBadge` removed
- `app/lib/widgets/app_buttons.dart`: `dense: true` on both buttons (16 pt text, tighter padding, still ≥ 56 px) for two buttons side by side on a phone
- `app/lib/l10n/app_en.arb`, `app_kn.arb`, `app_hi.arb` and the generated `app_localizations*.dart`: 5 new strings
- `app/test/features/jobs/job_timeline_redesign_test.dart` (new, 11 tests):
  - sections; stepper at Issued for a new A-214; stepper at Both confirmed after the returns; a flag marks the stepper for attention
  - who-confirmed line before and after the karigar confirms, and in Kannada
  - waiting card: gold border, gold Confirm, red-outlined flag; a card not waiting for me has neither
  - phone: Confirm above the flag button, both ≥ 56 px; wide: side by side
  - bottom bar: Return outlined, Reconcile gold
- `app/test/widgets/app_buttons_test.dart`: dense buttons side by side at 344 px stay ≥ 56 px
- `app/test/features/jobs/job_timeline_screen_test.dart`: **one test changed** (see Problems)
- `docs/BUILD_LOG.md`: this entry
**How to check:** `flutter analyze`: "No issues found!". `flutter test`: "All tests passed!" (391 = 379 + 12 new).
**To check (Hemesh):** new Kannada strings:
- `timelineOverviewTitle` "Overview": ಅವಲೋಕನ
- `timelineEntriesTitle` "Timeline": ನಮೂದುಗಳ ಕ್ರಮ
- `partyJeweller` "Jeweller": ಜ್ಯುವೆಲರ್
- `partyConfirmed` "{party} confirmed": {party} ದೃಢೀಕರಿಸಿದ್ದಾರೆ
- `partyNotYet` "{party}: not yet": {party}: ಇನ್ನೂ ಇಲ್ಲ

The karigar's name in that line reuses the existing `karigarLabel` (ಕಾರಿಗರ್).

Hindi (best effort): सारांश · समयरेखा · ज्वैलर · {party} ने पुष्टि की · {party}: अभी नहीं
**Learned:**
- `IntrinsicHeight` asks its children how tall they would like to be before laying them out, and `LayoutBuilder` can't answer that (it only decides once it knows its width). So the timeline rail is drawn with a `Stack` instead: the card sets the height, and the line and dot are `Positioned` beside it.
- `Semantics(header: true)` tells screen readers a text is a heading, so they can jump between sections.
**Problems:**
- The first rail used `IntrinsicHeight` and crashed with "LayoutBuilder does not support returning intrinsic dimensions"; switched to a `Stack`.
- **Changed test:** `job_timeline_screen_test.dart`, "renders cleanly on a 360 px wide screen". On a 360 × 640 phone with the tamper banner, the new Overview section fills the first screen, so entry #1 is below the fold and not built until scrolled to. This is an intended layout change: the test now scrolls to "Entry #1" before checking it, and still checks the entry renders without errors.
- Joining purity and wastage on one line broke the test that expects "22K (916)" in the header; reverted to separate items instead of changing that test.

### 2026-12-11 21:49 · Hemesh · P2.3(b) · Jeweller home as a dashboard
**What:** The jeweller home is now a dashboard.
- **Three stat tiles:** "Gold out with karigars" (fine gold still out on unsettled jobs, agreed entries only), "Open jobs" (jobs not settled) and "Entries flagged" (red when above 0).
- **"Jobs" list:** each card has the code and description, chips (status, "Waiting (n)" in amber, "Flagged" in red), a slim four-part progress bar with "Step n of 4 · <stage>", then the karigar and due date.
- **Layout:** on a phone, gold out spans the full width and the two counts share a row below; from 600 px all three sit in one row.
**Why:**
- **The gold-out number is gold maths, so it lives in the weight engine.** The new `goldOutMg` adds up issued minus returned fine gold, per job and never below 0. It is tested with A-214: 45800 with only the issue agreed, 1603 after both returns. The screen passes it each job's `JobBalance` from `LedgerRepository.balance`, which already counts only agreed entries, and shows the result with `formatMg`.
- **Settled jobs are left out of the total:** their remaining loss is settled, not "out".
- **The counts are plain counting** of what the repositories return, not weights.
- **Kannada at 360 px:** the long labels wrapped and pushed the first job card below the fold, and the K6 phone test caught it. The two small phone tiles now drop their icons to give the labels room, and a new test checks that the first card starts on screen in en/kn/hi.
- **"Step n of 4 · Settled"** replaces showing the stage name alone under the bar, which repeated the status chip word for word.
- **Rejected:** a new repository method for dashboard totals; it would change the app contract. The screen loads `myJobs`, then each job's `timeline` and `balance` in parallel.
**Files:**
- `app/lib/core/weight_engine.dart`: `goldOutMg`
- `app/test/weight_engine_test.dart`: 6 tests for `goldOutMg` with A-214 numbers (issue only, after returns, two jobs added, more back than out counts 0, none, negatives refused)
- `app/lib/features/jobs/jeweller_home_screen.dart`: loads the dashboard; `_StatTiles` (phone and wide layouts); `_JobCard` rebuilt on `AppCard`, `JobStatusChip`, `StatusChip` and compact `ProgressStepper`. The private `_StatusBadge` and `_Badge` were removed.
- `app/lib/widgets/progress_stepper.dart`: `compact: true` draws a slim 4-segment bar with no labels; screen readers hear the same sentence
- `app/lib/l10n/app_en.arb`, `app_kn.arb`, `app_hi.arb` and the generated `app_localizations*.dart`: 7 new strings
- `app/test/features/jobs/jeweller_dashboard_test.dart` (new, 12 tests):
  - tiles along A-214's life: 0.000 g / 1 / 0 new; 45.800 g after the issue is agreed; 1.603 g with "Step 3 of 4 · Both confirmed" after returns; 0.000 g / 0 open after settling
  - the waiting chip (amber); a flag gives a red count and a red "Flagged" chip; no flags is not red
  - a failing balance shows the error view
  - wide: three tiles in one row; phone en/kn/hi: gold on top, counts side by side, first card on screen
- `app/test/widgets/progress_stepper_test.dart`: 1 new test for the compact bar
- `docs/BUILD_LOG.md`: this entry
**How to check:** `flutter analyze`: "No issues found!". `flutter test`: "All tests passed!" (379 = 360 + 19 new). No existing test changed. The old home tests still pass: they find "A-214", "Open", "Returned", "Settled", "Waiting (1)" and the due date as before.
**To check (Hemesh):** new Kannada strings:
- `dashboardGoldOut` "Gold out with karigars": ಕಾರಿಗರ ಬಳಿ ಇರುವ ಚಿನ್ನ
- `dashboardGoldOutCaption` "fine gold, agreed entries": ಶುದ್ಧ ಚಿನ್ನ, ಒಪ್ಪಿದ ನಮೂದುಗಳು
- `dashboardOpenJobs` "Open jobs": ತೆರೆದ ಕೆಲಸಗಳು
- `dashboardFlagged` "Entries flagged": ತಪ್ಪು ಎಂದು ಗುರುತಿಸಿದ ನಮೂದುಗಳು
- `dashboardFlaggedChip` "Flagged": ತಪ್ಪು ಗುರುತಿಸಲಾಗಿದೆ
- `dashboardJobsTitle` "Jobs": ಕೆಲಸಗಳು
- `jobStageStep` "Step {step} of 4 · {stage}": ಹಂತ {step}/4 · {stage}

Hindi (best effort): कारीगरों के पास सोना · शुद्ध सोना, सहमत प्रविष्टियाँ · खुले काम · गलत बताई गई प्रविष्टियाँ · गलत बताया · काम · चरण {step}/4 · {stage}
**Learned:** `IntrinsicHeight` around a `Row` makes all tiles in the row as tall as the tallest one, so the tiles line up even when one label wraps. A `LayoutBuilder` gives the width the widget actually has, so the layout can switch at 600 px.
**Problems:**
- Two existing tests failed after the redesign:
  - "Settled" appeared twice, once in the chip and once in the stage line. Fixed in the UI with "Step 4 of 4 · Settled"; the test is unchanged.
  - In Kannada at 360 px with 115% text, the first job card was off screen. Fixed in the UI by dropping icons from the small phone tiles; the test is unchanged.
- The new test first used Riverpod's `Override` type, which this Riverpod version doesn't export from `flutter_riverpod.dart`. The helper now takes an optional ledger instead.

### 2026-12-11 21:32 · Hemesh · P2.3(a) · Login hero: gold backdrop, FairGram mark, entrance motion
**What:** The login screen is redesigned.
- **Backdrop:** a layered gold light (a soft glow from the top and a fainter one from the bottom corner, over the page colour).
- **Hero:** the new FairGram mark (a gold coin with a balance scale) with a halo, the name in large bold type, and the tagline.
- **The buttons:** one card holds the two demo buttons, now big `GoldButton`s. Switch role appears in that card only while someone is signed in. Reset demo sits below the card, and the theme switch stays at the top right.
- **Motion:** on opening, the mark grows slightly into place and the card rises and fades in (380 ms, one after the other). With the device's "reduce motion" setting on, everything just appears.
**Why:** The login screen is the first thing judges see, so the "wow" goes here (karigar screens stay calm).
- **The mark is drawn in code** (`CustomPainter`), so it's sharp at any size, takes its gold from the theme (right in light and dark), and needs no image file or download. It's marked as decoration, so screen readers skip it; the name is written next to it.
- **Only an entrance animation:** the brief asks for short motion (< 400 ms), and a looping shimmer would also never let tests "settle".
- **The backdrop is built from the theme's gold with transparency**, so one design works on cream and on charcoal.
- **The demo buttons stay obvious:** on a 360 × 640 phone both are fully on screen without scrolling (tested).
- **Switch role:** its 14 px gap is added only when it shows, so the card has no empty space when nobody is signed in.
**Files:**
- `app/lib/widgets/fairgram_mark.dart` (new): `FairGramMark`, the coin-and-balance logo
- `app/lib/features/login/login_screen.dart`: `_GoldBackdrop`, `_GlowingMark`, the card of `GoldButton`s, and the 380 ms entrance (`AnimationController` with staggered `Interval`s), skipped when `MediaQuery.disableAnimationsOf` is true
- `app/test/login_hero_test.dart` (new, 13 tests): mark, name and tagline; screen readers skip the mark but read "FairGram"; on a phone both demo buttons are GoldButtons, ≥ 56 px and fully on screen; the entrance starts faded and is complete with no animation running after 400 ms; reduced motion shows everything on the first frame; no Switch role when signed out; renders on a phone in light and dark × en/kn/hi; the mark draws at 24, 104 and 240 px
- `docs/BUILD_LOG.md`: this entry
**How to check:** `flutter analyze`: "No issues found!". `flutter test`: "All tests passed!" (360 = 347 + 13 new). No existing test changed: the login tests find the buttons by their text and `FilledButton`, which `GoldButton` still is.
**To check (Hemesh):** no new strings.
**Learned:**
- **`AnimationController`** runs from 0 to 1 over a set time. An **`Interval(start, end)`** curve makes one part move only during a slice of that time, which is how the mark arrives before the card ("staggered" animation).
- **`MediaQuery.disableAnimationsOf(context)`** is true when the phone or browser asks for reduced motion.
- **`CustomPainter`** draws shapes directly onto a canvas.
**Problems:** The first version added Switch role's top gap even when the button was empty. It now checks for a signed-in person before adding both the gap and the button.

### 2026-12-11 21:25 · Hemesh · P2.2 · Shared widgets: AppCard, StatusChip, StatTile, ProgressStepper, GoldButton, SecondaryButton
**What:** Six shared widgets in `app/lib/widgets/`, built on the P2.1 theme, so the screens in P2.3 share one look. No screen uses them yet; P2.3 applies them screen by screen.
- **AppCard:** a card with a thin border; optionally the whole card is one tap target; optionally highlighted in gold.
- **StatusChip:** a word plus an icon in green / amber / red / gold. `JobStatusChip` shows Open / Returned / Settled.
- **StatTile:** one big number with its label, an optional icon and a caption.
- **ProgressStepper:** Issued → Returned → Both confirmed → Settled, with a red ⚑ on the current stage when an entry is flagged.
- **GoldButton:** the main action. Gold gradient, icon plus label, at least 56 px, a busy spinner.
- **SecondaryButton:** outlined and calm, or red with `destructive`.
**Why:**
- **The stepper's stage:** it comes from `jobStageOf(jobStatus, entryStatuses)`, using only what the repositories already give: the job's status and each entry's status. A job is "Both confirmed" when a return is agreed and no entry is waiting or flagged. No weights or money, so nothing was added to `weight_engine.dart`.
- **StatTile never calculates:** it shows the text it's given. Screens pass `formatMg(...)` or a count from a repository.
- **GoldButton keeps Flutter's FilledButton underneath**, with the gradient painted by `backgroundBuilder`. So focus, keyboard, screen readers and existing tests that look for a FilledButton keep working. Rejected: a hand-made button from `InkWell`.
- **Colour is never alone:** every chip has a word and an icon. The stepper ticks done stages, numbers the others, and reads as one sentence to screen readers ("Issued, done. Returned, now. Both confirmed. Settled.").
**Files:**
- `app/lib/widgets/app_card.dart`, `status_chip.dart` (`StatusChip`, `StatusKind`, `JobStatusChip`), `stat_tile.dart`, `progress_stepper.dart` (`JobStage`, `jobStageOf`, `jobStageLabel`, `ProgressStepper`), `app_buttons.dart` (`GoldButton`, `SecondaryButton`): new
- `app/lib/l10n/app_en.arb`, `app_kn.arb`, `app_hi.arb` and the generated `app_localizations*.dart`: 7 new strings
- `app/test/helpers/pump_widget.dart` (new): shows one widget with the app's theme, strings and language
- `app/test/widgets/app_card_test.dart` (4 tests): border from the theme; not tappable without `onTap`; the whole card taps; the gold highlight
- `app/test/widgets/status_chip_test.dart`: agreed / pending / flagged each in light and dark (colour, word, icon); a custom icon; a long Kannada label wraps without overflow; `JobStatusChip` for all three statuses
- `app/test/widgets/stat_tile_test.dart` (5 tests): A-214's 45.800 g from `formatMg` shown large with tabular digits; screen readers hear "Open jobs, 3, this month"; flagged tone is red; a long value shrinks to fit; tappable
- `app/test/widgets/app_buttons_test.dart` (6 tests): GoldButton icon, label, ≥ 56 px and tap; busy shows a spinner and ignores taps; null disables it; the label keeps 4.5:1 contrast on both ends of the gradient in both themes. SecondaryButton is outlined, ≥ 56 px and taps; destructive is red
- `app/test/widgets/progress_stepper_test.dart` (11 tests): `jobStageOf` for every case, plus A-214 walked through the fake data from issue to settled (returns not agreed → Issued; scrap still waiting → Returned; all agreed → Both confirmed; settlement agreed → Settled). The stepper shows the stages in order; done stages are ticked; settled ticks all four; a flag marks the current stage; the spoken sentence; fits 344 px in kn and hi
- `docs/BUILD_LOG.md`: this entry
**How to check:** `flutter analyze`: "No issues found!". `flutter test`: "All tests passed!" (347 = 309 + 38 new). No existing test changed.
**To check (Hemesh):** new Kannada strings:
- `stepIssued` "Issued": ನೀಡಲಾಗಿದೆ
- `stepReturned` "Returned": ಹಿಂತಿರುಗಿದೆ
- `stepBothConfirmed` "Both confirmed": ಇಬ್ಬರೂ ದೃಢೀಕರಿಸಿದ್ದಾರೆ
- `stepSettled` "Settled": ಇತ್ಯರ್ಥವಾಗಿದೆ
- `stepDone` "done" (screen readers only): ಮುಗಿದಿದೆ
- `stepNow` "now" (screen readers only): ಈಗ
- `stepNeedsAttention` "needs attention" (screen readers only): ಗಮನ ಬೇಕು

Hindi (best effort): जारी किया · वापस मिला · दोनों ने पुष्टि की · निपटान हुआ · पूरा · अभी · ध्यान दें
**Learned:** `Semantics(label: …, excludeSemantics: true)` replaces what a screen reader says for a group of widgets with one clear sentence. A button's `backgroundBuilder` can paint a gradient behind a normal Material button without rebuilding the button.
**Problems:**
- 4 new tests failed at first, all mistakes in the tests:
  - The test helper registered Flutter's Cupertino strings, which have no kn/hi; it now uses the same list as `main.dart`.
  - A tap landed in the card's rounded corner.
  - `pumpAndSettle` waited forever for a spinning spinner; the helper got a `settle: false` option.
- `dart format test/widgets` re-wrapped `settlement_labels_test.dart` (put back from the last commit).

### 2026-12-11 21:17 · Hemesh · P2.1 · Design system: dark and light themes, status colours, bundled fonts, theme switch
**What:** The app has two looks.
- **Dark:** near-black charcoal surfaces, warm-white text, gold accent, thin subtle borders.
- **Light:** cream page, white cards, the same gold in a deeper shade.
- **Choosing one:** it follows the device; a sun/moon button switches it for the session.
- **Status colours:** agreed = green, pending = amber, flagged = red, in both themes, always with the existing word labels.
- **Fonts:** Inter for Latin letters and digits, with Noto Sans Kannada and Noto Sans Devanagari for kn and hi, bundled with the app. Digits are tabular, so weights line up.
**Why:**
- **Status colours in one place:** the timeline and Reconcile hard-coded light greens and oranges, which would glow on a dark background. They now read `StatusColors.of(context)`, a theme extension with a light and a dark set.
- **Bundled fonts:** without them, Kannada and Hindi depend on whatever fonts the phone or browser has, and look different everywhere.
- **Variable fonts:** `github.com/google/fonts` (the source Hemesh approved) only has *variable* versions of these three families, one file per family holding every weight. A throwaway test confirmed that Flutter 3.50 sets a variable font's weight from `fontWeight`: w700 measured exactly the same width as forcing the weight axis to 700. So the 3 variable files are used instead of 9 static ones (2.1 MB in total), each with its OFL licence.
- **Contrast is tested, not eyeballed:** `test/core/theme_test.dart` computes the WCAG ratio for every text colour on every surface (≥ 4.5:1) and for outlines (≥ 3:1). It caught three colours just under the line (light gold text on the darker cream panels, and both themes' outlines); they were darkened or lightened until they passed.
- **Where the theme switch sits:** an icon button with its label as a tooltip in every app bar and on the login screen. On phones the home screens put it in the ⋮ menu with its label, next to Switch role and Log out.
- **Rejected:** floating snackbars. They covered the Confirm button at the bottom of Reconcile (a test caught it), so snackbars stay Flutter's default.
- **The choice isn't saved between visits:** that would need a new package (`shared_preferences`).
**Files:**
- `app/assets/fonts/Inter.ttf`, `NotoSansKannada.ttf`, `NotoSansDevanagari.ttf` and their `*-OFL.txt` licences (new): downloaded from `github.com/google/fonts` (`ofl/inter`, `ofl/notosanskannada`, `ofl/notosansdevanagari`)
- `app/pubspec.yaml`: a `fonts:` section for the three families (assets only, no new package)
- `app/lib/core/theme.dart`: `lightColors` / `darkColors`, `StatusColors` (agreed / pending / flagged, each with foreground, container and onContainer), `buildAppTheme()` (light) and the new `buildDarkTheme()`; fonts and tabular digits on every text style; cards with thin borders, flat app bars, dialogs, menus and input fields to match; the large karigar text sizes kept
- `app/lib/widgets/theme_toggle.dart` (new): `themeModeProvider` (starts at "follow the device"), `ThemeToggleButton` (56 px, tooltip), `themeToggleLabel`, `themeToggleIcon`
- `app/lib/main.dart`: `darkTheme` and `themeMode` on `MaterialApp`
- `app/lib/features/login/home_account_actions.dart`: the theme switch inline on wide screens and in the ⋮ menu on phones
- `app/lib/features/login/login_screen.dart`: the theme switch at the top right
- `app/lib/features/issue/new_job_screen.dart`, `jobs/job_timeline_screen.dart`, `reconcile/reconcile_screen.dart`, `returns/return_screen.dart`: the theme switch in the app bar; timeline and Reconcile use `StatusColors` instead of fixed colours
- `app/lib/l10n/app_en.arb`, `app_kn.arb`, `app_hi.arb` and the generated `app_localizations*.dart`: 2 new strings
- `app/test/core/theme_test.dart` (new, 15 tests): contrast for both themes, fonts and tabular digits, karigar sizes kept, status colours different, `StatusColors.of`
- `app/test/widgets/theme_toggle_test.dart` (new, 9 tests): starts at system; toggling picks the opposite; a light or dark device gets the matching theme; on login, moon → dark → sun → light, 56 px with tooltip; on a dark device the first tap gives light; the choice stays across screens; the toggle is in both homes' and the timeline's app bars; the phone ⋮ menu has "Dark theme" and it works
- `docs/BUILD_LOG.md`: this entry
**How to check:** `flutter analyze`: "No issues found!". `flutter test`: "All tests passed!" (309 = 285 + 24 new). No existing test needed changing.
**To check (Hemesh):** new Kannada strings:
- `themeUseDark` "Dark theme": ಗಾಢ ಥೀಮ್
- `themeUseLight` "Light theme": ತಿಳಿ ಥೀಮ್

Hindi (best effort): डार्क थीम · लाइट थीम
**Learned:**
- **Theme extension:** a `ThemeExtension` adds your own colours to Flutter's theme, so they switch with light/dark like the built-in ones.
- **`ThemeMode.system`:** follows the phone's or browser's dark-mode setting.
- **Variable font:** one file holds every weight, and Flutter picks the weight from `fontWeight`.
- **`fontFamilyFallback`:** lists fonts to try for letters the main font doesn't have (Inter has no Kannada, so Noto Sans Kannada draws those).
- **WCAG contrast ratio:** (lighter + 0.05) / (darker + 0.05) of the two colours' luminance. AA needs 4.5 for text and 3 for outlines.
**Problems:**
- The first contrast run failed on 3 colours (fixed, see Why).
- A floating snackbar covered a button in a Reconcile test (reverted to the default).
- The four app-bar edits first lost a bracket (caught by `flutter analyze`, fixed).
- `jeweller_home_screen_test.dart` is listed by `git status` for line endings only (`git diff` shows nothing), so it's left out of the commit.

### 2026-12-11 18:01 · Hemesh · P1.3 · Screen language follows the logged-in profile
**What:** After login, every screen is in the logged-in person's own language (`Profile.language`): the demo karigar sees Kannada even on an English phone. Before login, and after Log out, the device's language is used (English if the device's language isn't en/kn/hi). Switch role changes the language with the person.
**Why:**
- **Why it matters:** a karigar's phone is often set to English while he reads Kannada. The AI text already followed the profile (H4.5); the buttons and labels didn't.
- **How it works:** `appLocaleFor(profile)` picks the language, and `FairGramApp` passes it to `MaterialApp.router(locale: …)`. Every log in, log out and Switch role ends with a screen change, so the app listens to the router and checks the profile on each change. It switches just after the frame, and only when the language really changes.
- **No contract change:** `AuthRepository` has no "login changed" event, and adding one would change the app contract. Rejected: rebuilding the whole app straight from the router's notice. Tried first, it failed with "setState() called during build", because the router announces the first screen while Flutter is still building.
**Files:**
- `app/lib/main.dart`: `appLocaleFor`, and `FairGramApp` is now stateful and follows the router to update `locale`
- `app/test/app_locale_test.dart` (new, 8 tests): `appLocaleFor` for nobody / en / kn / hi / an unknown language; before login the device's Hindi is used; an unknown device language falls back to English; the karigar on an English phone sees Kannada, and Switch role to the jeweller goes back to English; Log out returns to the device's language; the profile's language wins over the device's
- `app/test/helpers/profile_language.dart` (new): `speakDeviceLanguage(store)` gives both demo profiles the test device's language
- **Changed tests:** `app_test.dart`, `login_screen_test.dart`, `home_account_actions_test.dart`, and in `app/test/features/` `issue/new_job_screen_test.dart`, `jobs/job_timeline_screen_test.dart`, `k6_polish_test.dart`, `karigar/karigar_home_screen_test.dart`, `reconcile/reconcile_screen_test.dart`, `returns/return_screen_test.dart`, `settlement_labels_screens_test.dart`. After this change, 48 screen tests failed. They check English text while signed in as the Kannada karigar, or they check Kannada/Hindi by setting the *device* language, which no longer decides after login. Each setup now calls `speakDeviceLanguage`, so the language a test checks is the one the app shows. No assertion was removed or loosened. The Listen test now gives the karigar's profile Kannada while the screen is English, so it proves `readAloud` gets the *profile's* language, which is stronger than before.
- `docs/BUILD_LOG.md`: this entry
**How to check:** `flutter analyze`: "No issues found!". `flutter test`: "All tests passed!" (285 = 277 + 8 new).
**To check (Hemesh):** no new strings in this step. In Chrome (English browser), log in as the karigar: the whole karigar home should be in Kannada.
**Learned:** `MaterialApp(locale: …)` forces a language; `null` means "use the device's". A widget can listen to any `ChangeNotifier` (here the router's `routerDelegate`). If a notice can arrive *during* a build, `addPostFrameCallback` waits until the frame is drawn before calling `setState`.
**Problems:**
- "setState() during build" on the first try (see Why).
- My first round of test fixes ran `dart format test`, which re-wrapped many test files this step doesn't otherwise change. All test files were put back from the last commit and only the setup lines re-applied, so each test file's diff is a few lines.
- The helper first read `platformDispatcher.locale`, but the tests set `localesTestValue` (the list), so the kn/hi tests stayed English. It now reads `locales.first`.
- `git status` still lists `new_job_screen.dart`, `return_screen.dart` and `jeweller_home_screen_test.dart` for line endings only (`git diff` shows nothing), so they're left out of the commit.

### 2026-12-11 17:42 · Hemesh · P1.2 · Translated settlement labels, Reset demo text, Switch role on both homes
**What:**
- **Settlement labels:** settlement choices are now always shown as translated labels. The timeline and the karigar's waiting cards used to show the raw note, such as `karigarReturnsGold: by Friday`. The dispute agent's three fixed options are translated too.
- **Reset demo:** the button now says "Reset demo" (it said "Try again"). Its dialog has a title, says what a reset does, and offers Cancel / Reset. Success shows a tick with "Demo reset. A fresh A-214 is ready.".
- **Switch role:** both home screens' app bars have Switch role next to Log out.
**Why:**
- **One place for the labels:** a settlement's choice is saved at the start of its note (`deductFromLabour: …`), because a ledger entry has no column for it. Only Reconcile translated it back, in private helpers. Those helpers moved to `app/lib/widgets/settlement_labels.dart`, and every screen showing a note now uses `entryNoteText`, which only touches settlement entries.
- **The ⋮ menu on phones:** Switch role and Log out with their labels don't fit beside the title at 360 px in Hindi (the 360 px tests caught the overflow). So below 600 px wide they go into a ⋮ menu where each row still has an icon and a label and is 56 px tall. Wide screens show both buttons inline.
- **Rejected:** icon-only buttons, because karigar screens need labels; and shortening the title.
- **Dispute options:** the Lyzr agent must answer with one of three fixed English phrases (`SETTLE_OPTIONS`), so those map exactly to the existing labels. Any other text, such as the fake's sample options, is shown as written.
**Files:**
- `app/lib/widgets/settlement_labels.dart` (new): `settlementChoiceLabel`, `settlementNoteText`, `entryNoteText`, `disputeOptionLabel`
- `app/lib/features/reconcile/reconcile_screen.dart`: uses the shared helpers (its private copies removed) and translates dispute options
- `app/lib/features/jobs/job_timeline_screen.dart`, `app/lib/features/karigar/karigar_home_screen.dart`: entry notes go through `entryNoteText`; the karigar home app bar uses `HomeAccountActions`
- `app/lib/features/jobs/jeweller_home_screen.dart`: app bar uses `HomeAccountActions`
- `app/lib/features/login/home_account_actions.dart` (new): `HomeAccountActions` (inline or ⋮ menu) and `logOutToLogin`; both homes' own `_logOut` were removed
- `app/lib/features/login/switch_role_button.dart`: the switching moved into `switchToOtherRole`, shared by the login button and the app bar; the login button itself looks the same
- `app/lib/features/login/reset_demo_button.dart`: the new strings
- `app/lib/l10n/app_en.arb`, `app_kn.arb`, `app_hi.arb` and the generated `app_localizations*.dart`: 7 new strings
- `app/test/widgets/settlement_labels_test.dart` (new, 6 tests): every choice has its own label, never its raw name (en and kn); a bare name, a name with detail, and other notes; only settlement notes are translated; dispute options mapped, unknown text kept
- `app/test/features/settlement_labels_screens_test.dart` (new, 2 tests): the timeline and the karigar's waiting card show "Karigar returns extra gold: by Friday", and no "karigarReturnsGold" anywhere
- `app/test/home_account_actions_test.dart` (new, 6 tests): at 800 px, Switch role from the jeweller home opens the karigar home and back, and both buttons are ≥ 56 px; at 360 px the ⋮ menu has both actions with icons and labels and no overflow, and Switch role and Log out from it work
- `app/test/reset_demo_button_test.dart`: one new test (the button says "Reset demo", not "Try again"; the dialog has a title, a body, Cancel and Reset). **Changed tests:** three now tap "Reset" instead of "Confirm", and the failure test expects "Could not reset the demo: Only the demo accounts can reset the demo.", because the dialog button and the message intentionally changed. The success test also checks the new message.
- `docs/BUILD_LOG.md`: this entry
**How to check:** `flutter analyze`: "No issues found!". `flutter test`: "All tests passed!" (277 = 262 + 15 new).
**To check (Hemesh):** new Kannada strings:
- `resetDemoButton` "Reset demo": ಡೆಮೊ ಮರುಹೊಂದಿಸಿ
- `resetDemoDialogTitle` "Reset the demo?": ಡೆಮೊ ಮರುಹೊಂದಿಸಬೇಕೆ?
- `resetDemoDialogBody` "The demo jobs are hidden and a fresh A-214 starts, waiting for the karigar. Nothing is deleted from the ledger.": ಡೆಮೊ ಕೆಲಸಗಳನ್ನು ಮರೆಮಾಡಲಾಗುತ್ತದೆ ಮತ್ತು ಕಾರಿಗರ್‌ಗಾಗಿ ಕಾಯುವ ಹೊಸ A-214 ಆರಂಭವಾಗುತ್ತದೆ. ಲೆಡ್ಜರ್‌ನಿಂದ ಏನನ್ನೂ ಅಳಿಸುವುದಿಲ್ಲ.
- `resetDemoConfirm` "Reset": ಮರುಹೊಂದಿಸಿ
- `resetDemoDone` "Demo reset. A fresh A-214 is ready.": ಡೆಮೊ ಮರುಹೊಂದಿಸಲಾಗಿದೆ. ಹೊಸ A-214 ಸಿದ್ಧವಾಗಿದೆ.
- `resetDemoFailed` "Could not reset the demo: {reason}": ಡೆಮೊ ಮರುಹೊಂದಿಸಲು ಆಗಲಿಲ್ಲ: {reason}
- `switchRoleButton` "Switch role": ಪಾತ್ರ ಬದಲಿಸಿ

Hindi (best effort): डेमो रीसेट करें · डेमो रीसेट करें? · डेमो काम छिप जाते हैं और कारीगर की पुष्टि के लिए नया A-214 शुरू होता है। बही से कुछ भी मिटाया नहीं जाता। · रीसेट करें · डेमो रीसेट हो गया। नया A-214 तैयार है। · डेमो रीसेट नहीं हो सका: {reason} · भूमिका बदलें
**Learned:** `MediaQuery.sizeOf(context).width` gives the screen width, so one widget can choose a different layout for phones and laptops. A `PopupMenuButton` is the ⋮ menu: `itemBuilder` lists its rows and `onSelected` gets the chosen value.
**Problems:**
- 8 tests failed at first: the 360 px tests found the app-bar overflow (fixed with the ⋮ menu), and the Reset demo tests still used the old labels (updated as described above).
- `dart format lib/features` also re-wrapped three files this step doesn't touch. Those were put back from the last commit, so their content is unchanged. `git status` may still list `new_job_screen.dart` and `return_screen.dart` because of line endings only (`git diff` shows nothing), so they're left out of the commit.
- **Generated l10n files:** the P1.1 commit holds the form `flutter run` writes (`flutter_localizations` imports). This step keeps the generator's output as it is instead of patching the imports back, so `flutter run` no longer leaves a change behind.

### 2026-12-11 16:58 · Hemesh · P1.1 · The karigar sees all his jobs and can open any of them
**What:** The karigar home now has two sections. **Waiting for you** keeps the big entry cards, and tapping a card (anywhere but its buttons) opens that entry's job. **My jobs** lists every job he has, each with its code, description, jeweller, a status chip (Open / Returned / Settled, each with an icon) and a "Waiting (n)" chip when entries wait for him. Tapping a job opens its timeline, which already shows Return and Reconcile to both roles, so he reaches Reconcile the same way the jeweller does.
**Why:** Product rule 4 ("the karigar sees his full account"). Before this he could only see entries waiting for him, so after confirming everything he had no way back to a job or its reconciliation (noted in H4.5).
- **One load, one error:** both lists load at the same time with Dart's record `.wait`. If either fails, the screen shows one error with Try again, instead of half a screen.
- **"All caught up" is now a small card** under Waiting for you, not a full-page message, so My jobs stays visible beneath it.
- **The list comes back fresh** when he returns from a job, because he may have confirmed or settled something there.
- **No timeline change was needed:** `job_timeline_screen.dart` shows Return and Reconcile without checking the role.
- **Rejected:** a separate "My jobs" screen, because it would need a new route and `router.dart` is frozen.
- **Status chips are private to this screen for now:** they will move to the shared `StatusChip` in P2.2.
- **No new derived value, so no weight-engine change:** status and waiting count come from `myJobs()`.
**Files:**
- `app/lib/features/karigar/karigar_home_screen.dart`: two sections, `_openJob`, tap-through on waiting cards, `_KarigarJobCard`, `_JobStatusChip`, `_AllCaughtUpCard`, `_SectionHeader`
- `app/lib/l10n/app_en.arb`, `app_kn.arb`, `app_hi.arb`: 5 new strings (below)
- `app/lib/l10n/app_localizations*.dart`: regenerated with `flutter gen-l10n`. The import lines were put back to the committed form (see Problems).
- `app/test/features/karigar/karigar_home_screen_test.dart`: 8 new tests: A-214 listed as Open with "Waiting (1)"; after Confirm the job stays and its waiting chip goes; all three statuses shown as words with icons; no jobs shows "No jobs yet."; jobs failing to load shows the error; tapping a job opens the timeline and Reconcile opens from there; tapping a waiting card opens its job; Confirm does not open the job. **Changed test:** "shows error state and retries" now expects the new message "Could not load your entries and jobs…", because the screen now loads jobs too and the old message ("waiting entries") would be wrong when the jobs fail.
- `docs/BUILD_LOG.md`: this entry
**How to check:** `flutter analyze`: "No issues found!". `flutter test`: "All tests passed!" (262 = 254 + 8 new).
**To check (Hemesh):** new Kannada strings:
- `karigarWaitingSectionTitle` "Waiting for you": ನಿಮ್ಮ ದೃಢೀಕರಣಕ್ಕೆ ಬಾಕಿ
- `karigarMyJobsTitle` "My jobs": ನನ್ನ ಕೆಲಸಗಳು
- `karigarNoJobs` "No jobs yet.": ಇನ್ನೂ ಯಾವುದೇ ಕೆಲಸಗಳಿಲ್ಲ.
- `karigarHomeLoadFailed` "Could not load your entries and jobs. Please try again.": ನಿಮ್ಮ ನಮೂದುಗಳು ಮತ್ತು ಕೆಲಸಗಳನ್ನು ಲೋಡ್ ಮಾಡಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.
- `karigarOpenJob` "Open job": ಕೆಲಸ ತೆರೆಯಿರಿ

Hindi (best effort): आपकी पुष्टि के लिए बाकी · मेरे काम · अभी कोई काम नहीं है। · आपकी प्रविष्टियाँ और काम लोड नहीं हो सके। फिर से कोशिश करें। · काम खोलें
**Learned:** `(futureA, futureB).wait` runs two futures at the same time and gives back both results as a record. It fails if either one fails, and unlike awaiting them one after the other, a second failure isn't left unhandled. An `InkWell` around a card makes the whole card tappable, and buttons inside it still get their own taps first.
**Problems:**
- `flutter gen-l10n` on this machine writes `app_localizations.dart` with `flutter_localizations` imports instead of the committed `material_ui` form (the same tool-version difference as in H3). The three changed lines were put back by hand, so the diff is only the new strings.
- One new test failed at first: the job card was only partly on screen, so the tap missed. Fixed with `ensureVisible` before the tap; the screen was right.

### 2026-12-11 16:46 · Hemesh · P1.0 · Ownership change and a voice on/off switch
**What:** AGENTS.md now records that on 11 Dec Hemesh took over K7 and the UI, so Karthik's files are edited on the `hemesh` branch until further notice (`router.dart` stays frozen). A new switch, `AppConfig.voiceEnabled` (`false` for now), hides the karigar's Listen button. The button's code and tests stay, ready for Sarvam (H5).
**Why:** Karthik is unavailable today and the flow and redesign must be finished before the mentor call and the 13 Dec deadline. The Listen button only plays a sample until H5, so showing it in a demo would promise something that doesn't work yet; the cut list already says "keep the ▶ button hidden". The screen reads the switch through `voiceEnabledProvider`, not the constant directly, because a `const` can't be changed inside a test; the provider can be overridden, so both states are tested. Rejected: deleting the button (it comes back with H5).
**Files:**
- `AGENTS.md`: the ownership-change note under the "Who you are working for" table
- `app/lib/data/app_config.dart`: `AppConfig.voiceEnabled = false`
- `app/lib/data/providers.dart`: `voiceEnabledProvider`, read from `AppConfig.voiceEnabled`
- `app/lib/features/karigar/karigar_home_screen.dart`: the Listen button is shown only when the switch is on (`dart format` also re-wrapped a few long lines in this file)
- `app/test/features/karigar/karigar_home_screen_test.dart`: new tests: the switch is off by default; voice off shows no Listen button but Confirm and "Something's wrong" stay; voice on shows Listen with its ▶ icon. The 56 px button test and the two Listen tests now turn voice on, because they test the Listen button itself.
- `app/test/features/k6_polish_test.dart`: the 360 px kn/hi karigar test turns voice on, so the long Kannada/Hindi Listen label is still checked for size. It failed without this, because the button it measures was (rightly) hidden.
- `docs/BUILD_LOG.md`: this entry
**How to check:** `flutter analyze`: "No issues found!". `flutter test`: "All tests passed!" (254 = 251 + 3 new).
**Learned:** A Riverpod `Provider` that just returns a constant looks pointless, but it gives tests a handle: `voiceEnabledProvider.overrideWithValue(true)` turns the feature on for one test without changing the app.
**Problems:** The first test run had 2 failures in `k6_polish_test.dart` (see Files); fixed by turning voice on in that test, not by loosening it.

### 2026-12-11 15:05 · Hemesh · H4.5 · Ready to deploy the Lyzr functions and try them by hand
**What:** The last H4 step before trying it on the real project. The functions now say their replies are UTF-8. A PowerShell script, `try-agents.ps1`, calls both functions as the demo jeweller. Hemesh puts the three Lyzr secrets into Supabase himself, from a git-ignored `supabase/.env`, and deploys both functions.
**Why:**
- **UTF-8:** Windows PowerShell 5.1 reads a JSON reply with no charset as Latin-1, which garbles Kannada and Hindi. The app was already fine (`functions_client` decodes UTF-8), but naming the charset makes every client right.
- **The script:** it tries the cases that matter in one go: a first call, a repeat that must come back `cached`, Kannada, dispute help, and three calls that must fail (404, 400, 401). It reads `app/env.json` and never prints the key, the password or the token.
- **Secrets from a file:** `npx supabase secrets set --env-file supabase/.env` keeps the Lyzr key out of PowerShell's history. `supabase/.env` is already git-ignored (`supabase/.gitignore`, checked with `git check-ignore`). Rejected: typing the key on the command line.
**Files:**
- `supabase/functions/_shared/agent.ts`: `jsonResponse` sends `application/json; charset=utf-8`
- `supabase/functions/_shared/agent_test.ts`: 3 tests: the charset header and that Kannada text survives; `bearerToken`; `sha256Hex` against the known SHA-256 of "abc"
- `supabase/scripts/try-agents.ps1`: the hand test described above
- `docs/BUILD_LOG.md`: this entry
**How to check:** `npx deno test supabase/functions/`: "ok | 46 passed | 0 failed". `npx deno check` on both `index.ts` files: no errors. The script parses with no PowerShell errors. Against the real project: Hemesh set the three secrets, deployed both functions and ran `try-agents.ps1`: reconcile in English (`cached: false`, then `cached: true` with the same `createdAt`), reconcile in Kannada, dispute help in English, and 404 / 400 / 401 for the failure cases. In the app on Chrome with `env.json`, the reconcile screen showed the real Lyzr explanation, and as the karigar (reached by typing `#/job/<id>/reconcile`, see Problems) the explanation came in his profile language. H4's done-when is met.
**Learned:** A response's `Content-Type` can name its character set. Without one, some clients guess, and Windows PowerShell 5.1 guesses Latin-1, which turns Kannada letters into nonsense.
**Problems:**
- **First run of the script (by Hemesh), all as expected:**
  - The first English explanation came back with `cached: false`; the repeat had `cached: true` and the same `createdAt`, so no second Lyzr call.
  - Kannada was readable.
  - Dispute help had 2 positions, 3 options from the agent's enum and a note.
  - The failure checks gave 404, 400 and 401.
  - A-214 was fresh (issue still waiting for the karigar), so every number was 0.000 g.
  - But the failures showed `answer: null`: Windows PowerShell 5.1 left `ErrorDetails` empty. The script now reads the reply body itself.
- **Dispute note "Across 5 other jobs":** these are the A-214s archived by earlier Reset demo runs, which "usual wastage" counts on purpose (archived jobs are real history). Left as it is.
- **`supabase/.env` was not ignored:** before committing, `git status` showed `supabase/.env` as a new file. The `.env` line in `supabase/.gitignore` had been changed to `s` while the file was open in the editor. The line is restored, and `git check-ignore` shows `.env` is ignored again. `git log --all -- supabase/.env` is empty, so the key was never committed.
- **The karigar can't open a job in the app:** his home lists only entries waiting for him, so he can't reach the timeline or Reconcile. That's Karthik's screen, so a note was sent to him: tapping a card opens the timeline, add a "My jobs" list, and show settlement choices as translated labels instead of raw names like `karigarReturnsGold`. Also, the screen text follows the browser language, not the profile (the AI text does follow the profile). That's a possible later step in `main.dart` and the login screen.
- **`app_localizations.dart` changed again:** `flutter run` regenerated `app/lib/l10n/app_localizations.dart` (Karthik's file) again, as in the H3 check. Not committed; restored with `git restore`.

### 2026-12-11 14:45 · Hemesh · H4.4 · Real AiRepository calls the Lyzr functions
**What:** Added `SupabaseAiRepository`. `explainBalance` calls the `agent-reconcile` Edge Function and returns its `text`. `disputeHelp` calls `agent-dispute` and turns its answer into `DisputeHelp`, with `when_fair` becoming `whenFair`. `readAloud` is still the sample until Sarvam (H5). `providers.dart` uses it when `env.json` is set; without it (tests, CI, building screens) the fake stays.
**Why:** The screens don't change: Karthik's reconcile screen already calls `explainBalance(jobId, language)` and `disputeHelp(jobId, language)` with the profile's language and shows an error state on any failure.
- **The app sends only `{ jobId, language }`:** the numbers are read by the function from the database, and the app never sees a Lyzr key.
- **Errors, never sample text:** failures become an `AiException` with a plain message. These are no connection, 401, 404, 503 ("not set up on the server yet") and other statuses with the function's own `error` text, for example "The AI reply used numbers that are not in the record…". A 200 that isn't a proper answer is also an error. On real data the fake's sample sentence is never shown in place of a real answer.
- **Same pattern as Reset demo:** `functions.invoke` from `supabase_flutter`, so no new package. A `.withInvoke` constructor lets tests swap out the network call.
**Files:**
- `app/lib/data/supabase_repositories.dart`: `InvokeFunctionWithBody`, `AiException`, `SupabaseAiRepository` (imports `FakeAiRepository` only for the sample `readAloud`)
- `app/lib/data/providers.dart`: `aiRepositoryProvider` is real when Supabase is configured
- `app/test/data/supabase_ai_repository_test.dart`: 8 tests with the function call replaced: the right function, job id and language are sent; the Kannada text comes back as it is; the dispute answer is mapped (`when_fair` → `whenFair`); the function's error text reaches the screen; 0/401/404/503 give plain messages and 500 names the status; seven bad 200 answers and a badly shaped dispute answer are errors; `readAloud` makes no network call
- `app/test/data/fake_repositories_test.dart`: the real-data wiring test now expects `SupabaseAiRepository`. Its two calls to the old fake explain and dispute on real data were removed, because on real data those now go to the network. The new test file covers them, and its `readAloud` check stays.
- `docs/BUILD_LOG.md`: this entry
**How to check:** `flutter analyze`: "No issues found!". `flutter test`: "All tests passed!" (251 = 243 + 8 new). Mutation check: reading `whenFair` instead of `when_fair` makes "disputeHelp … maps when_fair to whenFair" fail. `dart format` changed only the new code (`git diff --stat`: 3 files, +120 −9). Not yet checked against the real project; that's H4.5.
**Learned:** Dart records such as `('agent-reconcile', {...})` are equal only when their parts have the same *types* too. A `Map<String, String>` literal isn't equal to the `Map<String, dynamic>` the code sends, even with the same keys and values, so the test compares the function name and the body separately.
**Problems:** The first test run failed on that record comparison (see Learned). Fixed in the test; the repository was right.

### 2026-12-11 14:20 · Hemesh · H4.3 · Edge Function agent-dispute
**What:** Added the Edge Function `agent-dispute`. It works like `agent-reconcile` and uses the same shared steps, but asks the Lyzr dispute mediator agent for both sides' positions and fair settle options. It returns `{ ok, content: { positions, options: [{ option, when_fair }], note }, cached, createdAt }`, or `{ error }`. It isn't deployed yet (H4.5).
**Why:** It gives the "Help us settle" card the facts of a dispute in plain words. The agent explains and suggests; both people decide.
- **What the agent gets:** the same balance numbers as reconcile, plus every flagged entry with its gross, stone and fine weight (written like `formatMg`), each side's decision and their comments. It also gets the karigar's usual agreed wastage and the list of allowed settle options.
- **Usual wastage (Hemesh chose option 1):** the average of the *agreed* wastage rates (`wastage_bp`) on the pair's other jobs, rounded half up to a whole basis point. It averages agreed percentages, not gold, so no new gold formula is needed. It covers only this jeweller and karigar's jobs, because the caller can see only those, so both sides get the same input. With no other jobs it says so in words.
- **Reply check:** `positions` must be a non-empty list of text, and every option must be one of the agent's three schema values ("karigar returns the gold", "deduct from labour", "accept with a reason") with a `when_fair`. `note` must be text. Extra fields, such as a "verdict", are dropped and never saved. The number guard from H4.2 applies to every field.
**Files:**
- `supabase/functions/agent-dispute/dispute.ts`: the mediator's input, `averageBp`, `SETTLE_OPTIONS` and the reply check
- `supabase/functions/agent-dispute/index.ts`: the HTTP wrapper; reads `LYZR_API_KEY` and `LYZR_DISPUTE_AGENT_ID` from the environment
- `supabase/functions/agent-dispute/dispute_test.ts`: 8 tests with a mocked Lyzr reply: `averageBp` rounding; the full input for a flagged scrap return (0.550 g gross, 0.504 g fine, "I gave back 0.600 g" from the karigar, usual wastage 2.75%); "no other jobs" in words; reuse, and asking again after a new flag; a worked-out "0.250 g of 22K" refused; eight wrong shapes each refused with their own error message; extra fields dropped; someone else's job is a 404 with Lyzr never asked
- `docs/BUILD_LOG.md`: this entry
**How to check:** `npx deno test supabase/functions/`: "ok | 43 passed | 0 failed". `npx deno check supabase/functions/agent-dispute/index.ts`: no errors. `npx deno lint` and `npx deno fmt` on the new folder: clean. Mutation check: with the allowed-options check switched off, "replies in the wrong shape are refused" fails.
**Learned:** A mutation check (break the code on purpose and see a test fail) checks the *test*. Here it showed a test passing for the wrong reason (see Problems).
**Problems:** The first time, switching off the options check did *not* fail any test. The wrong-shape replies reused a sample reply that mentions the flagged scrap's 0.600 g, but that test's fake database had no flag, so the number guard refused every reply before the shape was even checked. Now each bad reply runs with the flag present and must fail with its own error message, and the mutation check fails as it should. The "extra fields" test had the same cause and got the same fix.

### 2026-12-11 13:55 · Hemesh · H4.2 · Edge Function agent-reconcile and the shared Lyzr code
**What:** Added the Edge Function `agent-reconcile`. It takes `{ jobId, language }` from a logged-in user, reads the job's numbers from `job_balances` and asks the Lyzr reconcile explainer agent to explain them. It checks the reply and saves it to `agent_notes`, then returns `{ ok, content: { text }, cached, createdAt }`. On any failure it returns `{ error }` with a plain message and never makes up text. It isn't deployed or used by the app yet (H4.4, H4.5).
**Why:** The steps `agent-dispute` will share are in `supabase/functions/_shared/`. Each function only says what its agent gets and what a good reply looks like.
- **Reads use the caller's own login:** the function reads the job with the caller's token, so row level security decides whose job it is, exactly as in the app. Someone else's job looks like "Job not found" (404). Only saving the note uses the service role key.
- **Numbers come from the database, never from the app:** the app sends only the job id and language. The grams are written exactly like the app's `formatMg` ("45.800 g"), and the tests use the same examples as the Dart tests.
- **"AI never calculates" is checked, not just asked for:** every decimal number in the reply must be one that was in the input (Kannada and Hindi digits are read too). If the agent works out a number itself, for example "0.25 g of 22K" from 0.229 g fine, the reply is refused with a 502 and nothing is saved.
- **Reuse:** the fingerprint is the SHA-256 of the agent id plus the exact input. The input also includes how many entries are waiting or flagged, so a flag asks Lyzr again, as does a change of agent in Lyzr Studio.
- **Only fine gold:** the 22K figure (0.250 g) isn't sent. It's worked out with `fineToGrossMg`, which exists only in the app's weight engine, and copying it here would break the "one place for gold maths" rule. The reconcile screen already shows it.
- **Rejected:** sending the screen's numbers from the app (a modified app could send any numbers), and a Lyzr SDK (a plain `fetch` is all the API needs).
**Files:**
- `supabase/functions/_shared/format.ts`: `formatMg` (same as the app), `formatBp`, `purityLabel`, the language list, and the number guard (`numbersNotGiven`)
- `supabase/functions/_shared/lyzr.ts`: `askLyzr` (the documented endpoint and headers, a new session each call, 25-second limit) and `parseAgentReply` (JSON text, fenced JSON or an object; anything else is a 502)
- `supabase/functions/_shared/agent.ts`: `runAgent`, the shared order of steps (401/400/503/404, build input, reuse, Lyzr, check, save), `bearerToken`, `sha256Hex`, CORS
- `supabase/functions/_shared/supabase_db.ts`: the real database reads (as the caller) and the note insert (service role)
- `supabase/functions/_shared/test_helpers.ts`: a fake database with A-214's demo numbers and a fake Lyzr
- `supabase/functions/_shared/format_test.ts`, `supabase/functions/_shared/lyzr_test.ts`: tests for the two files above
- `supabase/functions/agent-reconcile/reconcile.ts`: the explainer's input and the reply check (`{ "text": ... }`, as in the agent's `reconcile_explanation` schema)
- `supabase/functions/agent-reconcile/index.ts`: the HTTP wrapper; reads `LYZR_API_KEY` and `LYZR_RECONCILE_AGENT_ID` from the environment
- `supabase/functions/agent-reconcile/reconcile_test.ts`: 10 tests with a mocked Lyzr reply: the demo numbers sent as "45.800 g" … "0.229 g"; a second call reuses the answer without asking Lyzr; another language, a flag or new numbers ask again; a worked-out number, the wrong shape and Lyzr being down are all refused with nothing saved; 401/400/404/503/500 cases
- `docs/BUILD_LOG.md`: this entry
**How to check:** `npx deno test supabase/functions/`: "ok | 35 passed | 0 failed" (27 new plus the 8 from reset-demo). `npx deno check supabase/functions/agent-reconcile/index.ts`: no errors. `npx deno lint` on the new folders: clean. `npx deno fmt` applied to the new files. Mutation check: with the number guard switched off, "a reply with a worked-out number is refused" fails. No app or database files changed in this step.
**Learned:** Folders whose name starts with `_` (like `_shared`) aren't deployed as functions. Supabase bundles their files into each function that imports them. Supabase also gives every function `SUPABASE_ANON_KEY`, so a function can act *as the caller* by sending the caller's token with it, and row level security then applies as in the app. Lyzr's chat API returns `{ "response": "<text>" }`, so JSON output from an agent arrives as text and must be parsed and checked.
**Problems:** One test failed at first: it changed the excess to 0 but kept a mocked reply that said "0.229 g", and the number guard correctly refused it. The test is about asking Lyzr again, so its mocked reply now has no numbers. `deno fmt --check` also reports that `reset-demo` has one file that isn't formatted; that's left as it is, since it's outside this step.

### 2026-12-11 13:25 · Hemesh · H4.1 · agent_notes table for the Lyzr answers
**What:** A new migration adds `agent_notes`, where the Edge Functions `agent-reconcile` and `agent-dispute` (next steps) will save each Lyzr answer. Its columns are `job_id`, `kind` (`reconcile`/`dispute`), `language` (`en`/`kn`/`hi`), `input_hash`, `content` (jsonb object) and `created_at`. It's append-only like the ledger. Only the job's jeweller and karigar can read it, and only the functions (`service_role`) can add to it.
**Why:** Saving answers lets both parties see the same explanation, and lets the functions reuse an answer instead of paying Lyzr again.
- **`input_hash` (an extra column):** the SHA-256 of the exact input given to the agent. If nothing in the job changed, the input and the hash are the same, so the saved answer is reused. Any new agreed entry, flag or settlement changes the numbers, so the hash changes and Lyzr is asked again.
- **The app can't write notes:** otherwise a modified app could save a made-up "AI explanation".
- **Rejected:** an `updated_at` column with a stored note that gets overwritten. That breaks append-only and loses the history of what each side was shown.
**Files:**
- `supabase/migrations/20261211131500_agent_notes.sql`: the table, its checks, a lookup index, the append-only trigger (the same `reject_change` as the ledger), grants and the read policy
- `supabase/tests/90_agent_notes.test.sql`: service_role adds and finds a note; a bad kind, language, hash or content is refused; both parties read it; a party can't insert, update or delete; an outsider sees nothing; anon is refused; service_role can't update or delete; even the owner is stopped by the append-only trigger
- `docs/BUILD_LOG.md`: this entry
**How to check:** `PGHOST=localhost PGPORT=54329 PGUSER=postgres bash supabase/tests/run.sh` on a throwaway local Postgres 18: PASS for all nine files, "All database tests passed." Mutation check: with the read policy changed to `using (true)`, 90_agent_notes fails with "FAIL outsider: no notes: expected 0, got 1". Restored afterwards.
**Learned:** A `check` constraint is a rule the database tests on every insert, such as "kind must be reconcile or dispute". Postgres names it `<table>_<column>_check`, and the tests look for that name in the error. The tests schema can't be used by `service_role`, so that part of the test catches its "permission denied" error (`insufficient_privilege`) directly with `begin … exception … end`.
**Problems:** —

### 2026-12-11 12:46 · Hemesh · H3 check · Reset demo works on the phone
**What:** H3 checked end to end on the real project. Hemesh ran `flutter run --dart-define-from-file=env.json` on his phone, moved the demo on, then used Reset demo on the login screen. It reset, and a fresh A-214 was ready. This closes the "[to be added by Hemesh]" line in the H3.3 entry below, which stays as it was, because old entries are never edited.
**Why:** H3's done-when ("Reset gives a fresh A-214") needed the real app, Edge Function and database together, not just tests.
**Files:**
- `docs/BUILD_LOG.md`: this entry
**How to check:** As above: on the phone, Reset demo → Confirm → tick, and a fresh A-214 waiting for the karigar (reported by Hemesh).
**Learned:** —
**Problems:** `flutter run` regenerated `app/lib/l10n/app_localizations.dart` (Karthik's generated file) in a slightly different form, importing `flutter_localizations` directly instead of through `material_ui`. Most likely a different Flutter/tool version from the one that generated the committed copy. It wasn't committed; Karthik has been told.

### 2026-12-11 12:21 · Hemesh · H3.3 · "Reset demo" button on the login screen
**What:** The login screen has a Reset demo button below the demo buttons. It asks for a yes in a dialog (Cancel / Confirm), then calls `DemoRepository.resetDemo()`. A tick in a snackbar means it worked; on failure the snackbar shows the reason. While it runs, a spinner shows and every login button is disabled, so a second tap can't start a second reset.
**Why:** Before each judge or each demo run, one tap brings back a fresh A-214 waiting for the karigar. Nothing is deleted. The button is its own widget (`ResetDemoButton`), so Karthik can also put it on a home screen.
- **Labels are temporary:** the `.arb` files are Karthik's, and none of the existing strings says "Reset demo". So the button reuses `retry` ("Try again") with a reset icon. The dialog shows the reset icon with `cancelButton` / `confirmButton`, and success shows a tick instead of text. The strings Karthik needs to add are in the handover note.
- **Rejected:** hard-coding English text, which breaks the no-hard-coded-strings rule.
**Files:**
- `app/lib/features/login/reset_demo_button.dart`: `ResetDemoButton`: the dialog, the reset, the snackbar, and busy reporting
- `app/lib/features/login/login_screen.dart`: shows the button; it shares the screen's busy state
- `app/test/reset_demo_button_test.dart`: 5 widget tests: the button shows when nobody is signed in and is at least 56 px tall; Cancel resets nothing; Confirm on the fake data archives the old A-214 and makes a fresh live one, with a tick; a 403 shows "Only the demo accounts can reset the demo." and the buttons work again; while resetting there's a spinner and the login and reset buttons are disabled
- `docs/BUILD_LOG.md`: this entry
**How to check:** `flutter analyze`: "No issues found!". `flutter test`: "All tests passed!" (243 = 238 + 5 new), including Karthik's small-screen tests at 360 × 640 in Kannada and Hindi. On the phone with `env.json`: [to be added by Hemesh].
**Learned:** `showDialog<bool>` returns a `Future` that completes with the value passed to `Navigator.pop`. It's null if the dialog is dismissed by tapping outside, which is why the code checks `yes != true`, not `!yes`. A `Completer` in a test is a future the test finishes by hand, so it can look at the screen *while* the reset is still running.
**Problems:** —

### 2026-12-11 11:51 · Hemesh · H3.2 · Real DemoRepository calls reset-demo
**What:** Added `SupabaseDemoRepository`. Its `resetDemo()` calls the `reset-demo` Edge Function through `supabase_flutter`'s built-in `functions.invoke`, so no new package is needed. `providers.dart` uses it when `env.json` is set; without `env.json` the fake stays. Failures turn into a `DemoResetException` with the function's status and a plain message.
**Why:** The function only accepts a demo login, but the Reset button (H3.3) is on the login screen, where nobody may be logged in. So if nobody is logged in, the repository logs in as the demo jeweller just for the call and always logs out again. If someone is already logged in, it uses that login.
- **The contract doesn't change:** it's still `resetDemo()`, so screens don't change.
- **Success means `ok: true`:** a 200 without it still counts as a failure.
- **Rejected:** making the login screen log in first. That would put this rule in a screen instead of the data layer.
**Files:**
- `app/lib/data/supabase_repositories.dart`: `InvokeFunction`, `DemoResetException` (with messages for 0/401/403/409/other), `SupabaseDemoRepository` (the real one and a `.withInvoke` version for tests)
- `app/lib/data/providers.dart`: `demoRepositoryProvider` is real when Supabase is configured
- `app/test/data/supabase_demo_repository_test.dart`: 8 tests with the network call replaced: calls `reset-demo` once; keeps an existing login; logs in as the jeweller and back out when nobody is logged in, even if the call fails; 401/403/409/500 and no connection become `DemoResetException`; a 200 without `ok: true` fails
- `app/test/data/fake_repositories_test.dart`: the real-data wiring test now expects `SupabaseDemoRepository` (two lines)
- `docs/BUILD_LOG.md`: this entry
**How to check:** `flutter analyze`: "No issues found!". `flutter test`: "All tests passed!" (238 = 230 + 8 new). Nothing in the app calls it yet; it is checked against the real project in H3.3, when the Reset demo button exists.
**Learned:** `functions.invoke('name')` sends the logged-in user's token automatically, and throws a `FunctionException` for any non-2xx answer (status 0 = no answer at all). A `try`/`finally` runs the `finally` part whether the code succeeds or throws, which is how the temporary login is always undone. A function type (`typedef InvokeFunction`) passed into the constructor lets a test swap in a fake network call without any mocking package.
**Problems:** `dart format` on the test folder reformatted the whole of `fake_repositories_test.dart`. It was restored from the last commit and only the two intended lines were changed.

### 2026-12-11 11:02 · Hemesh · H3.1 · Edge Function reset-demo
**What:** Added the first Edge Function, `reset-demo`. Only the two demo accounts can call it (401 without a valid login, 403 for anyone else). It sets `archived_at` on the demo pair's live jobs, then makes a fresh job A-214 exactly like `seed.sql`: 50.000 g of 22K issued, confirmed by the jeweller only. It isn't wired into the app yet; that's H3.2 and H3.3.
**Why:** The ledger is append-only, so a reset archives jobs and never deletes entries. Old entries stay in the database, still hash-chained, and the app just hides them. The function uses the service role key that Supabase gives every Edge Function automatically, so no key is copied anywhere.
- **Which jobs:** a caller's email alone isn't enough. The function picks the caller's relationship whose *other* side is also a demo account, so a reset can never touch a real jeweller's jobs.
- **Split into two files:** the rules are in `reset.ts` and the Supabase calls in `index.ts`. That way the rules can be tested with a fake database.
- **Rejected: one SQL function in a new migration.** It would make the whole reset a single transaction, but it adds a schema change and database tests. Instead the function makes four separate writes. If one fails halfway, running the reset again fixes it, because it archives whatever is left and starts fresh.
**Files:**
- `supabase/functions/reset-demo/reset.ts`: the caller check, picking the demo pair, the demo job's values, and the date helper
- `supabase/functions/reset-demo/index.ts`: the real Supabase calls (service role), CORS for the web app, 405 for anything that isn't a POST, 500 without the details
- `supabase/functions/reset-demo/reset_test.ts`: 8 Deno tests using a fake database (demo jeweller and karigar → 200, outsider → 403, no or bad token → 401, a real pair is never touched, missing seed → 409, UTC dates, Bearer header)
- `supabase/.gitignore`: ignores the CLI's `.temp/` link files and local `.env` files
- `supabase/migrations/20261211110000_service_role_grants.sql`: takes every right away from `service_role`, then grants back only what reset-demo needs: read relationships; read and add jobs, entries and confirmations; change `jobs.archived_at`
- `supabase/tests/80_service_role.test.sql`: does reset-demo's exact writes as `service_role`. The old entries survive, the new A-214 gets 3% wastage and entry #1 with fine 45800 waiting for the karigar. `service_role` can't read profiles, delete jobs, change a job's purity or wastage, or update or delete entries
- `docs/BUILD_LOG.md`: this entry
**How to check:** In `app/`, `flutter analyze` showed "No issues found!" and `flutter test` showed "All tests passed!" (230 tests); the app code didn't change. Deno isn't installed, so Hemesh ran it through npx. `npx deno test supabase/functions/reset-demo/` gave "ok | 8 passed | 0 failed". `npx deno check supabase/functions/reset-demo/index.ts` printed no errors. `bash supabase/tests/run.sh` (throwaway local Postgres 18, port 54329): PASS for all eight files, "All database tests passed." Mutation check: with the `grant select on public.relationships` line removed, 80_service_role fails with "permission denied" on the relationships query. Against the real project: `npx supabase functions deploy reset-demo --use-api`, then the grants migration run in the SQL Editor. Calling the function as the demo jeweller from PowerShell returned `ok: True, code: A-214, archivedJobs: 1`.
**Learned:** An Edge Function is a small TypeScript program that Supabase runs on its servers with Deno. The app calls it at `<project>/functions/v1/<name>` with the user's login token. Supabase checks that token before the function runs. Inside the function, `auth.getUser(token)` asks Supabase Auth who the caller is. The service role key skips row level security, so the function must check the caller itself first. With the service role, `auth.uid()` is empty inside the database. That's why `created_by` and `party_id` are passed in, as in `seed.sql`, and the triggers still check that they belong to the job.
**Problems:** The first real call returned 500. The function log showed `42501 permission denied for table relationships`. Our Supabase project gives `service_role` no rights on new tables, but the test stand-in (`auth_stub.sql`) grants it everything, so the local tests couldn't see the problem. Fixed with the grants migration above. It revokes everything from `service_role` first, so the real project and the test stand-in end up the same. The failed call wrote nothing: the old A-214 was still live with its 4 entries.

### 2026-12-10 11:50 · Hemesh · H2.3 fix · Login screen scrolls on small phones
**What:** The login screen's content is now inside a `SingleChildScrollView`. It stays centred when it fits and scrolls when it doesn't. This fixes the 12 overflow failures in `k6_polish_test.dart` recorded in the entry below.
**Why:** The Switch role button from H2.3 made the screen taller than a 360 × 640 phone at text scale 1.15 in Kannada and Hindi. Rejected: shrinking the gaps or the icon, which would break again with the next button or bigger text.
**Files:**
- `app/lib/features/login/login_screen.dart`: scroll view around the column; the column takes only the height it needs (`MainAxisSize.min`)
**How to check:** `flutter analyze`: "No issues found!". `flutter test`: "All tests passed!" (230 tests).
**Learned:** A `Column` can't be taller than its screen, so it overflows (the yellow-and-black stripe). `SingleChildScrollView` lets it be as tall as it needs and scroll. Inside a scroll view the column must use `MainAxisSize.min`, and the outer `Center` does the centring.
**Problems:** —

### 2026-12-10 11:39 · Hemesh · merge K1–K6 · App tests check the real home screens
**What:** After merging Karthik's K1–K6, two tests in `app/test/app_test.dart` still expected the old placeholder "Jobs will appear here soon." They now check the real screens using the fake demo data. The jeweller home shows job A-214 "Bridal necklace", and the karigar home shows "A-214 · Entry #1" with a Confirm button. Both also check that the placeholder is gone.
**Why:** The placeholder was replaced by Karthik's real home screens, so the old checks were out of date. The tests check data the screens show rather than layout details, so Karthik can restyle the cards without breaking them. No test was weakened.
**Files:**
- `app/test/app_test.dart`: the jeweller and karigar home tests check A-214 instead of the placeholder
**How to check:** `flutter analyze`: "No issues found!". `flutter test test/app_test.dart`: "All tests passed!" (6 tests). Full `flutter test`: 218 passed, **12 failed**, all in `test/features/k6_polish_test.dart` (6 screens × kn/hi at 360 × 640 px, text scale 1.15), each with "A RenderFlex overflowed by 8.0 / 23 pixels on the bottom". A temporary diagnostic test (since deleted) showed the overflow is in the login screen's `Column` (`app/lib/features/login/login_screen.dart:45`). Those tests open the app on the login screen first, and the Switch role button added in H2.3 makes it taller than a small phone. Not fixed in this step: it needs a change to `login_screen.dart`.
**Learned:** A widget test fails if any frame overflows, even a frame of a screen the test isn't about. `tester.takeException()` returns the first error from earlier frames, so the failing line can be far from the cause. Running the same setup without `takeException` prints the full overflow report with the widget's file and line.
**Problems:** The 12 overflow failures above are still open.

### 2026-12-10 11:10 · Hemesh · H2.3 · Real login switched on, "Switch role"
**What:** With a filled-in `env.json`, the providers now give screens the real Supabase repositories for login, jobs and the ledger. Without it they stay fake, so tests, CI and Karthik's Chrome runs need no keys. AI and Reset demo stay fake until H3/H4. The login screen disables its buttons and shows a spinner while signing in, and shows the error if sign-in fails. While someone is still signed in, it also shows a "Switch role" button that signs out and back in as the other role.
**Why:** The switch is decided by whether Supabase is configured. Rejected: flipping a hand-edited `true`/`false`, which is easy to forget before a demo build.
- **Fake AI with real ids:** the fake AI used to look up the job in the fake store, which would throw for real Supabase job ids. It now answers without that check when it has no store.
- **Reusable button:** "Switch role" is a widget in my login folder (`SwitchRoleButton`), so Karthik can also put it in his home screens' app bars.
- **Temporary label:** it reuses the other role's "Try as …" text until a "Switch role" string is in the `.arb` files (Karthik's).
**Files:**
- `app/lib/data/providers.dart`: real when `AppConfig.hasSupabase`; `supabaseClientProvider`; AI and demo always fake
- `app/lib/data/fake_repositories.dart`: `FakeAiRepository`'s store is optional
- `app/lib/features/login/switch_role_button.dart`: `SwitchRoleButton`, `signInAndGoHome` (shows errors), `otherRole`, `homeOf`
- `app/lib/features/login/login_screen.dart`: busy state, error message, Switch role
- `app/test/data/fake_repositories_test.dart`: "real data is not wired in yet" replaced by a test that real data gives the Supabase repositories, fake AI and demo, and that the fake AI answers for a Supabase job id
- `app/test/login_screen_test.dart`: no switch button when signed out; jeweller → karigar → jeweller; failed sign-in shows the error and re-enables the buttons; button at least 56 px
- `docs/BUILD_LOG.md`: this entry
**How to check:** `flutter analyze`: No issues found! `flutter test`: All tests passed! (150 = 146 − 1 replaced + 5 new). The phone test against the real database is in the handover message; result to be added by Hemesh.
**Learned:** Riverpod's `overrideWithValue` swaps in a different value for one provider in tests, here a Supabase client that never connects, so the wiring can be checked without a network. In Riverpod 3, `Override` (the type of an override list) is imported from `package:flutter_riverpod/misc.dart`. A `StatefulWidget`'s `setState` must check `mounted` after an `await`, because the screen may have closed meanwhile.
**Problems:** The first version swapped the switch button for the spinner while busy. That removed the button from the screen, so it could never navigate after signing in. Fixed by keeping it on screen, disabled. Running `dart format` on the whole `lib/data` folder also reformatted two already-committed files; they were restored from the last commit with `git show` and only the intended change was reapplied.

### 2026-12-10 11:04 · Hemesh · H2.2 · Real Supabase repositories
**What:** Added `SupabaseAuthRepository`, `SupabaseJobsRepository` and `SupabaseLedgerRepository`. They follow the same contract and behave the same way as the fakes, but read and write the real database. They aren't switched on yet; that happens in H2.3. 24 unit tests turn sample database rows (copied from the A-214 seed) into models.
**Why:** Screens keep using the same contract, so nothing in Karthik's code changes. How they map onto the database:
- **Reads:** the tables, plus `entry_status` for both decisions and `job_balances` for the numbers.
- **Writes:** inserts only. The trigger sets `entry_no`, `created_at`, `prev_hash` and `hash`, so the app never sends them.
- **Tamper check:** `tamperedEntryNumbers` calls `verify_job_chain`.
- **Same rules as the fakes:** whoever records an entry also confirms it. "Waiting for me" and the job's status come from `entry_status`; `jobs.status` is never written. The settlement choice is stored at the start of its note.
- **No gold maths in the app:** fine gold comes from the database's `fine_mg` column and balances from `job_balances`. The weight engine is used only to reject bad weights before saving, as in the fakes.

Rejected: PostgREST "embedded" joins (`jobs` with `relationships(profiles!…)`). They depend on foreign-key names and are harder to read. Instead, a few small queries are joined in Dart, which is fast enough at demo size.
**Decision:** Creating a job is two inserts (the job, then its issue entry), not one transaction. If the second fails, an empty job is left behind. A database function would fix this but needs a new migration, which is outside H2.
**Files:**
- `app/lib/data/supabase_repositories.dart`: row-to-model functions, shared read helpers, the three real repositories
- `app/test/data/supabase_repositories_test.dart`: kinds, profiles, job summary as jeweller and as karigar, job status, waiting-for-me, entry views (weighed, agreed, flagged, money), A-214 balance row, `verify_job_chain` rows, settlement note matches the fakes
- `docs/BUILD_LOG.md`: this entry
**How to check:** `flutter analyze`: No issues found! `flutter test`: All tests passed! (146 = 122 + 24 new). A grep confirms no insert sends `entry_no`, `created_at`, `prev_hash` or `hash`, and there is no `update`, `delete` or `upsert`.
**Learned:** Supabase returns rows as JSON maps with the database's snake_case column names. `select()` returns a list, `.single()` returns exactly one row (an error otherwise), and `.maybeSingle()` returns null when there is no row. `rpc('verify_job_chain', params: {...})` calls a database function. Row level security applies to all of these, so a query for someone else's job just finds nothing.
**Problems:** The first `createdAt` test compared a local time with a UTC time using `==`. Dart's `==` also checks whether a `DateTime` is UTC, so the test failed even though both were the same moment. Fixed by comparing with `isAtSameMomentAs`. The analyzer asked for the newer `'comment': ?comment` map syntax instead of `if (comment != null)`; changed, with a comment explaining it.

### 2026-12-09 20:55 · Hemesh · H2.1 · env.json config and Supabase start-up
**What:** The app now reads the Supabase URL, the publishable (anon) key and the two demo logins from `app/env.json` at build time (`--dart-define-from-file=env.json`). `main.dart` starts Supabase when those values are present. Without them it skips Supabase and runs on the fake repositories as before.
**Why:** Values given with `--dart-define` don't have to sit in any committed file. `env.json` was already git-ignored in `app/.gitignore`. `env.example.json` shows its shape with placeholders. Skipping Supabase when nothing is configured keeps CI, the tests and Karthik's `flutter run -d chrome` working with no keys. Rejected: a `.env` file loaded at runtime (needs a new package, and the file would be bundled as an asset).
**Files:**
- `app/lib/data/app_config.dart`: `AppConfig` reads the six values; `hasSupabase` says whether Supabase is configured
- `app/env.example.json`: placeholder copy of `env.json` to fill in
- `app/lib/main.dart`: `Supabase.initialize` (with `publishableKey`, as `anonKey` is deprecated in supabase_flutter 2.18) when configured
- `app/test/data/app_config_test.dart`: with no env.json, nothing is configured
- `docs/BUILD_LOG.md`: this entry
**How to check:** `flutter analyze`: No issues found! `flutter test`: All tests passed! (122 = 121 + 1 new). `git check-ignore -v env.json`: `app/.gitignore:51:env.json`.
**Learned:** `String.fromEnvironment('X')` is a constant filled in when the app is built, from `--dart-define=X=...` or a JSON file passed with `--dart-define-from-file`. A missing value is an empty string. These values end up inside the built app, where anyone can read them, so only non-secret keys go there. `WidgetsFlutterBinding.ensureInitialized()` must run before `await`ing plugin code in `main`.
**Problems:** —

### 2026-12-09 20:42 · Hemesh · H0 · Supabase project live with demo data
**What:** Hemesh created the Supabase project in the dashboard (region Mumbai), created the two demo logins (`jeweller@demo.fairgram.test`, `karigar@demo.fairgram.test`) under Authentication → Users, then ran `supabase/migrations/20261208120000_init.sql` and `supabase/seed.sql` in the SQL Editor. No code files changed. H0 and H1 are marked ✅ in `docs/TEAM_PLAN.md`.
**Why:** The real repositories (H2) and the Edge Functions (H3–H5) need a live database with the demo data. Done by hand in the dashboard rather than with the Supabase CLI, to avoid installing and linking the CLI under time pressure; the SQL files in Git stay the single source of truth.
**Files:**
- `docs/TEAM_PLAN.md`: H0 and H1 marked ✅ in the task table
- `docs/BUILD_LOG.md`: this entry
**How to check:** Hemesh's check query in the SQL Editor returned: 2 demo logins, 2 profiles, 1 relationship, job A-214, a 64-character hash on entry #1, and entry #1's status `pending` (confirmed by the jeweller, waiting for the karigar).
**Learned:** Supabase now calls the anon key the "publishable key". It is safe to ship in the app because it gives no rights by itself: row level security decides what each logged-in person can see. The service_role ("secret") key skips row level security and must never leave Supabase.
**Problems:** —

### 2026-12-09 11:48 · Hemesh · H1.3 · All routes, placeholder screens, login signs in
**What:** `AppRoutes` now has every route from the TEAM_PLAN table (`/jeweller/new-job`, `/job/:id`, `/job/:id/return`, `/job/:id/reconcile` added), plus helpers such as `jobTimelinePath(id)` that fill in the job id. Four placeholder screens in Karthik's folders use only existing strings (`appTitle`, `comingSoon`). The login buttons now call `signInAsDemo` before opening the home screen.
**Why:** The routes are fixed in H1 so Karthik's screens can link to each other from day one, and `router.dart` stays frozen afterwards. The helpers avoid hand-typed paths like `'/job/$id'` in screens. Without the sign-in, every repository call from Karthik's screens would fail with "Nobody is logged in". This is the smallest version of the H2 login; H2 swaps in Supabase behind the same `AuthRepository`.
**Files:**
- `app/lib/core/router.dart`: all seven routes and the job path helpers
- `app/lib/features/issue/new_job_screen.dart`: placeholder (K2)
- `app/lib/features/jobs/job_timeline_screen.dart`: placeholder with `jobId` (K4)
- `app/lib/features/returns/return_screen.dart`: placeholder with `jobId` (K5)
- `app/lib/features/reconcile/reconcile_screen.dart`: placeholder with `jobId` (K5)
- `app/lib/features/login/login_screen.dart`: buttons sign in through `authRepositoryProvider`
- `app/test/router_test.dart`: every route opens its screen, job screens get the id, login signs in as the right role
- `docs/BUILD_LOG.md`: this entry
**How to check:** `flutter analyze`: No issues found! `flutter test`: All tests passed! (121 = 110 + 11 new).
**Learned:** In go_router, `:id` in a path is a parameter: `/job/job-7` matches `/job/:id`, and the screen reads `state.pathParameters['id']`. A `ConsumerWidget` is a `StatelessWidget` that also gets a `WidgetRef ref`, which is how a screen reaches the providers. `context.mounted` checks that the screen is still on display after an `await` before navigating.
**Problems:** —

### 2026-12-09 11:43 · Hemesh · H1.2 · Fake repositories, provider switch and tests
**What:** Added in-memory versions of all five repositories with the `seed.sql` demo data (Suresh, Manjunath, 3% wastage, A-214 with its 50.000 g issue waiting for the karigar), and `providers.dart`, where one switch (`useFakeDataProvider`, true for now) picks fake or real. 21 tests run the fakes through the providers, including the full A-214 flow.
**Why:** Karthik can build and test every screen now, without Supabase. The fakes follow the database's rules so screens don't come to rely on behaviour the real database will refuse: an entry counts only when both confirmed it, a flag stops it counting, each party decides once, entries are never changed (Reset demo archives jobs and starts a new A-214), and `balance()` passes the agreed entries to `weight_engine.reconcile()` (rule A). All five fakes share one `FakeStore`, so switching role shows the other side's confirmations. Rejected: a `const bool` switch, because the analyzer flags the unused branch as dead code; a provider can also be overridden in tests.
**Decision:** A settlement's choice is saved at the start of its note (`deductFromLabour: reason`), because a ledger entry has no field for it; the real repository (H2) must do the same. A job's status is worked out from its agreed entries (open → returned → settled). `FakeStore.simulateTamper` marks an entry as changed, so Karthik can show the red banner. Adjustments aren't in the fakes, as the contract has no way to make one.
**Files:**
- `app/lib/data/fake_repositories.dart`: `FakeStore` (demo data and rules) and the five fake repositories
- `app/lib/data/providers.dart`: the fake/real switch and one provider per repository
- `app/test/data/fake_repositories_test.dart`: providers, logins, seed, two-party, append-only, A-214 numbers, rule A, settlement, new job, tamper, AI samples
- `docs/BUILD_LOG.md`: this entry
**How to check:** `flutter analyze`: No issues found! `flutter test`: All tests passed! (110 = 89 old + 21 new). Mutation check: with the agreed rule changed to "either party confirmed", 4 tests failed ("+17 -4: Some tests failed."); restored afterwards.
**Learned:** A Riverpod `Provider` builds a value once and shares it with every screen in the same `ProviderScope`. One provider can read another (`ref.watch(fakeStoreProvider)`), which is how all five fakes get the same store. In tests, `ProviderContainer` is a `ProviderScope` without any widgets, and `overrides` swap in a different value (here a store with a fixed clock).
**Problems:** The first draft named the store's records `_Job`, `_Entry` and so on. The `library_private_types_in_public_api` lint would have flagged them, because public `FakeStore` fields used them, so they were renamed `FakeJob`, `FakeEntry` and so on before the first analyze.

### 2026-12-09 11:34 · Hemesh · H1.1 · App contract: models and repositories
**What:** Added `app/lib/data/models.dart` (enums Role, EntryKind, EntryStatus, JobStatus, SettlementChoice; classes Profile, KarigarOption, JobSummary, LedgerEntryView, JobBalance, NewJob, DisputeOption, DisputeHelp) and `app/lib/data/repositories.dart` (abstract AuthRepository, JobsRepository, LedgerRepository, AiRepository, DemoRepository), exactly as in the TEAM_PLAN contract.
**Why:** Karthik's screens depend only on this contract, so the fake data (next step) and the real Supabase version (H2) can be swapped without touching any screen. The only change to the contract: `DisputeHelp.options` is a list of a new small class `DisputeOption` (`option`, `whenFair`) instead of a pair of untyped strings, so the screen can't mix up the two texts. TEAM_PLAN.md updated to match.
**Files:**
- `app/lib/data/models.dart`: the data shapes screens receive, all whole-number units
- `app/lib/data/repositories.dart`: what screens can ask for and do
- `docs/TEAM_PLAN.md`: contract row for `DisputeOption`
- `docs/BUILD_LOG.md`: this entry
**How to check:** `flutter analyze`: No issues found! `flutter test`: All tests passed! (89; no new tests, as these files hold no logic yet).
**Learned:** An `abstract class` in Dart lists methods without their code: a promise. Other classes `implements` it and must provide every method. The screen holds a variable of the abstract type, so it never knows (or cares) which version it got.
**Problems:** —

### 2026-12-08 00:25 · Backend · Demo seed: jeweller, karigar and job A-214
**What:** Added `supabase/seed.sql`. It finds the two demo logins by email and creates their profiles (the karigar's language is Kannada), their relationship (3% wastage, labour ₹500/g) and job A-214 (22K, due in 7 days, occasion in 14). Entry #1 is the 50.000 g issue, confirmed by the jeweller only, so the demo opens with the karigar's confirmation waiting. A new test loads the seed twice and checks the result.
**Why:** The demo needs the same starting point every time, and the seed must be safe to run again (for example after Reset demo), so it adds only what is missing. Logins can't be created from SQL safely (Supabase hashes passwords and sets other fields), so they are made in the dashboard first and the seed looks them up by email.
**Decision:** The demo login emails are `jeweller@demo.fairgram.test` and `karigar@demo.fairgram.test`. `.test` is a domain name reserved for testing, so no real inbox can ever receive mail for them. The passwords are chosen by Hemesh in the dashboard and never go in Git.
**Files:**
- `supabase/seed.sql`: demo profiles, relationship, job A-214 and its first entry; stops with a clear message if the logins don't exist
- `supabase/tests/70_seed.test.sql`: runs the seed twice, then checks one relationship, one job, one entry (50000 mg, fine 45800), jeweller-only confirmation, pending status, not yet counted, intact chain, and that it counts once the karigar confirms
- `docs/BUILD_LOG.md`: this entry
**How to check:** `bash supabase/tests/run.sh` (local Postgres 18): PASS for all seven files, "All database tests passed." Running the seed with no demo users: "ERROR: Demo users missing. Create jeweller@demo.fairgram.test and karigar@demo.fairgram.test under Authentication -> Users first, then run this again."
**Learned:** `\ir` in a psql script includes another file, with its path taken relative to the current script; the seed test uses it to run `../seed.sql` inside the test's transaction. `on conflict … do nothing` makes an insert skip rows that already exist instead of failing, which is what makes the seed safe to re-run.
**Problems:** A test for the "Demo users missing" message was dropped. psql stops on an error from an included file, and reading the file into a string needs shell commands that differ between Windows and Linux. The message was checked by hand instead (output above).

### 2026-12-08 00:16 · Backend · CI: database tests and Flutter checks on every push
**What:** Added a GitHub Actions workflow with two jobs that run on every push to main and every pull request. `database` starts a temporary Postgres 16 and runs `supabase/tests/run.sh`; `app` installs Flutter 3.50.1 and runs `flutter pub get`, `flutter analyze` and `flutter test` in `app/`.
**Why:** So a change that breaks the ledger rules or the app is caught on GitHub, not on demo day. Flutter is pinned to the version on Hemesh's machine (3.50.1) so CI and the laptop can't disagree. No secrets are needed: the database is thrown away after the run and the app tests don't call Supabase.
**Files:**
- `.github/workflows/ci.yml`: the two CI jobs
- `docs/BUILD_LOG.md`: this entry
**How to check:** Locally, the same app commands: `flutter analyze`: No issues found! `flutter test`: All tests passed! (89). The database job runs the same `run.sh` that passed all six files in the previous step. The workflow file is checked by GitHub on push: open the repo's **Actions** tab and both jobs should turn green.
**Learned:** A GitHub Actions *workflow* is a YAML file in `.github/workflows/` that GitHub runs on its own Linux machines when something happens (here a push). A *service container* is an extra Docker container (here Postgres 16) that runs next to the job for its duration, reachable at `localhost`.
**Problems:** —

### 2026-12-08 00:11 · Backend · Database tests on plain Postgres
**What:** Added `supabase/tests/`: a small stand-in for Supabase's auth (roles, `auth.users`, `auth.uid()`), test helpers with fixed demo users, and six SQL test files, plus `run.sh`, which builds a fresh database and runs them all. The tests cover the demo numbers and rule A, two-party agreement, append-only, an outsider seeing and doing nothing, adjustments, and the hash chain with tamper detection.
**Why:** CLAUDE.md requires database tests that pass before every backend commit, and CI (next step) needs them to run without a Supabase account. Plain SQL with small `assert_eq` / `assert_raises` helpers was chosen over pgTAP, which would need an extension installed on the CI database.
**Files:**
- `supabase/tests/auth_stub.sql`: the Supabase pieces the migration needs (roles anon/authenticated/service_role, `auth.users`, `auth.uid()`, default grants); never run on the real project
- `supabase/tests/helpers.sql`: `tests` schema with login/logout, add-entry/confirm/agree, assertions, and the starting data (demo pair + job A-214, an outsider pair)
- `supabase/tests/10_demo_numbers.test.sql`: CLAUDE.md demo job (45800/44197/1603/1374/229), rule A within allowance, negative loss, stones and half-up rounding
- `supabase/tests/20_two_party.test.sql`: pending / one-sided / flagged entries don't count; one decision per party; the jeweller can't confirm for the karigar
- `supabase/tests/30_append_only.test.sql`: update/delete/truncate fail for the app user (permission denied) and for the owner (append-only trigger); wastage and purity can't be edited
- `supabase/tests/40_outsider.test.sql`: an outsider sees nothing and can't add, confirm, open a job or check the chain; anon has no access
- `supabase/tests/50_adjustment.test.sql`: an adjustment counts only once agreed, the newest agreed one wins, it counts as the kind it corrects; invalid adjustments are refused
- `supabase/tests/60_hash_chain.test.sql`: chain numbering and links, database-set fields can't be faked, an edited, re-hashed or removed entry is reported
- `supabase/tests/run.sh`: fresh database → stub → migrations → helpers → every `*.test.sql`; stops at the first failure
- `docs/BUILD_LOG.md`: this entry
**How to check:** `PGHOST=localhost PGPORT=54329 PGUSER=postgres bash supabase/tests/run.sh` on a throwaway local Postgres 18: PASS for all six files, "All database tests passed." Mutation check: with excess changed to `loss - allowance + 1` in a scratch copy of the migration, 10_demo_numbers fails with "FAIL excess: expected 229, got 230".
**Learned:** Supabase tells Postgres who is logged in by switching to the `authenticated` role and putting the user's token claims into the `request.jwt.claims` setting; `auth.uid()` just reads `sub` from it, so tests can "log in" with two `set_config` calls. Each test file runs in a transaction that ends with `rollback`, so it leaves nothing behind and every file starts from the same data.
**Problems:**
1. "syntax error at or near "."" at `tests.balances(v_job).issued_fine_mg`: reading a field from a function's result needs brackets, `(tests.balances(v_job)).issued_fine_mg`.
2. "FAIL adjustment without a target: expected an error containing "ledger_entries_adjustment_target", got "ledger: an adjustment must correct an entry of the same job"": the trigger refuses it before the table constraint is checked. The test now expects the trigger's message, and a new case (an issue that points at another entry) checks the constraint.
3. Two tests called the inserting helper inside a WHERE clause, where Postgres may run it once per row; changed to store the new id in a variable first.

### 2026-12-08 00:04 · Backend · Database schema: append-only ledger, hash chain, balances, row level security
**What:** Added the first database migration. It creates the profiles, relationships, jobs, ledger_entries and entry_confirmations tables. A trigger numbers each entry and links it into a SHA-256 hash chain per job. ledger_entries and entry_confirmations reject every UPDATE, DELETE and TRUNCATE. The `entry_status` and `job_balances` views give the agreed numbers, `verify_job_chain()` finds tampered entries, and row level security limits every table to a job's two parties.
**Why:** This is the server half of the product rules in CLAUDE.md: append-only, two-party agreement, the karigar sees everything, and only the two parties see a job. Excess follows rule A (0 within the allowance, otherwise loss − allowance), the same as `weight_engine.dart`. Rejected: row-level append-only triggers, because a statement-level trigger also refuses a DELETE that matches no rows and also covers TRUNCATE. Rejected: pgcrypto's `digest()`; the built-in `sha256()` needs no extension.
**Decision:** Added `ledger_entries.entry_no` (1, 2, 3… per job) for messages like "Entry #2 was changed". `jobs.wastage_bp` is copied from the relationship's default. The database sets `created_by`, `created_at`, `entry_no` and both hashes, whatever the app sends. Adjustments correct only issue and return entries, and the newest agreed one wins. The person who creates an entry still confirms it with a separate row. Users can change only `name`, `phone` and `language` on a profile, and only the description, dates, status and archive time on a job; a wastage or purity change needs a new job. ARCHITECTURE.md data model updated to match.
**Files:**
- `supabase/migrations/20261208120000_init.sql`: types, tables, triggers, views, `verify_job_chain`, privileges, row level security
- `docs/ARCHITECTURE.md`: data model lines updated for the decisions above
- `docs/BUILD_LOG.md`: this entry
**How to check:** Applied the migration to a throwaway local Postgres 18 with a temporary auth stub (the committed tests and stub come in step 2). Demo job: fine 45800 / 43693 / 504; job_balances: issued 45800, returned 44197, loss 1603, allowance 1374, excess 229, within_allowance false. `verify_job_chain` on a clean chain returned 0 rows. `update ledger_entries …`: "ERROR: ledger_entries is append-only: UPDATE is not allowed". With the trigger disabled, entry #2 was changed to 49000 mg; `verify_job_chain` then returned entry 2: "changed after it was saved". Logged in as an outsider: 0 entries, jobs, balances and profiles visible.
**Learned:** A *trigger* is a function Postgres runs automatically on every insert, update or delete; here one fills in the hash and another refuses changes. A *generated column* (`fine_mg`) is computed by the database from other columns and can't be written by anyone. *Row level security* adds an automatic WHERE to every query, based on who is logged in (`auth.uid()`). A *security definer* function runs with its owner's rights, which lets the RLS helpers read jobs without RLS checking itself in a loop. A *security_invoker* view runs with the reader's rights, so RLS still applies through it.
**Problems:** None in the migration. The scratch smoke-test script needed two fixes (a VALUES list typo, and roles that already existed because roles are shared across the whole Postgres server); the committed stub in step 2 will create roles only if they don't exist.

### 2026-12-03 23:28 · App · Android debug build confirmed
**What:** `flutter build apk --debug` now succeeds on Hemesh's machine and produces `app/build/app/outputs/flutter-apk/app-debug.apk` (158.5 MB, debug build). Getting there took three machine fixes and no code changes.
**Why:** The Day 1 goal is an app that builds for both Android and web; the web build already passed. Each failure was fixed on the machine, as CLAUDE.md asks, instead of changing build files. Rejected: setting `ndkVersion` to the installed r30 (Flutter expects its own version), and `kotlin.incremental=false` in `gradle.properties` (hides the drive problem instead of removing it).
**Files:**
- `docs/BUILD_LOG.md`: this entry (no code changed)
**How to check:** `flutter build apk --debug` in Hemesh's terminal: √ Built build\app\outputs\flutter-apk\app-debug.apk. The file exists, written 23:27.
**Learned:** An Android build needs three things from the Android SDK: the platform it compiles against (here Android SDK Platform 36), build tools, and the NDK, which Flutter uses for native code, in the exact version Flutter names (`flutter.ndkVersion`). Flutter keeps downloaded packages in one shared "pub cache" folder outside the project; the `PUB_CACHE` environment variable sets where it is.
**Problems:**
1. "Android sdkmanager did not install NDK 28.2.13676358 into D:\Android_SDK". Gradle's automatic download failed, and installing "NDK (Side by side)" in Android Studio gave the newest version (30.0.16248370) instead. Fixed by ticking Show Package Details in SDK Manager → SDK Tools and installing 28.2.13676358.
2. "java.nio.file.FileAlreadyExistsException: D:\Android_SDK\.temp\PackageOperation01\…" while installing Android SDK Platform 36. Gradle and Android Studio were installing into the same temp folder at once. The platform finished installing through Android Studio; the build was then re-run with nothing installing in the background.
3. "Could not close incremental caches in …\build\shared_preferences_android\kotlin\…" (and the same for url_launcher_android). The package cache was on C: and the project on D:; Kotlin's incremental compiler cannot store a C: path relative to a D: folder. Fixed by setting `PUB_CACHE=D:\PubCache` for the user, reopening the terminal, then `flutter clean` and `flutter pub get`.
4. Earlier, from Claude's shell only: "Unable to establish loopback connection". Claude's command sandbox blocks Gradle's local connection, so Android builds are run in Hemesh's own terminal.

### 2026-12-03 22:21 · App · Day 1 checks and web build
**What:** Ran the full checks on the finished Day 1 app: analyze, all tests and a release web build all pass. A debug Android build was also tried from Claude's shell and failed there (see Problems).
**Why:** These are the definition-of-done checks in CLAUDE.md, plus proof that the shared code compiles for the web (no `dart:io` in shared code).
**Files:**
- `docs/BUILD_LOG.md`: this entry (no code changed in this step)
**How to check:** `flutter analyze`: No issues found. `flutter test`: 89 passed (80 weight engine, 3 localisation, 6 app widget tests). `flutter build web`: √ Built build\web (59.1 s; "Wasm dry run succeeded"). `flutter build apk --debug`: failed in Claude's shell, not yet run in Hemesh's own terminal.
**Learned:** `flutter build web` compiles the Dart code to JavaScript in `app/build/web`, a folder of static files any web host can serve. Icon fonts are "tree-shaken": only the icons the app uses are kept (Material Icons went from 1.6 MB to 2 KB).
**Problems:** `flutter build apk --debug` failed after 536 s with "java.io.IOException: Unable to establish loopback connection". Gradle could not open a local network connection to itself, most likely because Claude's command sandbox blocks it. To check, run the same command in a normal terminal; if it fails there too, a firewall or antivirus is blocking Java's local connections.

### 2026-12-03 22:09 · App · Theme, router, login and role home screens
**What:** Replaced the counter app. It now opens on a login screen with two big buttons, "Try as Jeweller" and "Try as Karigar", each leading to a placeholder home screen with a Log out button. Added a gold theme with large text and buttons at least 56 px tall. The sample counter test is deleted and replaced by widget tests for the new screens.
**Why:** This is the skeleton every later feature plugs into. The jeweller's home sits in `features/jobs/` because it will become the job list. The counter test was deleted in this step, not the next, because replacing `main.dart` makes it fail. No Supabase yet, so the buttons just navigate.
**Files:**
- `app/lib/main.dart`: starts the app inside a Riverpod `ProviderScope`; sets the theme, router and the three languages
- `app/lib/core/theme.dart`: gold colour scheme, larger text, big filled buttons, 56 px minimum touch size
- `app/lib/core/router.dart`: `AppRoutes` path names and `routerProvider` (go_router with `/`, `/jeweller`, `/karigar`)
- `app/lib/features/login/login_screen.dart`: app name, tagline, two demo role buttons
- `app/lib/features/jobs/jeweller_home_screen.dart`: jeweller placeholder home
- `app/lib/features/karigar/karigar_home_screen.dart`: karigar placeholder home
- `app/test/app_test.dart`: widget tests for the login buttons (text and ≥ 56 px height), both role screens, Log out, and starting in Kannada and Hindi
- `app/test/widget_test.dart`: deleted (sample counter test)
**How to check:** `flutter analyze`: No issues found. `flutter test`: 89 passed.
**Learned:** A `StatelessWidget` only shows what it is given and has no data of its own that changes; all three screens are stateless. A `StatefulWidget` keeps changing data (like the old counter). Riverpod's `ProviderScope` at the top of the app stores shared objects; `routerProvider` is one, and `ConsumerWidget` (a stateless widget that also gets `ref`) reads it with `ref.watch`. go_router maps paths like `/karigar` to screens, and `context.go('/karigar')` switches screens; on the web the path also shows in the address bar.
**Problems:** In Flutter 3.50 the Material widgets live in the `material_ui` package, and `flutter_localizations`' `GlobalMaterialLocalizations` is deprecated. Used `GlobalMaterialLocalizations.delegates` from `material_ui` so that Material's built-in text (tooltips, dates) has Kannada and Hindi. A test now checks that the app starts in both.

### 2026-12-03 22:06 · App · Localisation for English, Kannada and Hindi
**What:** Set up Flutter's built-in localisation. The 8 strings needed for the login and home screens are in `app_en.arb`. `app_kn.arb` and `app_hi.arb` hold the same English text as placeholders for teammates to translate. Added tests that all three languages load.
**Why:** CLAUDE.md requires every user-facing string to go through localisation files. Doing this before the first screen means no hard-coded text ever goes in. The built-in `flutter gen-l10n` tool is used, not build_runner, as CLAUDE.md asks.
**Files:**
- `app/l10n.yaml`: where the ARB files are and what to call the generated class; `nullable-getter: false` makes `AppLocalizations.of(context)` never null
- `app/lib/l10n/app_en.arb`: English strings, each with a description for translators (the template)
- `app/lib/l10n/app_kn.arb`, `app/lib/l10n/app_hi.arb`: Kannada and Hindi (English placeholders for now)
- `app/lib/l10n/app_localizations*.dart`: generated from the ARB files by `flutter pub get`; never edit by hand
- `app/pubspec.yaml`: `generate: true` turns the generator on
- `app/analysis_options.yaml`: excludes the generated files from `flutter analyze`
- `app/test/l10n_test.dart`: checks the three languages are supported and have the login text
**How to check:** `flutter analyze`: No issues found. `flutter test`: 84 passed.
**Learned:** An ARB file is JSON: one key per string, and in the English template a matching `@key` entry describing it. Flutter turns the keys into a Dart class, so a widget writes `AppLocalizations.of(context).tryAsJeweller` and gets the text in the phone's language. A missing key or a typo then becomes a compile error, not a blank button.
**Problems:** `flutter analyze` showed 2 infos in the generated file: "'GlobalMaterialLocalizations' is deprecated … Use GlobalMaterialLocalizations from package:material_ui". The generator in Flutter 3.50 still writes the old import; fixed by excluding the generated files from analysis rather than editing them.

### 2026-12-03 22:04 · App · Weight engine tests
**What:** Added 80 unit tests for the weight engine. They cover good and bad typed weights, formatting, the rounding edge cases (43693.2 → 43693, 503.8 → 504, 0.5 → 1), stone weight, argument checks, several issues and returns, more back than issued, and the demo job's exact numbers (45800 / 44197 / 1603 / 1374 / 229, and 229 mg fine = 0.250 g of 22K).
**Why:** The weight engine is the part judges and karigars must be able to trust, and it must match the database's `job_balances` view. These tests share the demo numbers with the database tests.
**Files:**
- `app/test/weight_engine_test.dart`: unit tests for every function in `weight_engine.dart`
**How to check:** `flutter analyze`: No issues found. `flutter test`: 81 passed (80 engine + 1 sample counter test).
**Learned:** `flutter test` runs every `*_test.dart` file under `test/`. `group()` collects related tests under one name, `test()` is one check, and `expect(actual, matcher)` fails the test if they differ. `throwsArgumentError` and `isNull` are matchers, ready-made checks for common cases. Building tests in a loop over a map (input → expected) keeps long lists of cases short.
**Problems:** —

### 2026-12-03 22:02 · App · Weight engine
**What:** Added the weight engine: parsing typed weights to milligrams, formatting milligrams as grams, fine gold, fine-to-gross, value in paise, wastage allowance, and `reconcile()` for a whole job. Everything uses whole numbers; there is no `double` anywhere.
**Why:** All gold arithmetic sits in one small file so it can be tested completely and kept identical to the database's `job_balances` view. `parseGramsToMg` returns `null` for bad input instead of throwing, because that is simpler to use in a form field. A comma is read as the decimal point ("47,700" = 47.700 g). A thousands separator was rejected, because no single weighing reaches 1 kg here.
**Files:**
- `app/lib/core/weight_engine.dart`: parseGramsToMg, formatMg, fineMg, fineToGrossMg, valuePaise, allowanceMg, WeightLine, Reconciliation, reconcile
**How to check:** `flutter analyze`: No issues found. `flutter test`: 1 passed (the engine's own tests come in the next step).
**Learned:** Dart's `~/` divides two whole numbers and drops the remainder, so adding half the divisor first (`+ 500` before `~/ 1000`) gives round-half-up. On the web, Dart's `int` is a JavaScript number, which is exact only up to about 9 × 10^15, so typed weights are limited to 7 digits of grams. A `class` with `final` fields and a `const` constructor is an immutable value, a common Dart pattern for results like `Reconciliation`.
**Problems:** —
**Decision:** Reconcile rules fixed as: fine gold is rounded per line, then summed; excess = loss − allowance, never below 0; withinAllowance = loss ≤ allowance; looksWrong = more fine gold returned than issued. Added to ARCHITECTURE.md so the Backend session's `job_balances` view uses the same rules.

### 2026-12-03 22:01 · App · Core packages added
**What:** Added `flutter_riverpod` 3.5.0, `go_router` 18.1.5, `supabase_flutter` 2.18.3, `intl` 0.20.3 and `flutter_localizations` (from the Flutter SDK) with `flutter pub add`.
**Why:** These are the packages listed in ARCHITECTURE.md for state, navigation, backend and three languages. Scale reading, audio and UPI packages wait until their features are built.
**Files:**
- `app/pubspec.yaml`: the five new dependencies
- `app/pubspec.lock`: exact versions of these packages and everything they depend on
**How to check:** `flutter analyze`: No issues found. `flutter test`: 1 passed.
**Learned:** `flutter pub add` writes the package into `pubspec.yaml` and downloads it. A package from pub.dev gets a version range like `^3.5.0` (any 3.x from 3.5.0 up); `flutter_localizations` ships with Flutter, so it is written as `sdk: flutter` instead of a version.
**Problems:** —

### 2026-12-03 21:58 · App · Flutter project created in app/
**What:** Created the Flutter project with `flutter create --org com.igniteex --project-name fairgram --platforms android,web app`. It is still the sample counter app. Added `env.json` to `app/.gitignore` so local Supabase settings can never be committed.
**Why:** Android and web are the only two targets we need; leaving out iOS and desktop keeps the project smaller. The org gives the Android package id `com.igniteex.fairgram`.
**Files:**
- `app/pubspec.yaml`: project name, Dart SDK version, dependencies
- `app/lib/main.dart`: sample counter app (replaced in a later step)
- `app/test/widget_test.dart`: sample counter test (deleted in a later step)
- `app/android/`: Android project (Gradle build files, manifest, launcher icons)
- `app/web/`: web entry page, icons and manifest
- `app/analysis_options.yaml`: lint rules used by `flutter analyze`
- `app/.gitignore`: build output, IDE files and `env.json` stay out of Git
- `app/.metadata`, `app/README.md`, `app/pubspec.lock`: generated by `flutter create`
**How to check:** `flutter analyze`: No issues found. `flutter test`: 1 passed (Counter increments smoke test).
**Learned:** `pubspec.yaml` is a Flutter project's manifest: its name, the packages it uses and its assets. `pubspec.lock` records the exact versions installed, so it is committed for apps. `lib/` holds the Dart code and `test/` holds the tests.
**Problems:** —

### 2026-12-03 21:30 · Setup · Planning documents added
**What:** Added CLAUDE.md (rules for every session), docs/ARCHITECTURE.md (structure and day plan), docs/PROGRESS.md (daily status) and this log.
**Why:** One developer, first Flutter project, 10 days: written rules keep every Claude session consistent, and the log keeps a full record to learn from and to show judges.
**Files:**
- `CLAUDE.md`: units, product rules, Flutter conventions, commit and documentation rules, definition of done
- `docs/ARCHITECTURE.md`: demo flow, repo layout, packages, data model, agents, testing, day plan
- `docs/PROGRESS.md`: short end-of-day status
- `docs/BUILD_LOG.md`: this file
**How to check:** files present in the repo on GitHub.
**Learned:** —
**Problems:** Flutter SDK download through VS Code failed; installed manually from the zip and added to the user PATH instead.
**Decision:** Build with the Claude Code desktop app (Code tab) on Windows, with an App session (app/) and a Backend session (supabase/, .github/) working in the main folder, no worktrees.
