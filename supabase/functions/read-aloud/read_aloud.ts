// What read-aloud does, without the Supabase and network wiring (index.ts
// gives the real pieces; read_aloud_test.ts gives fakes), in this order:
//
//   1. a login token and { entryId, language }            else 401 / 400
//   2. voice is set up (SARVAM_API_KEY in secrets)        else 503
//   3. the caller is one of the entry's two parties       else 404
//      (the entry is read with the caller's own rights, so row level
//      security decides; someone else's entry looks like no entry at all)
//   4. the sentence is built from a fixed template (speech.ts)
//   5. saved audio for exactly this sentence is reused    (no Sarvam call)
//   6. otherwise Sarvam speaks it, the WAV is saved in the private "voice"
//      bucket, and a link that works for 10 minutes is returned
//
// Any failure returns { error } with a plain message. The Sarvam key is
// never logged or sent back.

import { sha256Hex } from "../_shared/agent.ts";
import { isLanguage, type Language } from "../_shared/format.ts";
import { type EntryFacts, sentence } from "./speech.ts";

/** `fetch`, or a fake one in tests. */
export type Fetch = typeof fetch;

export const SARVAM_TTS_URL = "https://api.sarvam.ai/text-to-speech";
export const SARVAM_TIMEOUT_MS = 25_000;
/** How long the returned link works. */
export const SIGNED_URL_SECONDS = 600;

// bulbul:v4-flash is the model Sarvam recommends for new work, with voices
// made for each language. Changing a voice changes the file name (the hash
// below includes it), so old audio is never played with a new voice.
export const SARVAM_MODEL = "bulbul:v4-flash";
export const VOICES: Record<Language, { code: string; speaker: string }> = {
  en: { code: "en-IN", speaker: "ishita_en_numbers" },
  kn: { code: "kn-IN", speaker: "chaitra_kn_narration" },
  hi: { code: "hi-IN", speaker: "ishita_hi_numbers" },
  ta: { code: "ta-IN", speaker: "vijay_ta_narration" },
};

/** Reads, with the caller's own login. */
export interface VoiceDb {
  /** The logged-in user behind the token, or null if it isn't valid. */
  callerId(): Promise<string | null>;
  /** The entry, or null when it doesn't exist or isn't the caller's. */
  entry(entryId: string, callerId: string): Promise<EntryFacts | null>;
}

/** The private "voice" bucket (service role). */
export interface VoiceStore {
  /** A link to the file that works for [seconds], or null if no file. */
  signedUrl(path: string, seconds: number): Promise<string | null>;
  /** Saves a WAV file. Saving one that is already there is not an error. */
  upload(path: string, wav: Uint8Array): Promise<void>;
}

export type VoiceEnv = { apiKey: string | undefined; fetchFn?: Fetch };
export type VoiceResult = { status: number; body: Record<string, unknown> };

export class VoiceError extends Error {
  constructor(readonly status: number, message: string) {
    super(message);
    this.name = "VoiceError";
  }
}

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** voice/<entryId>/<language>-<hash>.wav (inside the "voice" bucket). */
export async function audioPath(
  entryId: string,
  language: Language,
  text: string,
): Promise<string> {
  const v = VOICES[language];
  const hash = await sha256Hex(`${SARVAM_MODEL}\n${v.speaker}\n${text}`);
  return `${entryId}/${language}-${hash}.wav`;
}

export async function runReadAloud(
  env: VoiceEnv,
  db: VoiceDb,
  store: VoiceStore,
  token: string | null,
  body: unknown,
): Promise<VoiceResult> {
  try {
    if (!token) throw new VoiceError(401, "Not logged in");

    const { entryId, language } = (body ?? {}) as Record<string, unknown>;
    if (typeof entryId !== "string" || !UUID.test(entryId)) {
      throw new VoiceError(400, "entryId must be an entry id");
    }
    if (!isLanguage(language)) {
      throw new VoiceError(400, "language must be en, kn, hi or ta");
    }

    if (!env.apiKey) {
      throw new VoiceError(503, "Voice is not set up on the server");
    }

    const callerId = await db.callerId();
    if (!callerId) throw new VoiceError(401, "Not logged in");

    const entry = await db.entry(entryId, callerId);
    if (!entry) throw new VoiceError(404, "Entry not found");

    const text = sentence(entry, language);
    const path = await audioPath(entryId, language, text);

    const saved = await store.signedUrl(path, SIGNED_URL_SECONDS);
    if (saved) {
      return { status: 200, body: { ok: true, url: saved, cached: true } };
    }

    const wav = await askSarvam(env.apiKey, text, language, env.fetchFn);
    await store.upload(path, wav);
    const url = await store.signedUrl(path, SIGNED_URL_SECONDS);
    if (!url) throw new Error("the saved audio has no link");
    return { status: 200, body: { ok: true, url, cached: false } };
  } catch (e) {
    if (e instanceof VoiceError) {
      return { status: e.status, body: { error: e.message } };
    }
    // Details stay on the server (never the key: it isn't in any error).
    console.error("read-aloud failed", e);
    return { status: 500, body: { error: "Voice failed" } };
  }
}

/**
 * Asks Sarvam to speak [text] and returns the WAV bytes. Throws a
 * VoiceError (502) with a plain message when Sarvam fails.
 *
 * The API, from docs.sarvam.ai ("Text to Speech"):
 *   POST https://api.sarvam.ai/text-to-speech
 *   header: api-subscription-key: <key>
 *   body:   { text, language_code, model, speaker, ... }
 *   reply:  { request_id, audios: ["<base64 WAV>"] }
 */
export async function askSarvam(
  apiKey: string,
  text: string,
  language: Language,
  fetchFn: Fetch = fetch,
  timeoutMs = SARVAM_TIMEOUT_MS,
): Promise<Uint8Array> {
  const v = VOICES[language];
  let res: Response;
  try {
    res = await fetchFn(SARVAM_TTS_URL, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "api-subscription-key": apiKey,
      },
      body: JSON.stringify({
        text,
        language_code: v.code,
        model: SARVAM_MODEL,
        speaker: v.speaker,
        // Lets Sarvam read numbers such as "47.7" as words.
        enable_preprocessing: true,
        output_audio_codec: "wav",
      }),
      signal: AbortSignal.timeout(timeoutMs),
    });
  } catch (e) {
    const timedOut = e instanceof DOMException && e.name === "TimeoutError";
    throw new VoiceError(
      502,
      timedOut
        ? "The voice service took too long to answer"
        : "Could not reach the voice service",
    );
  }

  if (!res.ok) {
    await res.body?.cancel();
    throw new VoiceError(
      502,
      `The voice service answered with an error (${res.status})`,
    );
  }

  let audios: unknown;
  try {
    audios = ((await res.json()) as { audios?: unknown } | null)?.audios;
  } catch {
    throw new VoiceError(
      502,
      "The voice service sent a reply that is not JSON",
    );
  }
  if (
    !Array.isArray(audios) || audios.length === 0 ||
    !audios.every((a) => typeof a === "string" && a.length > 0)
  ) {
    throw new VoiceError(502, "The voice service sent no audio");
  }

  let wav: Uint8Array;
  try {
    wav = Uint8Array.from(atob(audios.join("")), (c) => c.charCodeAt(0));
  } catch {
    throw new VoiceError(502, "The voice service sent audio we can't read");
  }
  // A WAV file starts with "RIFF".
  if (wav.length < 44 || new TextDecoder().decode(wav.slice(0, 4)) !== "RIFF") {
    throw new VoiceError(502, "The voice service sent audio we can't read");
  }
  return wav;
}
