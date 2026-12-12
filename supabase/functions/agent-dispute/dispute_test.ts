// agent-dispute with a fake database and a mocked Lyzr reply:
//   npx deno test supabase/functions/agent-dispute/

import { assertEquals } from "jsr:@std/assert@1";
import { runAgent } from "../_shared/agent.ts";
import type { FlaggedEntry } from "../_shared/agent.ts";
import { fakeDb, fakeLyzr, JOB_ID } from "../_shared/test_helpers.ts";
import { averageBp, disputeSpec } from "./dispute.ts";

/** The karigar flagged the scrap return: he says it was 0.600 g. */
const FLAGGED: FlaggedEntry = {
  entryNo: 3,
  kind: "return_scrap",
  grossMg: 550,
  stoneMg: 0,
  fineMg: 504,
  note: "Scrap and filings",
  jewellerDecision: "confirmed",
  karigarDecision: "flagged",
  comments: [{ by: "karigar", text: "I gave back 0.600 g of scrap" }],
};

const GOOD = {
  positions: [
    "The jeweller says the loss of 1.603 g is 0.229 g over the agreed 3%.",
    "The karigar says he returned 0.600 g of scrap, not 0.550 g.",
  ],
  options: [
    { option: "karigar returns the gold", when_fair: "If the scale is right." },
    {
      option: "accept with a reason",
      when_fair: "If the scrap was weighed wrong.",
    },
  ],
  note: "This only explains. You both decide.",
};

const env = (fetchFn: ReturnType<typeof fakeLyzr>["fetchFn"]) => ({
  apiKey: "test-key",
  agentId: "agent-dispute-1",
  fetchFn,
});

const run = (
  db: ReturnType<typeof fakeDb>["db"],
  lyzr: ReturnType<typeof fakeLyzr>,
  language = "en",
) =>
  runAgent(disputeSpec, env(lyzr.fetchFn), db, "token", {
    jobId: JOB_ID,
    language,
  });

Deno.test("averageBp: rounds half up, none is null", () => {
  assertEquals(averageBp([]), null);
  assertEquals(averageBp([300]), 300);
  assertEquals(averageBp([300, 250]), 275);
  assertEquals(averageBp([300, 301]), 301); // 300.5 -> 301
  assertEquals(averageBp([300, 300, 301]), 300); // 300.33 -> 300
});

Deno.test("dispute: Tamil is asked for and saved as Tamil", async () => {
  const fake = fakeDb({
    counts: { agreed: 2, waiting: 0, flagged: 1 },
    flagged: [FLAGGED],
  });
  const lyzr = fakeLyzr(GOOD);
  const res = await run(fake.db, lyzr, "ta");

  assertEquals(res.status, 200);
  const input = JSON.parse(lyzr.calls[0].body.message);
  assertEquals(input.language, "Tamil (ta)");
  assertEquals(fake.notes[0].language, "ta");
});

Deno.test("dispute: input has the numbers, the flag and the usual wastage", async () => {
  const fake = fakeDb({
    counts: { agreed: 2, waiting: 0, flagged: 1 },
    flagged: [FLAGGED],
    otherWastage: [300, 250],
  });
  const lyzr = fakeLyzr(GOOD);
  const res = await run(fake.db, lyzr);

  assertEquals(res.status, 200);
  assertEquals(res.body.kind, "dispute");
  assertEquals(res.body.content, GOOD);

  const input = JSON.parse(lyzr.calls[0].body.message);
  assertEquals(input.language, "English (en)");
  assertEquals(input.excess_fine_gold, "0.229 g");
  assertEquals(input.loss_fine_gold, "1.603 g");
  assertEquals(input.agreed_wastage, "3.00%");
  assertEquals(input.entries_flagged, 1);
  assertEquals(input.flagged_entries, [{
    entry_no: 3,
    kind: "return_scrap",
    gross_weight: "0.550 g",
    stone_weight: "0.000 g",
    fine_gold: "0.504 g",
    note: "Scrap and filings",
    jeweller_says: "confirmed",
    karigar_says: "flagged",
    comments: [{ by: "karigar", text: "I gave back 0.600 g of scrap" }],
  }]);
  assertEquals(input.karigar_usual_agreed_wastage, "2.75%");
  assertEquals(input.other_jobs_counted, 2);
  assertEquals(input.settle_options, [
    "karigar returns the gold",
    "deduct from labour",
    "accept with a reason",
  ]);

  assertEquals(fake.notes.length, 1);
  assertEquals(fake.notes[0].kind, "dispute");
});

