// Shared pieces for the agent tests: a fake database with demo job A-214
// and a fake Lyzr. No Supabase and no Lyzr account needed.

import type {
  AgentDb,
  AgentKind,
  Balance,
  EntryCounts,
  FlaggedEntry,
  JobInfo,
  SavedNote,
} from "./agent.ts";
import type { Fetch } from "./lyzr.ts";

export const JOB_ID = "00000000-0000-0000-0000-00000000a214";
export const CALLER = "11111111-1111-1111-1111-111111111111";

export const DEMO_JOB: JobInfo = {
  id: JOB_ID,
  code: "A-214",
  relationshipId: "rel-demo",
  purityPpt: 916,
  wastageBp: 300,
};

/** A-214 after 47.700 g pieces and 0.550 g scrap came back, all agreed. */
export const DEMO_BALANCE: Balance = {
  issuedFineMg: 45800,
  returnedPiecesFineMg: 43693,
  returnedScrapFineMg: 504,
  returnedFineMg: 44197,
  lossMg: 1603,
  allowanceMg: 1374,
  excessMg: 229,
  withinAllowance: false,
  looksWrong: false,
};

export type FakeDbOptions = {
  callerId?: string | null;
  job?: JobInfo | null;
  balance?: Balance;
  counts?: EntryCounts;
  flagged?: FlaggedEntry[];
  otherWastage?: number[];
};

/** An in-memory AgentDb that records saved notes. */
export function fakeDb(options: FakeDbOptions = {}) {
  const notes: {
    jobId: string;
    kind: AgentKind;
    language: string;
    inputHash: string;
    content: Record<string, unknown>;
    createdAt: string;
  }[] = [];
  let balance = options.balance ?? DEMO_BALANCE;
  let counts = options.counts ?? { agreed: 3, waiting: 0, flagged: 0 };

  const db: AgentDb = {
    callerId: () =>
      Promise.resolve(
        options.callerId === undefined ? CALLER : options.callerId,
      ),
    job: (id) =>
      Promise.resolve(
        options.job === undefined
          ? (id === JOB_ID ? DEMO_JOB : null)
          : options.job,
      ),
    balance: () => Promise.resolve(balance),
    entryCounts: () => Promise.resolve(counts),
    flaggedEntries: () => Promise.resolve(options.flagged ?? []),
    otherJobsWastageBp: () => Promise.resolve(options.otherWastage ?? []),
    findNote(jobId, kind, language, inputHash) {
      const found = notes.filter((n) =>
        n.jobId === jobId && n.kind === kind && n.language === language &&
        n.inputHash === inputHash
      ).at(-1);
      return Promise.resolve(
        found ? { content: found.content, createdAt: found.createdAt } : null,
      );
    },
    saveNote(jobId, kind, language, inputHash, content): Promise<SavedNote> {
      const createdAt = `2026-12-11T10:00:0${notes.length}Z`;
      notes.push({ jobId, kind, language, inputHash, content, createdAt });
      return Promise.resolve({ content, createdAt });
    },
  };

  return {
    db,
    notes,
    setBalance(b: Balance) {
      balance = b;
    },
    setCounts(c: EntryCounts) {
      counts = c;
    },
  };
}

/** A fake fetch that answers like Lyzr and remembers each request. */
export function fakeLyzr(
  answer: (() => Response) | string | Record<string, unknown>,
) {
  const calls: {
    url: string;
    init: RequestInit;
    body: Record<string, string>;
  }[] = [];
  const fetchFn: Fetch = (input, init) => {
    calls.push({
      url: String(input),
      init: init!,
      body: JSON.parse(String(init!.body)),
    });
    if (typeof answer === "function") return Promise.resolve(answer());
    const response = typeof answer === "string"
      ? answer
      : JSON.stringify(answer);
    return Promise.resolve(
      new Response(JSON.stringify({ response }), { status: 200 }),
    );
  };
  return { fetchFn, calls };
}
