// read-aloud with a fake database, a fake voice bucket and a fake Sarvam:
//   npx deno test supabase/functions/read-aloud/

import { assert, assertEquals, assertMatch } from "jsr:@std/assert@1";
import type { Language } from "../_shared/format.ts";
import {
  type Fetch,
  runReadAloud,
  SARVAM_MODEL,
  SARVAM_TTS_URL,
  type VoiceDb,
  type VoiceStore,
} from "./read_aloud.ts";
import {
  type EntryFacts,
  karatOf,
  sentence,
  SETTLEMENT_CHOICES,
  settlementChoiceOf,
  spokenGrams,
  spokenRupees,
} from "./speech.ts";

const ENTRY_ID = "00000000-0000-0000-0000-0000000e0001";
const KEY = "sk_test_secret_sarvam_key_123";

// --- the sentences -----------------------------------------------------------

const ISSUE: EntryFacts = {
  entryNo: 1,
  jobCode: "A-214",
  kind: "issue",
  grossMg: 50000,
  stoneMg: 0,
  purityPpt: 916,
  amountPaise: null,
  settlementChoice: null,
  status: "pending",
  callerRole: "karigar",
  callerDecided: false,
};
const PIECES: EntryFacts = {
  ...ISSUE,
  entryNo: 2,
  kind: "return_piece",
  grossMg: 47700,
  stoneMg: 1200,
  status: "agreed",
};
const SCRAP: EntryFacts = {
  ...ISSUE,
  entryNo: 3,
  kind: "return_scrap",
  grossMg: 550,
  status: "flagged",
};
const ADJUSTMENT: EntryFacts = {
  ...ISSUE,
  entryNo: 4,
  kind: "adjustment",
  grossMg: 600,
  callerDecided: true, // the karigar confirmed; the jeweller hasn't yet
};
const SETTLEMENT: EntryFacts = {
  ...ISSUE,
  entryNo: 5,
  kind: "settlement",
  grossMg: null,
  purityPpt: null,
  amountPaise: 125050,
  status: "agreed",
};

const EXPECTED: Record<Language, string[]> = {
  en: [
    "Entry 1 for job A 214: 50 grams of 22 carat gold issued. Waiting for your confirmation.",
    "Entry 2 for job A 214: 47.7 grams of 22 carat pieces returned, including 1.2 grams of stones. Confirmed by both.",
    "Entry 3 for job A 214: 0.55 grams of 22 carat scrap returned. Marked as wrong.",
    "Entry 4 for job A 214: correction to an earlier entry, 0.6 grams of 22 carat gold. Waiting for the jeweller's confirmation.",
    "Entry 5 for job A 214: settlement of 1250.50 rupees. Confirmed by both.",
  ],
  kn: [
    "A 214 ಕೆಲಸದ ನಮೂದು 1: 22 ಕ್ಯಾರೆಟ್ ಚಿನ್ನ 50 ಗ್ರಾಂ ನೀಡಲಾಗಿದೆ. ನಿಮ್ಮ ದೃಢೀಕರಣಕ್ಕಾಗಿ ಕಾಯುತ್ತಿದೆ.",
    "A 214 ಕೆಲಸದ ನಮೂದು 2: 22 ಕ್ಯಾರೆಟ್ ಆಭರಣ 47.7 ಗ್ರಾಂ ಹಿಂತಿರುಗಿಸಲಾಗಿದೆ, ಇದರಲ್ಲಿ 1.2 ಗ್ರಾಂ ಕಲ್ಲು ಸೇರಿದೆ. ಇಬ್ಬರೂ ಒಪ್ಪಿದ್ದಾರೆ.",
    "A 214 ಕೆಲಸದ ನಮೂದು 3: 22 ಕ್ಯಾರೆಟ್ ತುಣುಕು 0.55 ಗ್ರಾಂ ಹಿಂತಿರುಗಿಸಲಾಗಿದೆ. ತಪ್ಪು ಎಂದು ಗುರುತಿಸಲಾಗಿದೆ.",
    "A 214 ಕೆಲಸದ ನಮೂದು 4: ಹಿಂದಿನ ನಮೂದಿಗೆ ತಿದ್ದುಪಡಿ, 22 ಕ್ಯಾರೆಟ್ ಚಿನ್ನ 0.6 ಗ್ರಾಂ. ಜ್ಯುವೆಲರ್ ದೃಢೀಕರಣಕ್ಕಾಗಿ ಕಾಯುತ್ತಿದೆ.",
    "A 214 ಕೆಲಸದ ನಮೂದು 5: 1250.50 ರೂಪಾಯಿಗೆ ಇತ್ಯರ್ಥ. ಇಬ್ಬರೂ ಒಪ್ಪಿದ್ದಾರೆ.",
  ],
  hi: [
    "काम A 214 की प्रविष्टि 1: 50 ग्राम 22 कैरेट सोना दिया गया। आपकी पुष्टि की प्रतीक्षा है।",
    "काम A 214 की प्रविष्टि 2: 47.7 ग्राम 22 कैरेट के गहने वापस मिले, जिसमें 1.2 ग्राम नग शामिल हैं। दोनों ने पुष्टि की है।",
    "काम A 214 की प्रविष्टि 3: 0.55 ग्राम 22 कैरेट की छीलन वापस मिली। गलत के रूप में चिह्नित है।",
    "काम A 214 की प्रविष्टि 4: पिछली प्रविष्टि में सुधार, 0.6 ग्राम 22 कैरेट सोना। ज्वैलर की पुष्टि की प्रतीक्षा है।",
    "काम A 214 की प्रविष्टि 5: 1250.50 रुपये में निपटान। दोनों ने पुष्टि की है।",
  ],
  ta: [
    "வேலை A 214, பதிவு 1: 22 கேரட் தங்கம் 50 கிராம் கொடுக்கப்பட்டது. உங்கள் உறுதிப்படுத்தலுக்காகக் காத்திருக்கிறது.",
    "வேலை A 214, பதிவு 2: 22 கேரட் நகைகள் 47.7 கிராம் திரும்ப வந்தன, இதில் 1.2 கிராம் கற்கள் அடங்கும். இருவரும் ஒப்புக்கொண்டனர்.",
    "வேலை A 214, பதிவு 3: 22 கேரட் கழிவு 0.55 கிராம் திரும்ப வந்தது. தவறு எனக் குறிக்கப்பட்டது.",
    "வேலை A 214, பதிவு 4: முந்தைய பதிவுக்குத் திருத்தம், 22 கேரட் தங்கம் 0.6 கிராம். நகைக்கடைக்காரரின் உறுதிப்படுத்தலுக்காகக் காத்திருக்கிறது.",
    "வேலை A 214, பதிவு 5: 1250.50 ரூபாய்க்குத் தீர்வு. இருவரும் ஒப்புக்கொண்டனர்.",
  ],
};

