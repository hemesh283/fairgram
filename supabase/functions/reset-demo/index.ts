// Edge Function "reset-demo": archives the demo pair's jobs and makes a
// fresh job A-214. The rules are in reset.ts; this file connects them to
// Supabase.
//
// Secrets: SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY are put into every
// Edge Function's environment by Supabase itself. Nobody sets or copies
// them, and they never leave the server.
//
// The service role key skips row level security, so the caller check in
// reset.ts must pass before anything is written.

import { createClient } from "npm:@supabase/supabase-js@2";
import {
  bearerToken,
  DEMO_JOB,
  type DemoDb,
  isoDatePlusDays,
  type Relationship,
  resetDemo,
} from "./reset.ts";

// Lets the web app (a different address from Supabase) call this function.
const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function json(status: number, body: unknown): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

function realDb(): DemoDb {
  const admin = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    { auth: { persistSession: false, autoRefreshToken: false } },
  );

  return {
    async callerFromToken(token) {
      // Asks Supabase Auth to check the token; a forged one fails here.
      const { data, error } = await admin.auth.getUser(token);
      if (error || !data.user) return null;
      return { id: data.user.id, email: data.user.email ?? null };
    },

    async emailOf(userId) {
      const { data, error } = await admin.auth.admin.getUserById(userId);
      if (error || !data.user) return null;
      return data.user.email ?? null;
    },

    async relationshipsOf(userId) {
      const { data, error } = await admin
        .from("relationships")
        .select("id, jeweller_id, karigar_id")
        .or(`jeweller_id.eq.${userId},karigar_id.eq.${userId}`);
      if (error) throw error;
      return data.map((r): Relationship => ({
        id: r.id,
        jewellerId: r.jeweller_id,
        karigarId: r.karigar_id,
      }));
    },

    async archiveLiveJobs(relationshipId) {
      // An UPDATE of jobs.archived_at only. Ledger entries and
      // confirmations are never updated or deleted.
      const { data, error } = await admin
        .from("jobs")
        .update({ archived_at: new Date().toISOString() })
        .eq("relationship_id", relationshipId)
        .is("archived_at", null)
        .select("id");
      if (error) throw error;
      return data.length;
    },

    async createDemoJob(rel, today) {
      // Same as supabase/seed.sql. wastage_bp is left out: the database
      // copies it from the relationship (3%).
      const { data: job, error: jobError } = await admin
        .from("jobs")
        .insert({
          relationship_id: rel.id,
          code: DEMO_JOB.code,
          description: DEMO_JOB.description,
          purity_ppt: DEMO_JOB.purityPpt,
          due_date: isoDatePlusDays(today, DEMO_JOB.dueInDays),
          occasion_date: isoDatePlusDays(today, DEMO_JOB.occasionInDays),
        })
        .select("id")
        .single();
      if (jobError) throw jobError;

      // With the service role nobody is "logged in" to the database, so
      // created_by and party_id are given here, as in seed.sql. The ledger
      // triggers still check they belong to the job's pair, and set the
      // entry number, time and hash.
      const { data: entry, error: entryError } = await admin
        .from("ledger_entries")
        .insert({
          job_id: job.id,
          kind: "issue",
          gross_mg: DEMO_JOB.issueGrossMg,
          note: DEMO_JOB.issueNote,
          created_by: rel.jewellerId,
        })
        .select("id")
        .single();
      if (entryError) throw entryError;

      const { error: confirmError } = await admin
        .from("entry_confirmations")
        .insert({
          entry_id: entry.id,
          party_id: rel.jewellerId,
          decision: "confirmed",
          channel: "app",
        });
      if (confirmError) throw confirmError;

      return job.id as string;
    },
  };
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (req.method !== "POST") {
    return json(405, { error: "Use POST" });
  }
  try {
    const result = await resetDemo(
      realDb(),
      bearerToken(req.headers.get("Authorization")),
    );
    return json(result.status, result.body);
  } catch (e) {
    // Log the details on the server; tell the app only that it failed.
    console.error("reset-demo failed", e);
    return json(500, { error: "Reset failed" });
  }
});
