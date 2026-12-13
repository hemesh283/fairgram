// The sentence read-aloud speaks for one ledger entry, from a fixed template
// per language and entry kind. No AI and no maths writes it: the numbers
// come from the database and are only written out (formatMg, purityLabel).
//
// Numbers are written for speaking: grams without trailing zeros
// ("50.000 g" -> "50", "47.700 g" -> "47.7"), cut from formatMg's text, so
// no float maths. The job code's dash becomes a space ("A-214" -> "A 214"),
// so it isn't read as "minus".

import { formatMg, type Language, purityLabel } from "../_shared/format.ts";

export type EntryKind =
  | "issue"
  | "return_piece"
  | "return_scrap"
  | "adjustment"
  | "settlement"
  | "payment";

export type Role = "jeweller" | "karigar";

/**
 * The settlement choices, named as the app writes them at the start of a
 * settlement's note: "karigarReturnsGold" or "acceptWithReason: the reason"
 * (settlementNote in app/lib/data/supabase_repositories.dart).
 */
export const SETTLEMENT_CHOICES = [
  "karigarReturnsGold",
  "deductFromLabour",
  "acceptWithReason",
  "noExcess",
] as const;

export type SettlementChoice = typeof SETTLEMENT_CHOICES[number];

/** The choice a settlement's note starts with, or null when it has none. */
export function settlementChoiceOf(
  note: string | null,
): SettlementChoice | null {
  return SETTLEMENT_CHOICES.find((c) =>
    note === c || note?.startsWith(`${c}: `)
  ) ?? null;
}

/** One entry as the caller sees it (all whole numbers from the database). */
export type EntryFacts = {
  entryNo: number;
  jobCode: string;
  kind: EntryKind;
  grossMg: number | null;
  stoneMg: number;
  purityPpt: number | null;
  amountPaise: number | null;
  /** What was chosen, for a settlement; null for every other kind. */
  settlementChoice: SettlementChoice | null;
  /** From the entry_status view. */
  status: "pending" | "agreed" | "flagged";
  /** Who is asking. */
  callerRole: Role;
  /** Whether the caller has already confirmed or flagged it. */
  callerDecided: boolean;
};

/** "50.000 g" -> "50", "47.700 g" -> "47.7", "0.550 g" -> "0.55". */
export function spokenGrams(mg: number): string {
  return formatMg(mg).replace(/ g$/, "").replace(/\.?0+$/, "");
}

/** 125000 paise -> "1250", 1250 -> "12.50". Whole-number steps only. */
export function spokenRupees(paise: number): string {
  if (!Number.isSafeInteger(paise) || paise < 0) {
    throw new Error(`spokenRupees: ${paise} is not a whole number of paise`);
  }
  const rupees = Math.trunc(paise / 100);
  const rest = paise % 100;
  return rest === 0
    ? `${rupees}`
    : `${rupees}.${String(rest).padStart(2, "0")}`;
}

/** The karat from purityLabel ("22K (916)" -> "22"), or null for others. */
export function karatOf(ppt: number): string | null {
  return purityLabel(ppt).match(/^(\d+)K /)?.[1] ?? null;
}

type Words = {
  prefix(code: string, no: number): string;
  purity(karat: string | null, ppt: number): string;
  stones(s: string): string;
  issue(g: string, p: string, stones: string): string;
  returnPiece(g: string, p: string, stones: string): string;
  returnScrap(g: string, p: string): string;
  adjustment(g: string, p: string): string;
  settlement(r: string): string;
  settled: {
    karigarReturnsGold: string;
    deductFromLabour(r: string): string;
    /** The reason itself is not read: it can be in any language. */
    acceptWithReason: string;
    noExcess: string;
  };
  payment(r: string): string;
  agreed: string;
  flagged: string;
  waitingForYou: string;
  waitingFor: Record<Role, string>;
};