for (const language of ["en", "kn", "hi", "ta"] as const) {
  Deno.test(`speech: ${language}, every entry kind`, () => {
    const got = [ISSUE, PIECES, SCRAP, ADJUSTMENT, SETTLEMENT].map((e) =>
      sentence(e, language)
    );
    assertEquals(got, EXPECTED[language]);
  });
}

Deno.test("speech: labour payment, and waiting for the karigar", () => {
  const payment: EntryFacts = {
    ...SETTLEMENT,
    entryNo: 6,
    kind: "payment",
    amountPaise: 50000,
    status: "pending",
    callerRole: "jeweller",
    callerDecided: true,
  };
  assertEquals(
    sentence(payment, "en"),
    "Entry 6 for job A 214: labour payment of 500 rupees. Waiting for the karigar's confirmation.",
  );
  assertEquals(
    sentence(payment, "kn"),
    "A 214 ಕೆಲಸದ ನಮೂದು 6: 500 ರೂಪಾಯಿ ಕೂಲಿ ಪಾವತಿ. ಕಾರಿಗರ್ ದೃಢೀಕರಣಕ್ಕಾಗಿ ಕಾಯುತ್ತಿದೆ.",
  );
});

// Found on the phone (H7.3): "Karigar returns extra gold" was read as
// "settlement of 0 rupees".
Deno.test("speech: a settlement says what was chosen, in every language", () => {
  const spoken = (language: Language) =>
    SETTLEMENT_CHOICES.map((settlementChoice) =>
      sentence({
        ...SETTLEMENT,
        status: "pending",
        amountPaise: settlementChoice === "deductFromLabour" ? 183200 : 0,
        settlementChoice,
      }, language)
    );
  assertEquals(spoken("en"), [
    "Entry 5 for job A 214: settlement, the karigar will return the extra gold to the jeweller. Waiting for your confirmation.",
    "Entry 5 for job A 214: settlement, 1832 rupees will be deducted from the labour payment. Waiting for your confirmation.",
    "Entry 5 for job A 214: settlement, the extra loss is accepted. The reason is written in the app. Waiting for your confirmation.",
    "Entry 5 for job A 214: settlement, there is no extra loss. Nothing is owed. Waiting for your confirmation.",
  ]);
  assertEquals(
    spoken("kn")[0],
    "A 214 ಕೆಲಸದ ನಮೂದು 5: ಇತ್ಯರ್ಥ, ಕಾರಿಗರ್ ಹೆಚ್ಚುವರಿ ಚಿನ್ನವನ್ನು ಜ್ಯುವೆಲರ್‌ಗೆ ಹಿಂತಿರುಗಿಸುತ್ತಾರೆ. ನಿಮ್ಮ ದೃಢೀಕರಣಕ್ಕಾಗಿ ಕಾಯುತ್ತಿದೆ.",
  );
  for (const language of ["en", "kn", "hi", "ta"] as const) {
    const [gold, deduct, reason, none] = spoken(language);
    assert(deduct.includes("1832"));
    // Only the deduction has rupees; no other choice says "0 rupees".
    for (const s of [gold, reason, none]) {
      assert(!/(^|\s)0\s/.test(s), s);
      assert(!/rupee|ರೂಪಾಯಿ|रुपये|ரூபாய்/.test(s), s);
    }
    assertEquals(new Set([gold, deduct, reason, none]).size, 4);
  }
});

