// The "Reset demo" logic, kept apart from Supabase so it can be tested with
// a fake database (reset_test.ts). index.ts plugs in the real one.
//
// What a reset does:
//   1. Checks the caller is one of the two demo accounts. Anyone else: 403.
//   2. Archives (sets archived_at on) the demo pair's live jobs. Nothing is
//      deleted: the ledger is append-only, and old entries stay in the
//      database, still hash-chained, just hidden from the app.
//   3. Makes a fresh job A-214 exactly like supabase/seed.sql: 22K (916),
//      "Bridal necklace", due in 7 days, occasion in 14, with entry #1 =
//      50.000 g issued, confirmed by the jeweller only.
//
// No gold maths here: 50000 mg is a fixed demo value, and fine gold,
// balances and hashes are all worked out by the database.

/** The two demo logins, the same as in supabase/seed.sql. Not secrets. */
export const DEMO_JEWELLER_EMAIL = "jeweller@demo.fairgram.test";
export const DEMO_KARIGAR_EMAIL = "karigar@demo.fairgram.test";

/** The demo job, the same values as in supabase/seed.sql. */
export const DEMO_JOB = {
  code: "A-214",
  description: "Bridal necklace",
  purityPpt: 916, // 22K
  dueInDays: 7,
  occasionInDays: 14,
  issueGrossMg: 50000, // 50.000 g
  issueNote: "50.000 g of 22K for the bridal necklace",
};

export type Caller = { id: string; email: string | null };

export type Relationship = {
  id: string;
  jewellerId: string;
  karigarId: string;
};

/** Everything the reset needs from Supabase. index.ts gives the real one. */
export interface DemoDb {
  /** The logged-in user behind an access token, or null if it's not valid. */
  callerFromToken(token: string): Promise<Caller | null>;
  /** A user's email, or null if there is no such user. */
  emailOf(userId: string): Promise<string | null>;
  /** Every relationship the user is the jeweller or the karigar in. */
  relationshipsOf(userId: string): Promise<Relationship[]>;
  /** Sets archived_at on the pair's jobs that aren't archived yet; returns how many. */
  archiveLiveJobs(relationshipId: string): Promise<number>;
  /** Inserts job A-214, its issue entry and the jeweller's confirmation; returns the job id. */
  createDemoJob(rel: Relationship, today: Date): Promise<string>;
}

export type ResetResult = {
  status: number;
  body: Record<string, unknown>;
};

/** "YYYY-MM-DD", [days] after [today], in UTC like Postgres' current_date. */
export function isoDatePlusDays(today: Date, days: number): string {
  const d = new Date(Date.UTC(
    today.getUTCFullYear(),
    today.getUTCMonth(),
    today.getUTCDate() + days,
  ));
  return d.toISOString().slice(0, 10);
}

/** The access token from an "Authorization: Bearer <token>" header. */
export function bearerToken(header: string | null): string | null {
  const match = header?.match(/^Bearer\s+(\S+)$/i);
  return match ? match[1] : null;
}

/**
 * Runs a reset for whoever holds [token].
 * 401: no valid login. 403: logged in, but not a demo account.
 * 409: the demo pair isn't set up (run seed.sql). 200: done.
 */
export async function resetDemo(
  db: DemoDb,
  token: string | null,
  today: Date = new Date(),
): Promise<ResetResult> {
  if (!token) {
    return { status: 401, body: { error: "Not logged in" } };
  }
  const caller = await db.callerFromToken(token);
  if (!caller) {
    return { status: 401, body: { error: "Not logged in" } };
  }

  const email = caller.email?.toLowerCase() ?? null;
  if (email !== DEMO_JEWELLER_EMAIL && email !== DEMO_KARIGAR_EMAIL) {
    return {
      status: 403,
      body: { error: "Only the demo accounts can reset the demo" },
    };
  }

  // The demo pair: the caller's relationship whose other side is the other
  // demo account. Checking both ids means a reset can only ever touch the
  // demo pair's jobs, never a real jeweller's.
  const otherEmail = email === DEMO_JEWELLER_EMAIL
    ? DEMO_KARIGAR_EMAIL
    : DEMO_JEWELLER_EMAIL;
  let demoPair: Relationship | null = null;
  for (const rel of await db.relationshipsOf(caller.id)) {
    const otherId = rel.jewellerId === caller.id ? rel.karigarId : rel.jewellerId;
    const roleOk = email === DEMO_JEWELLER_EMAIL
      ? rel.jewellerId === caller.id
      : rel.karigarId === caller.id;
    if (roleOk && (await db.emailOf(otherId))?.toLowerCase() === otherEmail) {
      demoPair = rel;
      break;
    }
  }
  if (!demoPair) {
    return {
      status: 409,
      body: { error: "Demo data missing: run supabase/seed.sql first" },
    };
  }

  const archivedJobs = await db.archiveLiveJobs(demoPair.id);
  const jobId = await db.createDemoJob(demoPair, today);
  return {
    status: 200,
    body: { ok: true, jobId, code: DEMO_JOB.code, archivedJobs },
  };
}
