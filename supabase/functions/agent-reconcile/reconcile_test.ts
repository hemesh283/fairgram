// agent-reconcile with a fake database and a mocked Lyzr reply:
//   npx deno test supabase/functions/agent-reconcile/

import { assertEquals } from "jsr:@std/assert@1";
import { runAgent } from "../_shared/agent.ts";
import {
  CALLER,
  DEMO_BALANCE,
  fakeDb,
  fakeLyzr,
  JOB_ID,
} from "../_shared/test_helpers.ts";
import { reconcileSpec } from "./reconcile.ts";

const GOOD = {
  text: "45.800 g of fine gold was issued and 44.197 g came back. " +
    "The loss is 1.603 g, which is 0.229 g more than the agreed 3%.",
};

function env(fetchFn: ReturnType<typeof fakeLyzr>["fetchFn"]) {
  return { apiKey: "test-key", agentId: "agent-reconcile-1", fetchFn };
}

const run = (
  db: ReturnType<typeof fakeDb>["db"],
  lyzr: ReturnType<typeof fakeLyzr>,
  body: unknown = { jobId: JOB_ID, language: "kn" },
  token: string | null = "token",
) => runAgent(reconcileSpec, env(lyzr.fetchFn), db, token, body);

Deno.test("reconcile: demo job, numbers written like formatMg", async () => {
  const fake = fakeDb();
  const lyzr = fakeLyzr(GOOD);
  const res = await run(fake.db, lyzr);

  assertEquals(res.status, 200);
  assertEquals(res.body.ok, true);
  assertEquals(res.body.cached, false);
  assertEquals(res.body.content, GOOD);

  const input = JSON.parse(lyzr.calls[0].body.message);
  assertEquals(input.language, "Kannada (kn)");
  assertEquals(input.job_code, "A-214");
  assertEquals(input.purity, "22K (916)");
  assertEquals(input.agreed_wastage, "3.00%");
  assertEquals(input.issued_fine_gold, "45.800 g");
  assertEquals(input.returned_fine_gold, "44.197 g");
  assertEquals(input.loss_fine_gold, "1.603 g");
  assertEquals(input.allowance_fine_gold, "1.374 g");
  assertEquals(input.excess_fine_gold, "0.229 g");
  assertEquals(input.within_allowance, false);
  assertEquals(input.entries_waiting_for_confirmation, 0);
  assertEquals(lyzr.calls[0].body.user_id, CALLER);

  // Saved once, with a 64-character fingerprint.
  assertEquals(fake.notes.length, 1);
  assertEquals(fake.notes[0].kind, "reconcile");
  assertEquals(fake.notes[0].language, "kn");
  assertEquals(fake.notes[0].inputHash.length, 64);
});

Deno.test("reconcile: same numbers again reuse the saved answer", async () => {
  const fake = fakeDb();
  const lyzr = fakeLyzr(GOOD);
  await run(fake.db, lyzr);
  const again = await run(fake.db, lyzr);

  assertEquals(again.status, 200);
  assertEquals(again.body.cached, true);
  assertEquals(again.body.content, GOOD);
  assertEquals(lyzr.calls.length, 1); // Lyzr asked only once
  assertEquals(fake.notes.length, 1);
});

Deno.test("reconcile: another language is a new answer", async () => {
  const fake = fakeDb();
  const lyzr = fakeLyzr(GOOD);
  await run(fake.db, lyzr);
  const en = await run(fake.db, lyzr, { jobId: JOB_ID, language: "en" });
  assertEquals(en.body.cached, false);
  assertEquals(lyzr.calls.length, 2);
});

Deno.test("reconcile: Tamil is asked for and saved as Tamil", async () => {
  const fake = fakeDb();
  const lyzr = fakeLyzr({ text: "௦.௨௨௯ g சுத்தத் தங்கம் சேதாரத்தை விட அதிகம்." });
  const res = await run(fake.db, lyzr, { jobId: JOB_ID, language: "ta" });

  assertEquals(res.status, 200);
  const input = JSON.parse(lyzr.calls[0].body.message);
  assertEquals(input.language, "Tamil (ta)");
  assertEquals(fake.notes[0].language, "ta");
});