Deno.test("speech: the choice is read from the start of the note", () => {
  assertEquals(settlementChoiceOf("karigarReturnsGold"), "karigarReturnsGold");
  assertEquals(
    settlementChoiceOf("acceptWithReason: fine filigree"),
    "acceptWithReason",
  );
  assertEquals(settlementChoiceOf("noExcessive gold"), null);
  assertEquals(settlementChoiceOf("paid: noExcess"), null);
  assertEquals(settlementChoiceOf(null), null);
});

Deno.test("speech: grams without trailing zeros, cut from formatMg", () => {
  assertEquals(spokenGrams(50000), "50");
  assertEquals(spokenGrams(47700), "47.7");
  assertEquals(spokenGrams(550), "0.55");
  assertEquals(spokenGrams(45800), "45.8");
  assertEquals(spokenGrams(229), "0.229");
  assertEquals(spokenGrams(1000), "1");
  assertEquals(spokenGrams(10000), "10"); // the 0 of "10" stays
  assertEquals(spokenGrams(0), "0");
});

Deno.test("speech: rupees from paise, and purity", () => {
  assertEquals(spokenRupees(125000), "1250");
  assertEquals(spokenRupees(125050), "1250.50");
  assertEquals(spokenRupees(5), "0.05");
  assertEquals(karatOf(916), "22");
  assertEquals(karatOf(750), "18");
  assertEquals(karatOf(999), "24");
  assertEquals(karatOf(875), null);
  assertEquals(
    sentence({ ...ISSUE, purityPpt: 875 }, "en"),
    "Entry 1 for job A 214: 50 grams of purity 875 gold issued. Waiting for your confirmation.",
  );
});

// --- the request -------------------------------------------------------------

/** A tiny valid-looking WAV: "RIFF" and 40 more bytes. */
const WAV = new Uint8Array([0x52, 0x49, 0x46, 0x46, ...new Array(40).fill(0)]);
const WAV_BASE64 = btoa(String.fromCharCode(...WAV));

function fakeDb(
  entry: EntryFacts | null = ISSUE,
  caller: string | null = "k1",
) {
  const db: VoiceDb = {
    callerId: () => Promise.resolve(caller),
    entry: (id) => Promise.resolve(id === ENTRY_ID ? entry : null),
  };
  return db;
}

function fakeStore(options: { failUpload?: boolean } = {}) {
  const files = new Map<string, Uint8Array>();
  const signed: { path: string; seconds: number }[] = [];
  const store: VoiceStore = {
    signedUrl(path, seconds) {
      signed.push({ path, seconds });
      return Promise.resolve(
        files.has(path)
          ? `https://storage.test/sign/voice/${path}?token=t`
          : null,
      );
    },
    upload(path, wav) {
      if (options.failUpload) {
        return Promise.reject(new Error("storage is down"));
      }
      files.set(path, wav);
      return Promise.resolve();
    },
  };
  return { store, files, signed };
}

function fakeSarvam(answer: () => Response | Promise<Response>) {
  const calls: {
    url: string;
    headers: Headers;
    body: Record<string, unknown>;
  }[] = [];
  const fetchFn: Fetch = async (input, init) => {
    calls.push({
      url: String(input),
      headers: new Headers(init!.headers),
      body: JSON.parse(String(init!.body)),
    });
    return await answer();
  };
  return { fetchFn, calls };
}

