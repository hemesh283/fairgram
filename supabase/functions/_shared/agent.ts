// The steps agent-reconcile and agent-dispute share. Each function only says
// what input its agent gets (buildInput) and what a good reply looks like
// (checkReply); this file does the rest, in this order:
//
//   1. a POST with a login token and { jobId, language }   else 401 / 400
//   2. the agent is set up (key and agent id in secrets)   else 503
//   3. the caller is one of the job's two parties          else 404
//      (the job is read with the caller's own rights, so row level
//      security decides; someone else's job looks like no job at all)
//   4. the input is built from the database, never from the app
//   5. a saved answer for exactly this input is reused     (no Lyzr call)
//   6. otherwise Lyzr is asked, the reply is checked (shape, and no number
//      that wasn't given), saved to agent_notes and returned
//
// Any failure returns { error } with a plain message. Nothing is ever made up
// in place of a missing or bad answer.

import { isLanguage, type Language, numbersNotGiven } from "./format.ts";
import { AgentError, askLyzr, type Fetch } from "./lyzr.ts";

export type AgentKind = "reconcile" | "dispute";

/** The job as the caller sees it. */
export type JobInfo = {
  id: string;
  code: string;
  relationshipId: string;
  purityPpt: number;
  wastageBp: number;
};

/** A row of the job_balances view (all whole milligrams / basis points). */
export type Balance = {
  issuedFineMg: number;
  returnedPiecesFineMg: number;
  returnedScrapFineMg: number;
  returnedFineMg: number;
  lossMg: number;
  allowanceMg: number;
  excessMg: number;
  withinAllowance: boolean;
  looksWrong: boolean;
};

export type EntryCounts = { agreed: number; waiting: number; flagged: number };

/** One flagged entry, with what each side said about it. */
export type FlaggedEntry = {
  entryNo: number;
  kind: string;
  grossMg: number | null;
  stoneMg: number;
  fineMg: number | null;
  note: string | null;
  jewellerDecision: string | null;
  karigarDecision: string | null;
  comments: { by: "jeweller" | "karigar"; text: string }[];
};

export type SavedNote = {
  content: Record<string, unknown>;
  createdAt: string;
};

/** Everything the agents need from Supabase. index.ts gives the real one. */
export interface AgentDb {
  /** The logged-in user behind the token, or null if it isn't valid. */
  callerId(): Promise<string | null>;
  /** The job, or null when it doesn't exist or isn't the caller's. */
  job(jobId: string): Promise<JobInfo | null>;
  balance(jobId: string): Promise<Balance | null>;
  entryCounts(jobId: string): Promise<EntryCounts>;
  flaggedEntries(jobId: string): Promise<FlaggedEntry[]>;
  /** The agreed wastage of the pair's other jobs, in basis points. */
  otherJobsWastageBp(
    relationshipId: string,
    exceptJobId: string,
  ): Promise<number[]>;
  findNote(
    jobId: string,
    kind: AgentKind,
    language: Language,
    inputHash: string,
  ): Promise<SavedNote | null>;
  saveNote(
    jobId: string,
    kind: AgentKind,
    language: Language,
    inputHash: string,
    content: Record<string, unknown>,
  ): Promise<SavedNote>;
}

export type AgentSpec = {
  kind: AgentKind;
  buildInput(
    db: AgentDb,
    job: JobInfo,
    language: Language,
  ): Promise<Record<string, unknown>>;
  /** The reply's content to save, or an AgentError (502) if it's wrong. */
  checkReply(reply: Record<string, unknown>): Record<string, unknown>;
};

export type AgentEnv = {
  apiKey: string | undefined;
  agentId: string | undefined;
  fetchFn?: Fetch;
};

export type AgentResult = { status: number; body: Record<string, unknown> };

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** The access token from an "Authorization: Bearer <token>" header. */
export function bearerToken(header: string | null): string | null {
  const match = header?.match(/^Bearer\s+(\S+)$/i);
  return match ? match[1] : null;
}

/** SHA-256 of [text], as 64 lowercase hex characters. */
export async function sha256Hex(text: string): Promise<string> {
  const bytes = await crypto.subtle.digest(
    "SHA-256",
    new TextEncoder().encode(text),
  );
  return [...new Uint8Array(bytes)]
    .map((b) => b.toString(16).padStart(2, "0"))
    .join("");
}

/**
 * Runs one agent request. [db] must already act with the caller's token
 * (index.ts builds it from the request). [token] is only checked for
 * presence here; db.callerId() checks it is valid.
 */
export async function runAgent(
  spec: AgentSpec,
  env: AgentEnv,
  db: AgentDb,
  token: string | null,
  body: unknown,
): Promise<AgentResult> {
  try {
    if (!token) throw new AgentError(401, "Not logged in");

    const { jobId, language } = (body ?? {}) as Record<string, unknown>;
    if (typeof jobId !== "string" || !UUID.test(jobId)) {
      throw new AgentError(400, "jobId must be a job id");
    }
    if (!isLanguage(language)) {
      throw new AgentError(400, "language must be en, kn, hi or ta");
    }

    if (!env.apiKey || !env.agentId) {
      throw new AgentError(503, "The AI helper is not set up on the server");
    }

    const callerId = await db.callerId();
    if (!callerId) throw new AgentError(401, "Not logged in");

    const job = await db.job(jobId);
    if (!job) throw new AgentError(404, "Job not found");

    const input = await spec.buildInput(db, job, language);
    const message = JSON.stringify(input);
    // The agent id is part of the fingerprint, so switching to a new agent
    // in Lyzr Studio gives fresh answers.
    const inputHash = await sha256Hex(`${env.agentId}\n${message}`);

    const saved = await db.findNote(jobId, spec.kind, language, inputHash);
    if (saved) return ok(spec.kind, language, saved, true);

    const reply = await askLyzr(
      { apiKey: env.apiKey, agentId: env.agentId, userId: callerId, message },
      env.fetchFn,
    );
    const content = spec.checkReply(reply);
    const extra = numbersNotGiven(input, content);
    if (extra.length > 0) {
      // Logged on the server so we can improve the agent's instructions.
      console.warn(`${spec.kind}: reply used numbers not given`, extra);
      throw new AgentError(
        502,
        "The AI reply used numbers that are not in the record, so it was not shown",
      );
    }

    const note = await db.saveNote(
      jobId,
      spec.kind,
      language,
      inputHash,
      content,
    );
    return ok(spec.kind, language, note, false);
  } catch (e) {
    if (e instanceof AgentError) {
      return { status: e.status, body: { error: e.message } };
    }
    // Log the details on the server; tell the app only that it failed.
    console.error(`agent-${spec.kind} failed`, e);
    return { status: 500, body: { error: "The AI helper failed" } };
  }
}

function ok(
  kind: AgentKind,
  language: Language,
  note: SavedNote,
  cached: boolean,
): AgentResult {
  return {
    status: 200,
    body: {
      ok: true,
      kind,
      language,
      content: note.content,
      cached,
      createdAt: note.createdAt,
    },
  };
}

// --- HTTP -------------------------------------------------------------------

// Lets the web app (a different address from Supabase) call the functions.
export const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

/**
 * A JSON answer. The charset is named so every client reads Kannada and
 * Hindi text correctly (Windows PowerShell 5.1 otherwise assumes Latin-1).
 */
export function jsonResponse(status: number, body: unknown): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      ...corsHeaders,
      "Content-Type": "application/json; charset=utf-8",
    },
  });
}
