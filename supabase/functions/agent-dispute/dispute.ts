// What the dispute mediator agent is given and what it must answer.
// The shared steps (login, job check, reuse, Lyzr, saving) are in
// ../_shared/agent.ts.
//
// Input: the same balance numbers as agent-reconcile, every flagged entry
// with what each side said, and the karigar's usual agreed wastage with
// this jeweller (the average of the pair's other jobs' agreed rates). All
// numbers come from the database and are written like the app writes them.
//
// Reply (the agent's "dispute_help" JSON schema):
//   { "positions": ["...", ...],
//     "options": [{ "option": <one of SETTLE_OPTIONS>, "when_fair": "..." }],
//     "note": "..." }
// The agent explains and suggests; it never decides. Both people choose.

import { AgentError, requireText } from "../_shared/lyzr.ts";
import type { AgentSpec, FlaggedEntry } from "../_shared/agent.ts";
import {
  formatBp,
  formatMg,
  LANGUAGES,
  purityLabel,
} from "../_shared/format.ts";

/** The settle options the agent may suggest (its schema's enum). */
export const SETTLE_OPTIONS = [
  "karigar returns the gold",
  "deduct from labour",
  "accept with a reason",
] as const;

/**
 * The average of agreed wastage rates, rounded half up to a whole basis
 * point, or null when there are none. Averages agreed percentages, not
 * gold: no weight is worked out here.
 */
export function averageBp(rates: number[]): number | null {
  if (rates.length === 0) return null;
  const sum = rates.reduce((a, b) => a + b, 0);
  return Math.floor((2 * sum + rates.length) / (2 * rates.length));
}

function describeFlagged(e: FlaggedEntry) {
  return {
    entry_no: e.entryNo,
    kind: e.kind,
    gross_weight: e.grossMg == null ? null : formatMg(e.grossMg),
    stone_weight: formatMg(e.stoneMg),
    fine_gold: e.fineMg == null ? null : formatMg(e.fineMg),
    note: e.note,
    jeweller_says: e.jewellerDecision ?? "not decided yet",
    karigar_says: e.karigarDecision ?? "not decided yet",
    comments: e.comments.map((c) => ({ by: c.by, text: c.text })),
  };
}

export const disputeSpec: AgentSpec = {
  kind: "dispute",

  async buildInput(db, job, language) {
    const balance = await db.balance(job.id);
    if (!balance) throw new AgentError(404, "Job not found");
    const counts = await db.entryCounts(job.id);
    const flagged = await db.flaggedEntries(job.id);
    const others = await db.otherJobsWastageBp(job.relationshipId, job.id);
    const usual = averageBp(others);

    // Fixed key order, so the same facts always give the same text (and the
    // same fingerprint for reusing a saved answer).
    return {
      language: `${LANGUAGES[language]} (${language})`,
      job_code: job.code,
      purity: purityLabel(job.purityPpt),
      agreed_wastage: formatBp(job.wastageBp),
      issued_fine_gold: formatMg(balance.issuedFineMg),
      returned_fine_gold: formatMg(balance.returnedFineMg),
      loss_fine_gold: formatMg(balance.lossMg),
      allowance_fine_gold: formatMg(balance.allowanceMg),
      excess_fine_gold: formatMg(balance.excessMg),
      within_allowance: balance.withinAllowance,
      more_returned_than_issued: balance.looksWrong,
      entries_agreed: counts.agreed,
      entries_waiting_for_confirmation: counts.waiting,
      entries_flagged: counts.flagged,
      flagged_entries: flagged.map(describeFlagged),
      karigar_usual_agreed_wastage: usual == null
        ? "no other jobs with this jeweller yet"
        : formatBp(usual),
      other_jobs_counted: others.length,
      settle_options: [...SETTLE_OPTIONS],
      about_the_numbers:
        "All weights are fine (pure) gold unless named gross or stone. " +
        "Only entries both the jeweller and the karigar confirmed are " +
        "counted. Use only these numbers. Explain both sides fairly and " +
        "suggest options; never decide.",
    };
  },

  checkReply(reply) {
    const { positions, options, note } = reply;

    if (!Array.isArray(positions) || positions.length === 0) {
      throw new AgentError(502, "The AI reply has no positions");
    }
    const cleanPositions = positions.map((p) => requireText(p, "position"));

    if (!Array.isArray(options) || options.length === 0) {
      throw new AgentError(502, "The AI reply has no options");
    }
    const cleanOptions = options.map((o) => {
      const { option, when_fair } = (o ?? {}) as Record<string, unknown>;
      if (!SETTLE_OPTIONS.includes(option as typeof SETTLE_OPTIONS[number])) {
        throw new AgentError(502, "The AI reply has an unknown option");
      }
      return {
        option: option as string,
        when_fair: requireText(when_fair, "when_fair"),
      };
    });

    if (typeof note !== "string") {
      throw new AgentError(502, "The AI reply has no note");
    }

    return {
      positions: cleanPositions,
      options: cleanOptions,
      note: note.trim(),
    };
  },
};