const goodSarvam = () =>
  fakeSarvam(() => Response.json({ request_id: "r1", audios: [WAV_BASE64] }));

const body = (language: string = "kn") => ({ entryId: ENTRY_ID, language });

Deno.test("read-aloud: first time, Sarvam speaks the Kannada sentence", async () => {
  const sarvam = goodSarvam();
  const s = fakeStore();
  const res = await runReadAloud(
    { apiKey: KEY, fetchFn: sarvam.fetchFn },
    fakeDb(),
    s.store,
    "token",
    body("kn"),
  );

  assertEquals(res.status, 200);
  assertEquals(res.body.ok, true);
  assertEquals(res.body.cached, false);
  assertMatch(String(res.body.url), /^https:\/\/storage\.test\/sign\/voice\//);

  assertEquals(sarvam.calls.length, 1);
  const call = sarvam.calls[0];
  assertEquals(call.url, SARVAM_TTS_URL);
  assertEquals(call.headers.get("api-subscription-key"), KEY);
  assertEquals(call.body.text, EXPECTED.kn[0]);
  assertEquals(call.body.language_code, "kn-IN");
  assertEquals(call.body.model, SARVAM_MODEL);
  assertEquals(call.body.speaker, "chaitra_kn_narration");
  // The app sent no numbers: they came from the (fake) database.

  // Saved as <entryId>/<language>-<64 hex>.wav, and the link lasts 10 min.
  const [path] = [...s.files.keys()];
  assertMatch(path, new RegExp(`^${ENTRY_ID}/kn-[0-9a-f]{64}\\.wav$`));
  assertEquals(s.files.get(path), WAV);
  assertEquals(s.signed.at(-1), { path, seconds: 600 });
});

Deno.test("read-aloud: the same entry again is cached, Sarvam not asked", async () => {
  const sarvam = goodSarvam();
  const s = fakeStore();
  const env = { apiKey: KEY, fetchFn: sarvam.fetchFn };
  await runReadAloud(env, fakeDb(), s.store, "token", body("ta"));
  const again = await runReadAloud(env, fakeDb(), s.store, "token", body("ta"));

  assertEquals(again.status, 200);
  assertEquals(again.body.cached, true);
  assertEquals(sarvam.calls.length, 1);
  assertEquals(s.files.size, 1);
});

Deno.test("read-aloud: each language has its own voice and file", async () => {
  const sarvam = goodSarvam();
  const s = fakeStore();
  const env = { apiKey: KEY, fetchFn: sarvam.fetchFn };
  for (const l of ["en", "kn", "hi", "ta"]) {
    const res = await runReadAloud(env, fakeDb(), s.store, "token", body(l));
    assertEquals(res.status, 200);
  }
  assertEquals(
    sarvam.calls.map((c) => [c.body.language_code, c.body.speaker]),
    [
      ["en-IN", "ishita_en_numbers"],
      ["kn-IN", "chaitra_kn_narration"],
      ["hi-IN", "ishita_hi_numbers"],
      ["ta-IN", "vijay_ta_narration"],
    ],
  );
  assertEquals(
    sarvam.calls.map((c) => c.body.text),
    ["en", "kn", "hi", "ta"].map((l) => EXPECTED[l as Language][0]),
  );
  assertEquals(s.files.size, 4);
});

Deno.test("read-aloud: a status change is a new sentence and a new file", async () => {
  const sarvam = goodSarvam();
  const s = fakeStore();
  const env = { apiKey: KEY, fetchFn: sarvam.fetchFn };
  await runReadAloud(env, fakeDb(ISSUE), s.store, "token", body("en"));
  const after = await runReadAloud(
    env,
    fakeDb({ ...ISSUE, status: "agreed", callerDecided: true }),
    s.store,
    "token",
    body("en"),
  );
  assertEquals(after.body.cached, false);
  assertEquals(sarvam.calls.length, 2);
  assertEquals(s.files.size, 2);
});

Deno.test("read-aloud: 401 / 400 / 503 / 404, Sarvam never asked", async () => {
  const sarvam = goodSarvam();
  const s = fakeStore();
  const env = { apiKey: KEY, fetchFn: sarvam.fetchFn };
  const cases: [
    number,
    string,
    Promise<{ status: number; body: Record<string, unknown> }>,
  ][] = [
    [401, "Not logged in", runReadAloud(env, fakeDb(), s.store, null, body())],
    [
      401,
      "Not logged in",
      runReadAloud(env, fakeDb(ISSUE, null), s.store, "forged", body()),
    ],
    [
      400,
      "entryId must be an entry id",
      runReadAloud(env, fakeDb(), s.store, "token", {
        entryId: "1",
        language: "kn",
      }),
    ],
    [
      400,
      "language must be en, kn, hi or ta",
      runReadAloud(env, fakeDb(), s.store, "token", body("fr")),
    ],
    [
      400,
      "entryId must be an entry id",
      runReadAloud(env, fakeDb(), s.store, "token", null),
    ],
    [
      503,
      "Voice is not set up on the server",
      runReadAloud(
        { apiKey: undefined, fetchFn: sarvam.fetchFn },
        fakeDb(),
        s.store,
        "token",
        body(),
      ),
    ],
    // Someone else's entry: RLS hides it, so it looks like no entry.
    [
      404,
      "Entry not found",
      runReadAloud(env, fakeDb(null), s.store, "token", body()),
    ],
  ];
  for (const [status, error, result] of cases) {
    const res = await result;
    assertEquals(res.status, status);
    assertEquals(res.body, { error });
  }
  assertEquals(sarvam.calls.length, 0);
  assertEquals(s.files.size, 0);
});

Deno.test("read-aloud: Sarvam failures are a 502 with a plain message", async () => {
  const failures: [() => Response | Promise<Response>, string][] = [
    [
      () =>
        new Response(`{"error":{"message":"bad key ${KEY}"}}`, { status: 403 }),
      "The voice service answered with an error (403)",
    ],
    [
      () => new Response("oops", { status: 500 }),
      "The voice service answered with an error (500)",
    ],
    [
      () => new Response("not json"),
      "The voice service sent a reply that is not JSON",
    ],
    [() => Response.json({ audios: [] }), "The voice service sent no audio"],
    [
      () => Response.json({ request_id: "r" }),
      "The voice service sent no audio",
    ],
    [
      () => Response.json({ audios: ["%%%"] }),
      "The voice service sent audio we can't read",
    ],
    [
      () =>
        Response.json({
          audios: [btoa("not a wav file at all, just some text here....")],
        }),
      "The voice service sent audio we can't read",
    ],
    [
      () => Promise.reject(new TypeError("network down")),
      "Could not reach the voice service",
    ],
  ];
  for (const [answer, error] of failures) {
    const s = fakeStore();
    const res = await runReadAloud(
      { apiKey: KEY, fetchFn: fakeSarvam(answer).fetchFn },
      fakeDb(),
      s.store,
      "token",
      body(),
    );
    assertEquals(res.status, 502, error);
    assertEquals(res.body, { error });
    assertEquals(s.files.size, 0); // nothing saved
  }
});

Deno.test("read-aloud: the key never appears in an answer or a log line", async () => {
  const logged: string[] = [];
  const original = {
    error: console.error,
    warn: console.warn,
    log: console.log,
    info: console.info,
  };
  const capture = (...args: unknown[]) => {
    logged.push(
      args.map((a) =>
        a instanceof Error ? `${a.message} ${a.stack}` : String(a)
      ).join(" "),
    );
  };
  console.error =
    console.warn =
    console.log =
    console.info =
      capture;
  const answers: unknown[] = [];
  try {
    const runs = [
      // Sarvam refuses the key and echoes it back.
      {
        sarvam: fakeSarvam(() =>
          new Response(`bad key ${KEY}`, { status: 403 })
        ),
        store: fakeStore(),
      },
      // Saving fails after Sarvam answered: a 500.
      { sarvam: goodSarvam(), store: fakeStore({ failUpload: true }) },
      // Success.
      { sarvam: goodSarvam(), store: fakeStore() },
    ];
    for (const r of runs) {
      const res = await runReadAloud(
        { apiKey: KEY, fetchFn: r.sarvam.fetchFn },
        fakeDb(),
        r.store.store,
        "token",
        body(),
      );
      answers.push(res);
    }
  } finally {
    Object.assign(console, original);
  }
  assertEquals((answers[1] as { status: number }).status, 500);
  assertEquals((answers[1] as { body: unknown }).body, {
    error: "Voice failed",
  });
  assert(logged.length > 0, "the 500 is logged on the server");
  for (const line of [...logged, ...answers.map((a) => JSON.stringify(a))]) {
    assert(!line.includes(KEY), `the key leaked: ${line}`);
  }
});