Deno.test("reconcile: a Tamil reply with a worked-out number is refused", async () => {
  const fake = fakeDb();
  const lyzr = fakeLyzr({ text: "நீங்கள் ௦.௨௫ g தர வேண்டும்." });
  const res = await run(fake.db, lyzr, { jobId: JOB_ID, language: "ta" });

  assertEquals(res.status, 502);
  assertEquals(fake.notes.length, 0);
});

Deno.test("reconcile: a flag or new numbers ask Lyzr again", async () => {
  const fake = fakeDb();
  // No numbers in this reply, so it fits every balance below.
  const lyzr = fakeLyzr({ text: "The gold is explained in plain words." });
  await run(fake.db, lyzr);

  fake.setCounts({ agreed: 3, waiting: 0, flagged: 1 });
  const flagged = await run(fake.db, lyzr);
  assertEquals(flagged.body.cached, false);

  fake.setBalance({ ...DEMO_BALANCE, excessMg: 0, withinAllowance: true });
  const changed = await run(fake.db, lyzr);
  assertEquals(changed.body.cached, false);

  assertEquals(lyzr.calls.length, 3);
  assertEquals(fake.notes.length, 3);
});

Deno.test("reconcile: a reply with a worked-out number is refused", async () => {
  const fake = fakeDb();
  const lyzr = fakeLyzr({ text: "You owe 0.25 g of 22K gold." });
  const res = await run(fake.db, lyzr);

  assertEquals(res.status, 502);
  assertEquals(
    res.body.error,
    "The AI reply used numbers that are not in the record, so it was not shown",
  );
  assertEquals(fake.notes.length, 0); // nothing saved
});

Deno.test("reconcile: a reply in the wrong shape is refused", async () => {
  for (const bad of ["Just some words", { explanation: "x" }, { text: "  " }]) {
    const fake = fakeDb();
    const res = await run(fake.db, fakeLyzr(bad));
    assertEquals(res.status, 502);
    assertEquals(typeof res.body.error, "string");
    assertEquals(res.body.content, undefined);
    assertEquals(fake.notes.length, 0);
  }
});

Deno.test("reconcile: Lyzr down is a clear error, nothing invented", async () => {
  const fake = fakeDb();
  const lyzr = fakeLyzr(() => new Response("oops", { status: 500 }));
  const res = await run(fake.db, lyzr);
  assertEquals(res, {
    status: 502,
    body: { error: "The AI service answered with an error (500)" },
  });
  assertEquals(fake.notes.length, 0);
});

Deno.test("reconcile: login, job and request checks", async () => {
  const lyzr = fakeLyzr(GOOD);

  const noToken = await run(fakeDb().db, lyzr, undefined, null);
  assertEquals(noToken.status, 401);

  const badToken = await run(fakeDb({ callerId: null }).db, lyzr);
  assertEquals(badToken.status, 401);

  // Not the caller's job: row level security hides it, so it's "not found".
  const notMine = await run(fakeDb({ job: null }).db, lyzr);
  assertEquals(notMine, { status: 404, body: { error: "Job not found" } });

  const badJob = await run(fakeDb().db, lyzr, {
    jobId: "A-214",
    language: "kn",
  });
  assertEquals(badJob.status, 400);

  const badLanguage = await run(fakeDb().db, lyzr, {
    jobId: JOB_ID,
    language: "fr",
  });
  assertEquals(badLanguage.status, 400);

  const noBody = await run(fakeDb().db, lyzr, null);
  assertEquals(noBody.status, 400);

  assertEquals(lyzr.calls.length, 0); // Lyzr never asked
});

Deno.test("reconcile: secrets not set is a 503", async () => {
  const res = await runAgent(
    reconcileSpec,
    { apiKey: undefined, agentId: "a" },
    fakeDb().db,
    "token",
    { jobId: JOB_ID, language: "en" },
  );
  assertEquals(res, {
    status: 503,
    body: { error: "The AI helper is not set up on the server" },
  });
});

Deno.test("reconcile: a database failure is a 500 without details", async () => {
  const fake = fakeDb();
  fake.db.balance = () => Promise.reject(new Error("connection reset"));
  const res = await run(fake.db, fakeLyzr(GOOD));
  assertEquals(res, { status: 500, body: { error: "The AI helper failed" } });
});
