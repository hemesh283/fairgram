// Tests for reset.ts with an in-memory fake database. No Supabase needed:
//   npx deno test supabase/functions/reset-demo/

import { assertEquals } from "jsr:@std/assert@1";
import {
  bearerToken,
  DEMO_JEWELLER_EMAIL,
  DEMO_KARIGAR_EMAIL,
  type DemoDb,
  isoDatePlusDays,
  type Relationship,
  resetDemo,
} from "./reset.ts";

const JEWELLER = "11111111-1111-1111-1111-111111111111";
const KARIGAR = "22222222-2222-2222-2222-222222222222";
const OUTSIDER = "33333333-3333-3333-3333-333333333333";
const DEMO_PAIR: Relationship = {
  id: "rel-demo",
  jewellerId: JEWELLER,
  karigarId: KARIGAR,
};

/** A fake database that records what the reset did. */
function fakeDb(relationships: Relationship[] = [DEMO_PAIR]) {
  const users: Record<string, string> = {
    [JEWELLER]: DEMO_JEWELLER_EMAIL,
    [KARIGAR]: DEMO_KARIGAR_EMAIL,
    [OUTSIDER]: "someone@example.com",
  };
  // Tokens are just "token-<user id>" in this fake.
  const calls = { archived: [] as string[], created: [] as string[] };
  const db: DemoDb = {
    callerFromToken: (token) => {
      const id = token.replace("token-", "");
      return Promise.resolve(
        users[id] ? { id, email: users[id] } : null,
      );
    },
    emailOf: (id) => Promise.resolve(users[id] ?? null),
    relationshipsOf: (id) =>
      Promise.resolve(
        relationships.filter((r) => r.jewellerId === id || r.karigarId === id),
      ),
    archiveLiveJobs: (relId) => {
      calls.archived.push(relId);
      return Promise.resolve(2);
    },
    createDemoJob: (rel) => {
      calls.created.push(rel.id);
      return Promise.resolve("job-new");
    },
  };
  return { db, calls };
}

Deno.test("demo jeweller: archives the pair's jobs and makes a fresh A-214", async () => {
  const { db, calls } = fakeDb();
  const result = await resetDemo(db, `token-${JEWELLER}`);
  assertEquals(result.status, 200);
  assertEquals(result.body, {
    ok: true,
    jobId: "job-new",
    code: "A-214",
    archivedJobs: 2,
  });
  assertEquals(calls.archived, ["rel-demo"]);
  assertEquals(calls.created, ["rel-demo"]);
});

Deno.test("demo karigar can reset too", async () => {
  const { db, calls } = fakeDb();
  const result = await resetDemo(db, `token-${KARIGAR}`);
  assertEquals(result.status, 200);
  assertEquals(calls.created, ["rel-demo"]);
});

Deno.test("anyone else gets 403 and nothing is written", async () => {
  const { db, calls } = fakeDb();
  const result = await resetDemo(db, `token-${OUTSIDER}`);
  assertEquals(result.status, 403);
  assertEquals(calls.archived, []);
  assertEquals(calls.created, []);
});

Deno.test("no token or a bad token gets 401 and nothing is written", async () => {
  const { db, calls } = fakeDb();
  assertEquals((await resetDemo(db, null)).status, 401);
  assertEquals((await resetDemo(db, "token-nobody")).status, 401);
  assertEquals(calls.archived, []);
  assertEquals(calls.created, []);
});

Deno.test("a demo account's relationship with a real person is never touched", async () => {
  // The demo jeweller is also paired with a non-demo karigar.
  const realPair: Relationship = {
    id: "rel-real",
    jewellerId: JEWELLER,
    karigarId: OUTSIDER,
  };
  const { db, calls } = fakeDb([realPair, DEMO_PAIR]);
  const result = await resetDemo(db, `token-${JEWELLER}`);
  assertEquals(result.status, 200);
  assertEquals(calls.archived, ["rel-demo"]);
  assertEquals(calls.created, ["rel-demo"]);
});

Deno.test("demo pair missing: 409 and nothing is written", async () => {
  const { db, calls } = fakeDb([]);
  const result = await resetDemo(db, `token-${JEWELLER}`);
  assertEquals(result.status, 409);
  assertEquals(calls.archived, []);
  assertEquals(calls.created, []);
});

Deno.test("dates are counted in UTC days, like current_date + 7", () => {
  const today = new Date("2026-12-28T20:00:00Z");
  assertEquals(isoDatePlusDays(today, 7), "2027-01-04");
  assertEquals(isoDatePlusDays(today, 14), "2027-01-11");
});

Deno.test("bearerToken reads the Authorization header", () => {
  assertEquals(bearerToken("Bearer abc.def"), "abc.def");
  assertEquals(bearerToken("bearer abc"), "abc");
  assertEquals(bearerToken(null), null);
  assertEquals(bearerToken("Basic abc"), null);
});
