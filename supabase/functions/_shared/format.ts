// Turning database numbers into the text the Lyzr agents are given, and
// checking that the agents' replies use only those numbers.
//
// No gold maths here. The numbers come from the database (job_balances);
// this file only writes them out, exactly like the app does.
//
// Folders that start with "_" are not deployed as functions. Supabase
// bundles this file into each function that imports it.

/**
 * Milligrams as grams with exactly 3 decimals: 47700 -> "47.700 g",
 * -229 -> "-0.229 g". The same as formatMg in
 * app/lib/core/weight_engine.dart; format_test.ts checks the same examples.
 */
export function formatMg(mg: number): string {
  if (!Number.isSafeInteger(mg)) {
    throw new Error(`formatMg: ${mg} is not a whole number of milligrams`);
  }
  const sign = mg < 0 ? "-" : "";
  const abs = Math.abs(mg);
  const grams = Math.trunc(abs / 1000);
  const rest = String(abs % 1000).padStart(3, "0");
  return `${sign}${grams}.${rest} g`;
}

/** Basis points as a percentage with 2 decimals: 300 -> "3.00%". */
export function formatBp(bp: number): string {
  if (!Number.isSafeInteger(bp) || bp < 0) {
    throw new Error(`formatBp: ${bp} is not a whole number of basis points`);
  }
  const whole = Math.trunc(bp / 100);
  const rest = String(bp % 100).padStart(2, "0");
  return `${whole}.${rest}%`;
}

/** Purity for people: 916 -> "22K (916)"; others as parts per thousand. */
export function purityLabel(ppt: number): string {
  const karat: Record<number, string> = { 999: "24K", 916: "22K", 750: "18K" };
  return karat[ppt] ? `${karat[ppt]} (${ppt})` : `${ppt} parts per thousand`;
}

export const LANGUAGES = {
  en: "English",
  kn: "Kannada",
  hi: "Hindi",
  ta: "Tamil",
} as const;
export type Language = keyof typeof LANGUAGES;

export function isLanguage(value: unknown): value is Language {
  return typeof value === "string" && Object.hasOwn(LANGUAGES, value);
}

/** Where each script's digit zero sits in Unicode. */
const DIGIT_ZEROS = [
  0x0966, // Devanagari ०
  0x0BE6, // Tamil ௦
  0x0CE6, // Kannada ೦
];

/**
 * Kannada (೦-೯), Devanagari (०-९) and Tamil (௦-௯) digits written as 0-9,
 * so the number guard sees "௦.௨௨௯" as "0.229".
 */
export function normaliseDigits(text: string): string {
  return text.replace(/[०-९௦-௯೦-೯]/g, (d) => {
    const code = d.charCodeAt(0);
    const zero = DIGIT_ZEROS.find((z) => code >= z && code <= z + 9)!;
    return String(code - zero);
  });
}

/**
 * Every number with a decimal point in [text], written the same way
 * whatever the trailing zeros: "45.800" and "45.8" both give "45.8",
 * "3.00" gives "3".
 */
export function decimalsIn(text: string): string[] {
  const found = normaliseDigits(text).match(/\d+\.\d+/g) ?? [];
  return found.map((n) => n.replace(/0+$/, "").replace(/\.$/, ""));
}

/** Every string inside [value] (an object, array or string), in order. */
export function stringsIn(value: unknown): string[] {
  if (typeof value === "string") return [value];
  if (Array.isArray(value)) return value.flatMap(stringsIn);
  if (value !== null && typeof value === "object") {
    return Object.values(value).flatMap(stringsIn);
  }
  return [];
}

/**
 * The decimal numbers in [reply] that were not in [input]. An empty list
 * means the reply only repeats numbers it was given.
 *
 * This is the "AI never calculates" guard: if an agent works out a weight
 * itself (say "0.25 g of 22K" from 0.229 g fine), that number is not in the
 * input and the reply is refused. Whole numbers (22K, 916, entry counts)
 * are not checked; every weight we send has a decimal point.
 */
export function numbersNotGiven(input: unknown, reply: unknown): string[] {
  const given = new Set(stringsIn(input).flatMap(decimalsIn));
  const extra = stringsIn(reply).flatMap(decimalsIn).filter((n) =>
    !given.has(n)
  );
  return [...new Set(extra)];
}