Deno.test("dispute: no other jobs is said in words", async () => {
  const lyzr = fakeLyzr(GOOD);
  await run(fakeDb().db, lyzr);
  const input = JSON.parse(lyzr.calls[0].body.message);
  assertEquals(
    input.karigar_usual_agreed_wastage,
    "no other jobs with this jeweller yet",
  );
  assertEquals(input.flagged_entries, []);
});

Deno.test("dispute: same facts reuse the answer; a new flag asks again", async () => {
  const fake = fakeDb();
  const lyzr = fakeLyzr({ ...GOOD, positions: ["Both sides explained."] });
  await run(fake.db, lyzr);
  const again = await run(fake.db, lyzr);
  assertEquals(again.body.cached, true);
  assertEquals(lyzr.calls.length, 1);

  fake.setCounts({ agreed: 2, waiting: 0, flagged: 1 });
  const flagged = await run(fake.db, lyzr);
  assertEquals(flagged.body.cached, false);
  assertEquals(lyzr.calls.length, 2);
});

Deno.test("dispute: a number the agent worked out is refused", async () => {
  const fake = fakeDb();
  const lyzr = fakeLyzr({
    ...GOOD,
    options: [{
      option: "deduct from labour",
      when_fair: "Deduct 0.250 g of 22K from his labour.",
    }],
  });
  const res = await run(fake.db, lyzr);
  assertEquals(res.status, 502);
  assertEquals(fake.notes.length, 0);
});

Deno.test("dispute: replies in the wrong shape are refused", async () => {
  // Each bad reply with the error it must cause. The flag is in the fake
  // database, so GOOD's numbers are all allowed and only the shape is wrong.
  const bad: [unknown, string][] = [
    [{ ...GOOD, positions: [] }, "The AI reply has no positions"],
    [{ ...GOOD, positions: ["ok", ""] }, "The AI reply has no position"],
    [{ ...GOOD, options: [] }, "The AI reply has no options"],
    [
      { ...GOOD, options: [{ option: "split it", when_fair: "always" }] },
      "The AI reply has an unknown option",
    ],
    [
      { ...GOOD, options: [{ option: "deduct from labour" }] },
      "The AI reply has no when_fair",
    ],
    [{ ...GOOD, options: [null] }, "The AI reply has an unknown option"],
    [
      { positions: GOOD.positions, options: GOOD.options },
      "The AI reply has no note",
    ],
    ["The karigar is right.", "The AI reply was not in the expected format"],
  ];
  for (const [reply, error] of bad) {
    const fake = fakeDb({ flagged: [FLAGGED] });
    const res = await run(fake.db, fakeLyzr(reply as Record<string, unknown>));
    assertEquals(res, { status: 502, body: { error } }, JSON.stringify(reply));
    assertEquals(fake.notes.length, 0);
  }
});

Deno.test("dispute: extra fields from the agent are not saved", async () => {
  // GOOD mentions the flagged scrap (0.550 g, 0.600 g), so the flag is here.
  const fake = fakeDb({ flagged: [FLAGGED] });
  const res = await run(
    fake.db,
    fakeLyzr({
      ...GOOD,
      verdict: "karigar must pay",
      note: "  Decide together.  ",
    }),
  );
  assertEquals(res.status, 200);
  assertEquals(Object.keys(res.body.content as object).sort(), [
    "note",
    "options",
    "positions",
  ]);
  assertEquals((res.body.content as { note: string }).note, "Decide together.");
});

Deno.test("dispute: not the caller's job is a 404, Lyzr never asked", async () => {
  const lyzr = fakeLyzr(GOOD);
  const res = await run(fakeDb({ job: null }).db, lyzr);
  assertEquals(res, { status: 404, body: { error: "Job not found" } });
  assertEquals(lyzr.calls.length, 0);
});
