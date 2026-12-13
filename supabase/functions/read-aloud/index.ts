// Edge Function "read-aloud": a short spoken summary of one ledger entry,
// in the caller's language, made by Sarvam AI from a fixed template.
//
// Request:  POST { "entryId": "<uuid>", "language": "en" | "kn" | "hi" | "ta" }
//           with the user's login token (the app's functions.invoke sends it)
// Answer:   200 { ok: true, url, cached }  (url works for about 10 minutes)
//           or 4xx/5xx { error: "<plain message>" }
//
// Secrets (Supabase Edge Function secrets, never in the app or Git):
//   SARVAM_API_KEY. SUPABASE_URL, SUPABASE_ANON_KEY and
//   SUPABASE_SERVICE_ROLE_KEY are put there by Supabase itself.

import { createClient } from "npm:@supabase/supabase-js@2";
import { bearerToken, corsHeaders, jsonResponse } from "../_shared/agent.ts";
import { runReadAloud, type VoiceDb, type VoiceStore } from "./read_aloud.ts";
import { type EntryFacts, settlementChoiceOf } from "./speech.ts";

const noSession = { persistSession: false, autoRefreshToken: false };
const BUCKET = "voice";

/** Reads as the caller: row level security decides what they can see. */
function callerDb(token: string): VoiceDb {
  const asCaller = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_ANON_KEY")!,
    {
      auth: noSession,
      global: { headers: { Authorization: `Bearer ${token}` } },
    },
  );
  return {
    async callerId() {
      const { data, error } = await asCaller.auth.getUser(token);
      if (error || !data.user) return null;
      return data.user.id;
    },

    async entry(entryId, callerId) {
      const { data: e, error } = await asCaller
        .from("ledger_entries")
        .select(
          "entry_no, kind, gross_mg, stone_mg, purity_ppt, amount_paise, note, " +
            "jobs(code, relationships(jeweller_id, karigar_id))",
        )
        .eq("id", entryId)
        .maybeSingle();
      if (error) throw error;
      if (!e) return null;

      const { data: s, error: statusError } = await asCaller
        .from("entry_status")
        .select("status, jeweller_decision, karigar_decision")
        .eq("entry_id", entryId)
        .single();
      if (statusError) throw statusError;

      // deno-lint-ignore no-explicit-any
      const row = e as any;
      const pair = row.jobs.relationships as {
        jeweller_id: string;
        karigar_id: string;
      };
      const callerRole = callerId === pair.jeweller_id ? "jeweller" : "karigar";
      const decision = callerRole === "jeweller"
        ? s.jeweller_decision
        : s.karigar_decision;
      const num = (v: unknown) => v == null ? null : Number(v);

      return {
        entryNo: row.entry_no,
        jobCode: row.jobs.code,
        kind: row.kind,
        grossMg: num(row.gross_mg),
        stoneMg: Number(row.stone_mg ?? 0),
        purityPpt: num(row.purity_ppt),
        amountPaise: num(row.amount_paise),
        settlementChoice: row.kind === "settlement"
          ? settlementChoiceOf(row.note)
          : null,
        status: s.status,
        callerRole,
        callerDecided: decision != null,
      } satisfies EntryFacts;
    },
  };
}

/** The private "voice" bucket, with the service role key. */
function voiceStore(): VoiceStore {
  const admin = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    { auth: noSession },
  );
  const bucket = () => admin.storage.from(BUCKET);
  return {
    async signedUrl(path, seconds) {
      // Storage refuses to sign a file that isn't there: that means "not
      // saved yet", so it is null, not an error.
      const { data, error } = await bucket().createSignedUrl(path, seconds);
      if (error || !data?.signedUrl) return null;
      return data.signedUrl;
    },

    async upload(path, wav) {
      const { error } = await bucket().upload(path, wav, {
        contentType: "audio/wav",
        upsert: false,
      });
      // Two taps at once can both save the same sentence; the second
      // finds it already there, which is fine (same name = same sentence).
      if (error && !/exists|duplicate/i.test(error.message)) throw error;
    },
  };
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (req.method !== "POST") {
    return jsonResponse(405, { error: "Use POST" });
  }

  const token = bearerToken(req.headers.get("Authorization"));
  const body = await req.json().catch(() => null);
  const result = await runReadAloud(
    { apiKey: Deno.env.get("SARVAM_API_KEY") },
    callerDb(token ?? ""),
    voiceStore(),
    token,
    body,
  );
  return jsonResponse(result.status, result.body);
});
