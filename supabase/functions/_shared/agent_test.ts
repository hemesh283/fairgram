// npx deno test supabase/functions/_shared/

import { assertEquals } from "jsr:@std/assert@1";
import { bearerToken, jsonResponse, sha256Hex } from "./agent.ts";

Deno.test("jsonResponse: UTF-8 is named, so Kannada survives", async () => {
  const res = jsonResponse(200, { text: "ಸೂಕ್ಷ್ಮ ಚಿನ್ನ" });
  assertEquals(
    res.headers.get("Content-Type"),
    "application/json; charset=utf-8",
  );
  assertEquals(res.headers.get("Access-Control-Allow-Origin"), "*");
  assertEquals(await res.json(), { text: "ಸೂಕ್ಷ್ಮ ಚಿನ್ನ" });
});

Deno.test("bearerToken: only a Bearer header gives a token", () => {
  assertEquals(bearerToken("Bearer abc.def"), "abc.def");
  assertEquals(bearerToken("bearer abc"), "abc");
  assertEquals(bearerToken("Basic abc"), null);
  assertEquals(bearerToken(null), null);
});

Deno.test("sha256Hex: 64 hex characters, known value", async () => {
  assertEquals(
    await sha256Hex("abc"),
    "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad",
  );
});
