// Calling a Lyzr Studio agent and reading its reply.
//
// The API, from Lyzr's docs ("Chat With Agent (Inference v3)"):
//   POST https://agent-prod.studio.lyzr.ai/v3/inference/chat/
//   headers: Content-Type: application/json, x-api-key: <LYZR_API_KEY>
//   body:    { user_id, agent_id, session_id, message }  (all strings)
//   reply:   { "response": "<the agent's text>" }
// Our agents are told to answer with JSON, so "response" should hold a JSON
// object as text. The docs list no error codes or time limits, so any
// non-200 answer, a timeout or a reply that isn't that JSON is a failure.
//
// The key is read from the environment by index.ts and passed in here. It is
// never logged or sent back to the app.

export const LYZR_CHAT_URL =
  "https://agent-prod.studio.lyzr.ai/v3/inference/chat/";

/** How long to wait for Lyzr before giving up. */
export const LYZR_TIMEOUT_MS = 25_000;

/** A failure with an HTTP status and a plain message for the app. */
export class AgentError extends Error {
  constructor(readonly status: number, message: string) {
    super(message);
    this.name = "AgentError";
  }
}

export type LyzrCall = {
  apiKey: string;
  agentId: string;
  /** Who is asking (the caller's id), so Lyzr's logs can tell users apart. */
  userId: string;
  /** The input, as a JSON text. */
  message: string;
};

/** `fetch`, or a fake one in tests. */
export type Fetch = typeof fetch;

/**
 * Sends [call] to Lyzr and returns the agent's reply as a parsed JSON object.
 * Throws an AgentError (502) when Lyzr fails or the reply isn't JSON.
 */
export async function askLyzr(
  call: LyzrCall,
  fetchFn: Fetch = fetch,
  timeoutMs = LYZR_TIMEOUT_MS,
): Promise<Record<string, unknown>> {
  let res: Response;
  try {
    res = await fetchFn(LYZR_CHAT_URL, {
      method: "POST",
      headers: { "Content-Type": "application/json", "x-api-key": call.apiKey },
      body: JSON.stringify({
        user_id: call.userId,
        agent_id: call.agentId,
        // A new session every time, so one answer never leans on another.
        session_id: `${call.agentId}-${crypto.randomUUID()}`,
        message: call.message,
      }),
      signal: AbortSignal.timeout(timeoutMs),
    });
  } catch (e) {
    const timedOut = e instanceof DOMException && e.name === "TimeoutError";
    throw new AgentError(
      502,
      timedOut
        ? "The AI service took too long to answer"
        : "Could not reach the AI service",
    );
  }

  if (!res.ok) {
    // Read and drop the body; it may echo our request.
    await res.body?.cancel();
    throw new AgentError(
      502,
      `The AI service answered with an error (${res.status})`,
    );
  }

  let body: unknown;
  try {
    body = await res.json();
  } catch {
    throw new AgentError(502, "The AI service sent a reply that is not JSON");
  }
  const response = (body as { response?: unknown } | null)?.response;
  return parseAgentReply(response);
}

/**
 * The agent's reply as an object. Accepts a JSON object as text (also
 * wrapped in ```json fences, which models sometimes add) or an object.
 */
export function parseAgentReply(response: unknown): Record<string, unknown> {
  let value: unknown = response;
  if (typeof response === "string") {
    const text = response.trim()
      .replace(/^```(?:json)?\s*/i, "")
      .replace(/\s*```$/, "");
    try {
      value = JSON.parse(text);
    } catch {
      throw new AgentError(502, "The AI reply was not in the expected format");
    }
  }
  if (value === null || typeof value !== "object" || Array.isArray(value)) {
    throw new AgentError(502, "The AI reply was not in the expected format");
  }
  return value as Record<string, unknown>;
}

/** A non-empty string after trimming, or an AgentError naming the field. */
export function requireText(value: unknown, field: string): string {
  if (typeof value !== "string" || value.trim() === "") {
    throw new AgentError(502, `The AI reply has no ${field}`);
  }
  return value.trim();
}
