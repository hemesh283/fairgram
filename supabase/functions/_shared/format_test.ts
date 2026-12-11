// npx deno test supabase/functions/_shared/

import { assertEquals, assertThrows } from "jsr:@std/assert@1";
import {
  decimalsIn,
  formatBp,
  formatMg,
  isLanguage,
  normaliseDigits,
  numbersNotGiven,
  purityLabel,
} from "./format.ts";

// The same examples as formatMg in app/test/weight_engine_test.dart.
Deno.test("formatMg: always 3 decimals, like the app", () => {
  assertEquals(formatMg(47700), "47.700 g");
  assertEquals(formatMg(550), "0.550 g");
  assertEquals(formatMg(1), "0.001 g");
  assertEquals(formatMg(0), "0.000 g");
  assertEquals(formatMg(50000), "50.000 g");
});

Deno.test("formatMg: keeps a minus sign, like the app", () => {
  assertEquals(formatMg(-229), "-0.229 g");
  assertEquals(formatMg(-1603), "-1.603 g");
});

Deno.test("formatMg: demo job numbers", () => {
  assertEquals(formatMg(45800), "45.800 g");
  assertEquals(formatMg(44197), "44.197 g");
  assertEquals(formatMg(1603), "1.603 g");
  assertEquals(formatMg(1374), "1.374 g");
  assertEquals(formatMg(229), "0.229 g");
});

Deno.test("formatMg: refuses anything but whole milligrams", () => {
  assertThrows(() => formatMg(1.5));
  assertThrows(() => formatMg(Number.NaN));
});

Deno.test("formatBp and purityLabel", () => {
  assertEquals(formatBp(300), "3.00%");
  assertEquals(formatBp(250), "2.50%");
  assertEquals(formatBp(5), "0.05%");
  assertThrows(() => formatBp(-1));
  assertEquals(purityLabel(916), "22K (916)");
  assertEquals(purityLabel(750), "18K (750)");
  assertEquals(purityLabel(585), "585 parts per thousand");
});

Deno.test("isLanguage: only en, kn, hi, ta", () => {
  assertEquals(["en", "kn", "hi", "ta"].every(isLanguage), true);
  assertEquals(isLanguage("fr"), false);
  assertEquals(isLanguage("toString"), false);
  assertEquals(isLanguage(undefined), false);
});

Deno.test("normaliseDigits: Kannada, Devanagari and Tamil digits", () => {
  assertEquals(normaliseDigits("೦.೨೨೯ ಗ್ರಾಂ"), "0.229 ಗ್ರಾಂ");
  assertEquals(normaliseDigits("४५.८००"), "45.800");
  assertEquals(normaliseDigits("௦.௨௨௯ கிராம்"), "0.229 கிராம்");
  assertEquals(normaliseDigits("௪௫.௮௦௦"), "45.800");
  assertEquals(normaliseDigits("௦௧௨௩௪௫௬௭௮௯"), "0123456789");
});

Deno.test("numbersNotGiven: Tamil digits are checked too", () => {
  const input = { excess: "0.229 g" };
  // The same number in Tamil digits is fine...
  assertEquals(numbersNotGiven(input, { text: "௦.௨௨௯ கிராம் கூடுதல்" }), []);
  // ...a worked-out one is caught.
  assertEquals(numbersNotGiven(input, { text: "௦.௨௫ கிராம்" }), ["0.25"]);
});

Deno.test("decimalsIn: trailing zeros don't matter", () => {
  assertEquals(decimalsIn("45.800 g and 3.00% and 0.229 g, 22K"), [
    "45.8",
    "3",
    "0.229",
  ]);
});

Deno.test("numbersNotGiven: repeats are fine, new numbers are caught", () => {
  const input = { excess: "0.229 g", wastage: "3.00%", issued: "45.800 g" };
  assertEquals(
    numbersNotGiven(input, { text: "Excess 0.229 g over 3% (45.8 g issued)." }),
    [],
  );
  // Kannada digits of a given number are fine.
  assertEquals(numbersNotGiven(input, { text: "೦.೨೨೯ ಗ್ರಾಂ" }), []);
  // A worked-out number is caught: 0.25 g of 22K was not given.
  assertEquals(
    numbersNotGiven(input, { text: "That is 0.25 g of 22K, about 1.5 g." }),
    ["0.25", "1.5"],
  );
  // Inside lists and nested objects too.
  assertEquals(
    numbersNotGiven(input, { options: [{ when_fair: "if 9.999 g" }] }),
    ["9.999"],
  );
});