const WORDS: Record<Language, Words> = {
  en: {
    prefix: (c, n) => `Entry ${n} for job ${c}:`,
    purity: (k, ppt) => k ? `${k} carat` : `purity ${ppt}`,
    stones: (s) => `, including ${s} grams of stones`,
    issue: (g, p, st) => `${g} grams of ${p} gold issued${st}.`,
    returnPiece: (g, p, st) => `${g} grams of ${p} pieces returned${st}.`,
    returnScrap: (g, p) => `${g} grams of ${p} scrap returned.`,
    adjustment: (g, p) =>
      `correction to an earlier entry, ${g} grams of ${p} gold.`,
    settlement: (r) => `settlement of ${r} rupees.`,
    settled: {
      karigarReturnsGold:
        "settlement, the karigar will return the extra gold to the jeweller.",
      deductFromLabour: (r) =>
        `settlement, ${r} rupees will be deducted from the labour payment.`,
      acceptWithReason:
        "settlement, the extra loss is accepted. The reason is written in the app.",
      noExcess: "settlement, there is no extra loss. Nothing is owed.",
    },
    payment: (r) => `labour payment of ${r} rupees.`,
    agreed: "Confirmed by both.",
    flagged: "Marked as wrong.",
    waitingForYou: "Waiting for your confirmation.",
    waitingFor: {
      jeweller: "Waiting for the jeweller's confirmation.",
      karigar: "Waiting for the karigar's confirmation.",
    },
  },
  kn: {
    prefix: (c, n) => `${c} ಕೆಲಸದ ನಮೂದು ${n}:`,
    purity: (k, ppt) => k ? `${k} ಕ್ಯಾರೆಟ್` : `${ppt} ಶುದ್ಧತೆಯ`,
    stones: (s) => `, ಇದರಲ್ಲಿ ${s} ಗ್ರಾಂ ಕಲ್ಲು ಸೇರಿದೆ`,
    issue: (g, p, st) => `${p} ಚಿನ್ನ ${g} ಗ್ರಾಂ ನೀಡಲಾಗಿದೆ${st}.`,
    returnPiece: (g, p, st) => `${p} ಆಭರಣ ${g} ಗ್ರಾಂ ಹಿಂತಿರುಗಿಸಲಾಗಿದೆ${st}.`,
    returnScrap: (g, p) => `${p} ತುಣುಕು ${g} ಗ್ರಾಂ ಹಿಂತಿರುಗಿಸಲಾಗಿದೆ.`,
    adjustment: (g, p) => `ಹಿಂದಿನ ನಮೂದಿಗೆ ತಿದ್ದುಪಡಿ, ${p} ಚಿನ್ನ ${g} ಗ್ರಾಂ.`,
    settlement: (r) => `${r} ರೂಪಾಯಿಗೆ ಇತ್ಯರ್ಥ.`,
    settled: {
      karigarReturnsGold: "ಇತ್ಯರ್ಥ, ಕಾರಿಗರ್ ಹೆಚ್ಚುವರಿ ಚಿನ್ನವನ್ನು ಜ್ಯುವೆಲರ್‌ಗೆ ಹಿಂತಿರುಗಿಸುತ್ತಾರೆ.",
      deductFromLabour: (r) => `ಇತ್ಯರ್ಥ, ಕೂಲಿಯಿಂದ ${r} ರೂಪಾಯಿ ಕಡಿತಗೊಳಿಸಲಾಗುತ್ತದೆ.`,
      acceptWithReason:
        "ಇತ್ಯರ್ಥ, ಹೆಚ್ಚುವರಿ ನಷ್ಟವನ್ನು ಒಪ್ಪಿಕೊಳ್ಳಲಾಗಿದೆ. ಕಾರಣವನ್ನು ಆ್ಯಪ್‌ನಲ್ಲಿ ಬರೆಯಲಾಗಿದೆ.",
      noExcess: "ಇತ್ಯರ್ಥ, ಹೆಚ್ಚುವರಿ ನಷ್ಟ ಇಲ್ಲ. ಏನೂ ಬಾಕಿ ಇಲ್ಲ.",
    },
    payment: (r) => `${r} ರೂಪಾಯಿ ಕೂಲಿ ಪಾವತಿ.`,
    agreed: "ಇಬ್ಬರೂ ಒಪ್ಪಿದ್ದಾರೆ.",
    flagged: "ತಪ್ಪು ಎಂದು ಗುರುತಿಸಲಾಗಿದೆ.",
    waitingForYou: "ನಿಮ್ಮ ದೃಢೀಕರಣಕ್ಕಾಗಿ ಕಾಯುತ್ತಿದೆ.",
    waitingFor: {
      jeweller: "ಜ್ಯುವೆಲರ್ ದೃಢೀಕರಣಕ್ಕಾಗಿ ಕಾಯುತ್ತಿದೆ.",
      karigar: "ಕಾರಿಗರ್ ದೃಢೀಕರಣಕ್ಕಾಗಿ ಕಾಯುತ್ತಿದೆ.",
    },
  },
  hi: {
    prefix: (c, n) => `काम ${c} की प्रविष्टि ${n}:`,
    purity: (k, ppt) => k ? `${k} कैरेट` : `${ppt} शुद्धता`,
    stones: (s) => `, जिसमें ${s} ग्राम नग शामिल हैं`,
    issue: (g, p, st) => `${g} ग्राम ${p} सोना दिया गया${st}।`,
    returnPiece: (g, p, st) => `${g} ग्राम ${p} के गहने वापस मिले${st}।`,
    returnScrap: (g, p) => `${g} ग्राम ${p} की छीलन वापस मिली।`,
    adjustment: (g, p) => `पिछली प्रविष्टि में सुधार, ${g} ग्राम ${p} सोना।`,
    settlement: (r) => `${r} रुपये में निपटान।`,
    settled: {
      karigarReturnsGold: "निपटान, कारीगर अतिरिक्त सोना ज्वैलर को लौटाएगा।",
      deductFromLabour: (r) => `निपटान, मज़दूरी से ${r} रुपये काटे जाएँगे।`,
      acceptWithReason:
        "निपटान, अतिरिक्त नुकसान स्वीकार किया गया है। कारण ऐप में लिखा है।",
      noExcess: "निपटान, कोई अतिरिक्त नुकसान नहीं है। कुछ भी बकाया नहीं है।",
    },
    payment: (r) => `${r} रुपये मज़दूरी का भुगतान।`,
    agreed: "दोनों ने पुष्टि की है।",
    flagged: "गलत के रूप में चिह्नित है।",
    waitingForYou: "आपकी पुष्टि की प्रतीक्षा है।",
    waitingFor: {
      jeweller: "ज्वैलर की पुष्टि की प्रतीक्षा है।",
      karigar: "कारीगर की पुष्टि की प्रतीक्षा है।",
    },
  },
  ta: {
    prefix: (c, n) => `வேலை ${c}, பதிவு ${n}:`,
    purity: (k, ppt) => k ? `${k} கேரட்` : `${ppt} தூய்மை`,
    stones: (s) => `, இதில் ${s} கிராம் கற்கள் அடங்கும்`,
    issue: (g, p, st) => `${p} தங்கம் ${g} கிராம் கொடுக்கப்பட்டது${st}.`,
    returnPiece: (g, p, st) => `${p} நகைகள் ${g} கிராம் திரும்ப வந்தன${st}.`,
    returnScrap: (g, p) => `${p} கழிவு ${g} கிராம் திரும்ப வந்தது.`,
    adjustment: (g, p) => `முந்தைய பதிவுக்குத் திருத்தம், ${p} தங்கம் ${g} கிராம்.`,
    settlement: (r) => `${r} ரூபாய்க்குத் தீர்வு.`,
    settled: {
      karigarReturnsGold:
        "தீர்வு, பொற்கொல்லர் கூடுதல் தங்கத்தை நகைக்கடைக்காரரிடம் திருப்பித் தருவார்.",
      deductFromLabour: (r) => `தீர்வு, கூலியிலிருந்து ${r} ரூபாய் கழிக்கப்படும்.`,
      acceptWithReason:
        "தீர்வு, கூடுதல் இழப்பு ஏற்றுக்கொள்ளப்பட்டது. காரணம் செயலியில் எழுதப்பட்டுள்ளது.",
      noExcess: "தீர்வு, கூடுதல் இழப்பு இல்லை. எதுவும் பாக்கி இல்லை.",
    },
    payment: (r) => `${r} ரூபாய் கூலி செலுத்தப்பட்டது.`,
    agreed: "இருவரும் ஒப்புக்கொண்டனர்.",
    flagged: "தவறு எனக் குறிக்கப்பட்டது.",
    waitingForYou: "உங்கள் உறுதிப்படுத்தலுக்காகக் காத்திருக்கிறது.",
    waitingFor: {
      jeweller: "நகைக்கடைக்காரரின் உறுதிப்படுத்தலுக்காகக் காத்திருக்கிறது.",
      karigar: "பொற்கொல்லரின் உறுதிப்படுத்தலுக்காகக் காத்திருக்கிறது.",
    },
  },
};

