// npx deno test supabase/functions/_shared/

import { assertEquals, assertRejects, assertThrows } from "jsr:@std/assert@1";
import { AgentError, askLyzr, LYZR_CHAT_URL, parseAgentReply } from "./lyzr.ts";
import { fakeLyzr } from "./test_helpers.ts";

const CALL = {
  apiKey: "test-key",
  agentId: "agent-1",
  userId: "user-1",
  message: '{"a":1}',
};

Deno.test("askLyzr: sends what Lyzr's docs ask for", async () => {
  const lyzr = fakeLyzr({ text: "ok" });
  const reply = await askLyzr(CALL, lyzr.fetchFn);

  assertEquals(reply, { text: "ok" });
  assertEquals(lyzr.calls.length, 1);
  const call = lyzr.calls[0];
  assertEquals(call.url, LYZR_CHAT_URL);
  assertEquals(call.init.method, "POST");
  const headers = call.init.headers as Record<string, string>;
  assertEquals(headers["x-api-key"], "test-key");
  assertEquals(headers["Content-Type"], "application/json");
  assertEquals(call.body.user_id, "user-1");
  assertEquals(call.body.agent_id, "agent-1");
  assertEquals(call.body.message, '{"a":1}');
  assertEquals(call.body.session_id.startsWith("agent-1-"), true);
});

Deno.test("askLyzr: a new session every call", async () => {
  const lyzr = fakeLyzr({ text: "ok" });
  await askLyzr(CALL, lyzr.fetchFn);
  await askLyzr(CALL, lyzr.fetchFn);
  assertEquals(
    lyzr.calls[0].body.session_id === lyzr.calls[1].body.session_id,
    false,
  );
});

Deno.test("askLyzr: an error status from Lyzr is a 502", async () => {
  const lyzr = fakeLyzr(() => new Response("bad key", { status: 401 }));
  const e = await assertRejects(() => askLyzr(CALL, lyzr.fetchFn), AgentError);
  assertEquals(e.status, 502);
  assertEquals(e.message, "The AI service answered with an error (401)");
});

Deno.test("askLyzr: no connection is a 502", async () => {
  const e = await assertRejects(
    () => askLyzr(CALL, () => Promise.reject(new TypeError("dns"))),
    AgentError,
  );
  assertEquals(e.status, 502);
  assertEquals(e.message, "Could not reach the AI service");
});

Deno.test("askLyzr: too slow is a 502", async () => {
  // A fetch that only ends when it is aborted.
  const slow = (_: unknown, init?: RequestInit) =>
    new Promise<Response>((_, reject) => {
      init!.signal!.addEventListener(
        "abort",
        () => reject(init!.signal!.reason),
      );
    });
  const e = await assertRejects(() => askLyzr(CALL, slow, 10), AgentError);
  assertEquals(e.message, "The AI service took too long to answer");
});

Deno.test("askLyzr: a body that isn't JSON is a 502", async () => {
  const lyzr = fakeLyzr(() => new Response("<html>", { status: 200 }));
  const e = await assertRejects(() => askLyzr(CALL, lyzr.fetchFn), AgentError);
  assertEquals(e.message, "The AI service sent a reply that is not JSON");
});

Deno.test("parseAgentReply: JSON text, fenced JSON or an object", () => {
  assertEquals(parseAgentReply('{"text":"hi"}'), { text: "hi" });
  assertEquals(parseAgentReply('```json\n{"text":"hi"}\n```'), { text: "hi" });
  assertEquals(parseAgentReply({ text: "hi" }), { text: "hi" });
});

Deno.test("parseAgentReply: plain text, arrays and nothing are refused", () => {
  for (const bad of ["Here is your answer", "[1,2]", "null", undefined, 42]) {
    const e = assertThrows(() => parseAgentReply(bad), AgentError);
    assertEquals(e.status, 502);
  }
});
