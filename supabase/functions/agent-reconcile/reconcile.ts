// What the reconcile explainer agent is given and what it must answer.
// The shared steps (login, job check, reuse, Lyzr, saving) are in
// ../_shared/agent.ts.
//
// Input: the job's numbers from job_balances, written out like the app
// (formatMg), plus how many entries are still waiting or flagged, because
// only entries both sides agreed are counted.
//
// Reply (the agent's "reconcile_explanation" JSON schema):
//   { "text": "2-3 simple sentences in the requested language" }

import { AgentError, requireText } from "../_shared/lyzr.ts";
import { type AgentSpec } from "../_shared/agent.ts";
import {
  formatBp,
  formatMg,
  LANGUAGES,
  purityLabel,
} from "../_shared/format.ts";

export const reconcileSpec: AgentSpec = {
  kind: "reconcile",

  async buildInput(db, job, language) {
    const balance = await db.balance(job.id);
    if (!balance) throw new AgentError(404, "Job not found");
    const counts = await db.entryCounts(job.id);

    // Fixed key order, so the same numbers always give the same text (and
    // the same fingerprint for reusing a saved answer).
    return {
      language: `${LANGUAGES[language]} (${language})`,
      job_code: job.code,
      purity: purityLabel(job.purityPpt),
      agreed_wastage: formatBp(job.wastageBp),
      issued_fine_gold: formatMg(balance.issuedFineMg),
      returned_fine_gold: formatMg(balance.returnedFineMg),
      returned_as_pieces_fine_gold: formatMg(balance.returnedPiecesFineMg),
      returned_as_scrap_fine_gold: formatMg(balance.returnedScrapFineMg),
      loss_fine_gold: formatMg(balance.lossMg),
      allowance_fine_gold: formatMg(balance.allowanceMg),
      excess_fine_gold: formatMg(balance.excessMg),
      within_allowance: balance.withinAllowance,
      more_returned_than_issued: balance.looksWrong,
      entries_agreed: counts.agreed,
      entries_waiting_for_confirmation: counts.waiting,
      entries_flagged: counts.flagged,
      about_the_numbers:
        "All weights are fine (pure) gold. Only entries both the jeweller " +
        "and the karigar confirmed are counted. Use only these numbers.",
    };
  },

  checkReply(reply) {
    return { text: requireText(reply.text, "text") };
  },
};
