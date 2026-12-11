// The real AgentDb: reads with the caller's own login, so row level security
// decides what they can see, exactly as in the app. Only saving a note uses
// the service role key, because the app itself may not write agent_notes.
//
// Secrets: SUPABASE_URL, SUPABASE_ANON_KEY and SUPABASE_SERVICE_ROLE_KEY are
// put into every Edge Function's environment by Supabase itself.

import { createClient } from "npm:@supabase/supabase-js@2";
import type { AgentDb, Balance, FlaggedEntry } from "./agent.ts";

const noSession = { persistSession: false, autoRefreshToken: false };

export function supabaseAgentDb(token: string): AgentDb {
  const url = Deno.env.get("SUPABASE_URL")!;
  // Acts as the caller: every read below goes through row level security.
  const asCaller = createClient(url, Deno.env.get("SUPABASE_ANON_KEY")!, {
    auth: noSession,
    global: { headers: { Authorization: `Bearer ${token}` } },
  });
  // Used only to insert into agent_notes.
  const admin = createClient(url, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, {
    auth: noSession,
  });

  return {
    async callerId() {
      // Asks Supabase Auth to check the token; a forged one fails here.
      const { data, error } = await asCaller.auth.getUser(token);
      if (error || !data.user) return null;
      return data.user.id;
    },

    async job(jobId) {
      const { data, error } = await asCaller
        .from("jobs")
        .select("id, code, relationship_id, purity_ppt, wastage_bp")
        .eq("id", jobId)
        .maybeSingle();
      if (error) throw error;
      if (!data) return null;
      return {
        id: data.id,
        code: data.code,
        relationshipId: data.relationship_id,
        purityPpt: data.purity_ppt,
        wastageBp: data.wastage_bp,
      };
    },

    async balance(jobId) {
      const { data, error } = await asCaller
        .from("job_balances")
        .select("*")
        .eq("job_id", jobId)
        .maybeSingle();
      if (error) throw error;
      if (!data) return null;
      return {
        issuedFineMg: Number(data.issued_fine_mg),
        returnedPiecesFineMg: Number(data.returned_pieces_fine_mg),
        returnedScrapFineMg: Number(data.returned_scrap_fine_mg),
        returnedFineMg: Number(data.returned_fine_mg),
        lossMg: Number(data.loss_mg),
        allowanceMg: Number(data.allowance_mg),
        excessMg: Number(data.excess_mg),
        withinAllowance: data.within_allowance,
        looksWrong: data.looks_wrong,
      } satisfies Balance;
    },

    async entryCounts(jobId) {
      const { data, error } = await asCaller
        .from("entry_status")
        .select("status")
        .eq("job_id", jobId);
      if (error) throw error;
      const count = (s: string) => data.filter((r) => r.status === s).length;
      return {
        agreed: count("agreed"),
        waiting: count("pending"),
        flagged: count("flagged"),
      };
    },

    async flaggedEntries(jobId) {
      const { data: flagged, error } = await asCaller
        .from("entry_status")
        .select("entry_id, entry_no, kind, jeweller_decision, karigar_decision")
        .eq("job_id", jobId)
        .eq("status", "flagged")
        .order("entry_no");
      if (error) throw error;
      if (flagged.length === 0) return [];

      const ids = flagged.map((f) => f.entry_id);
      const { data: entries, error: entriesError } = await asCaller
        .from("ledger_entries")
        .select("id, gross_mg, stone_mg, fine_mg, note")
        .in("id", ids);
      if (entriesError) throw entriesError;

      const { data: rel, error: relError } = await asCaller
        .from("jobs")
        .select("relationships(jeweller_id, karigar_id)")
        .eq("id", jobId)
        .single();
      if (relError) throw relError;
      // deno-lint-ignore no-explicit-any
      const pair = (rel as any).relationships as {
        jeweller_id: string;
        karigar_id: string;
      };

      const { data: confirmations, error: confError } = await asCaller
        .from("entry_confirmations")
        .select("entry_id, party_id, comment")
        .in("entry_id", ids);
      if (confError) throw confError;

      return flagged.map((f): FlaggedEntry => {
        const e = entries.find((x) => x.id === f.entry_id);
        const comments = confirmations
          .filter((c) => c.entry_id === f.entry_id && c.comment)
          .map((c) => ({
            by: c.party_id === pair.jeweller_id
              ? "jeweller" as const
              : "karigar" as const,
            text: String(c.comment),
          }));
        return {
          entryNo: f.entry_no,
          kind: f.kind,
          grossMg: e?.gross_mg == null ? null : Number(e.gross_mg),
          stoneMg: Number(e?.stone_mg ?? 0),
          fineMg: e?.fine_mg == null ? null : Number(e.fine_mg),
          note: e?.note ?? null,
          jewellerDecision: f.jeweller_decision,
          karigarDecision: f.karigar_decision,
          comments,
        };
      });
    },

    async otherJobsWastageBp(relationshipId, exceptJobId) {
      const { data, error } = await asCaller
        .from("jobs")
        .select("wastage_bp")
        .eq("relationship_id", relationshipId)
        .neq("id", exceptJobId);
      if (error) throw error;
      return data.map((j) => j.wastage_bp as number);
    },

    async findNote(jobId, kind, language, inputHash) {
      const { data, error } = await asCaller
        .from("agent_notes")
        .select("content, created_at")
        .eq("job_id", jobId)
        .eq("kind", kind)
        .eq("language", language)
        .eq("input_hash", inputHash)
        .order("created_at", { ascending: false })
        .limit(1)
        .maybeSingle();
      if (error) throw error;
      return data
        ? { content: data.content, createdAt: data.created_at }
        : null;
    },

    async saveNote(jobId, kind, language, inputHash, content) {
      const { data, error } = await admin
        .from("agent_notes")
        .insert({
          job_id: jobId,
          kind,
          language,
          input_hash: inputHash,
          content,
        })
        .select("content, created_at")
        .single();
      if (error) throw error;
      return { content: data.content, createdAt: data.created_at };
    },
  };
}
