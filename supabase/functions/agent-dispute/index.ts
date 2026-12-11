// Edge Function "agent-dispute": both sides' positions and fair settle
// options for a job, from the Lyzr dispute mediator agent.
//
// Request:  POST { "jobId": "<uuid>", "language": "en" | "kn" | "hi" }
//           with the user's login token (the app's functions.invoke sends it)
// Answer:   200 { ok, kind, language,
//                 content: { positions, options: [{ option, when_fair }], note },
//                 cached, createdAt }
//           or 4xx/5xx { error: "<plain message>" }
//
// Secrets (Supabase Edge Function secrets, never in the app or Git):
//   LYZR_API_KEY, LYZR_DISPUTE_AGENT_ID

import {
  bearerToken,
  corsHeaders,
  jsonResponse,
  runAgent,
} from "../_shared/agent.ts";
import { supabaseAgentDb } from "../_shared/supabase_db.ts";
import { disputeSpec } from "./dispute.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (req.method !== "POST") {
    return jsonResponse(405, { error: "Use POST" });
  }

  const token = bearerToken(req.headers.get("Authorization"));
  const body = await req.json().catch(() => null);
  const result = await runAgent(
    disputeSpec,
    {
      apiKey: Deno.env.get("LYZR_API_KEY"),
      agentId: Deno.env.get("LYZR_DISPUTE_AGENT_ID"),
    },
    supabaseAgentDb(token ?? ""),
    token,
    body,
  );
  return jsonResponse(result.status, result.body);
});