/** The sentence to speak for [e] in [language]. */
export function sentence(e: EntryFacts, language: Language): string {
  const w = WORDS[language];
  const code = e.jobCode.replace(/-/g, " ");

  const grams = () => spokenGrams(need(e.grossMg, "grossMg"));
  const purity = () => {
    const ppt = need(e.purityPpt, "purityPpt");
    return w.purity(karatOf(ppt), ppt);
  };
  const stones = () => e.stoneMg > 0 ? w.stones(spokenGrams(e.stoneMg)) : "";
  const rupees = () => spokenRupees(need(e.amountPaise, "amountPaise"));

  let body: string;
  switch (e.kind) {
    case "issue":
      body = w.issue(grams(), purity(), stones());
      break;
    case "return_piece":
      body = w.returnPiece(grams(), purity(), stones());
      break;
    case "return_scrap":
      body = w.returnScrap(grams(), purity());
      break;
    case "adjustment":
      body = w.adjustment(grams(), purity());
      break;
    case "settlement":
      // What was agreed, not just an amount: most choices have no rupees.
      body = e.settlementChoice === null
        ? w.settlement(rupees())
        : e.settlementChoice === "deductFromLabour"
        ? w.settled.deductFromLabour(rupees())
        : w.settled[e.settlementChoice];
      break;
    case "payment":
      body = w.payment(rupees());
      break;
  }

  const other: Role = e.callerRole === "jeweller" ? "karigar" : "jeweller";
  const status = e.status === "agreed"
    ? w.agreed
    : e.status === "flagged"
    ? w.flagged
    : e.callerDecided
    ? w.waitingFor[other]
    : w.waitingForYou;

  return `${w.prefix(code, e.entryNo)} ${body} ${status}`;
}

function need(value: number | null, field: string): number {
  if (value === null) throw new Error(`entry has no ${field}`);
  return value;
}
