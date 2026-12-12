// Real email for Baytar. Messages go through an email relay: a small Google Apps Script web app in the team's bot
// Gmail account, which sends each message as that account (MailApp). Request (POST, JSON):
//   {secret, id, to, subject, text, html, name} -> {"ok": true} | {"ok": true, "duplicate": true} | {"ok": false, "error"}
// Google loses roughly one reply in four (an HTML error page, or the POST answered as a GET with "POST only"), so it is
// unknown whether that message went out. Every message therefore carries its own id, the relay skips an id it has
// already sent, and a lost reply is retried up to MAX_TRIES times. The relay's own refusals (unauthorized, bad
// recipient, daily quota reached) are final. Any other error is a Google exception the relay caught, most often a
// passing "server error, please try again later", so it is retried too. Pure apart from the `fetch` and `sleep` it is
// given, so it is unit tested.

export const SENDER_NAME = "Baytar · بيطار";
export const MAX_TRIES = 3;

export type Mail = { id: string; to: string; subject: string; text: string; html: string };
export type RelayConfig = { url?: string; secret?: string };
export type RelayResult =
  | { ok: true; duplicate: boolean; tries: number }
  | { ok: false; error: string; tries: number };
export type Relay = (mail: Mail) => Promise<RelayResult>;

/** The demo accounts use example.com addresses, which are reserved and can never receive mail (RFC 2606). */
export function isDemoAddress(email: string): boolean {
  return /@(?:[^@\s]+\.)?example\.(?:com|net|org)$/i.test(email.trim());
}

/** The relay's own refusals: sending the same message again cannot change them. */
export const FINAL_REFUSALS = ["unauthorized", "bad recipient", "daily quota reached"];

/** The relay's answer to one POST: sent, refused for good, or unknown (the reply was lost) and worth another try. */
export function readReply(status: number, body: string): { kind: "sent"; duplicate: boolean } | {
  kind: "refused" | "unknown";
  error: string;
} {
  let reply: unknown;
  try {
    reply = JSON.parse(body);
  } catch {
    return { kind: "unknown", error: `no_json_reply_${status}` };
  }
  if (!reply || typeof reply !== "object") return { kind: "unknown", error: `odd_reply_${status}` };
  const r = reply as { ok?: unknown; duplicate?: unknown; error?: unknown };
  if (r.ok === true) return { kind: "sent", duplicate: r.duplicate === true };
  const error = typeof r.error === "string" && r.error ? r.error : "refused";
  // "POST only" comes from doGet: Google turned the POST into a GET, so doPost may not have run.
  if (error === "POST only") return { kind: "unknown", error: "answered_as_get" };
  if (error === "refused" || FINAL_REFUSALS.includes(error)) return { kind: "refused", error };
  // A Google exception the relay caught, such as "Exception: Server error occurred. Please try again later." (in the
  // bot account's language). The relay marks an id as sent only after the email went out, so trying again is safe.
  return { kind: "unknown", error };
}

/**
 * Sends one message through the relay, trying again (same id, so it is never sent twice) while the outcome is
 * unknown. Never throws; the result says what happened. No URL, secret or message text is ever logged.
 */
export async function sendThroughRelay(
  mail: Mail,
  config: RelayConfig,
  opts: { fetcher?: typeof fetch; sleep?: (ms: number) => Promise<void>; timeoutMs?: number; pauseMs?: number } = {},
): Promise<RelayResult> {
  if (!config.url || !config.secret) return { ok: false, error: "relay_not_configured", tries: 0 };
  const fetcher = opts.fetcher ?? fetch;
  const sleep = opts.sleep ?? ((ms: number) => new Promise<void>((done) => setTimeout(done, ms)));
  const body = JSON.stringify({ secret: config.secret, name: SENDER_NAME, ...mail });
  let last = "unknown";
  for (let tries = 1; tries <= MAX_TRIES; tries++) {
    if (tries > 1) await sleep((opts.pauseMs ?? 1500) * (tries - 1));
    try {
      const res = await fetcher(config.url, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body,
        redirect: "follow",
        signal: AbortSignal.timeout(opts.timeoutMs ?? 20_000),
      });
      const reply = readReply(res.status, await res.text());
      if (reply.kind === "sent") return { ok: true, duplicate: reply.duplicate, tries };
      if (reply.kind === "refused") return { ok: false, error: reply.error, tries };
      last = reply.error;
    } catch (e) {
      last = e instanceof DOMException && e.name === "TimeoutError" ? "timeout" : "network";
    }
  }
  return { ok: false, error: last, tries: MAX_TRIES };
}

/** The relay settings from the function's secrets (EMAIL_RELAY_URL, EMAIL_RELAY_SECRET). */
export function relayFromEnv(get: (name: string) => string | undefined = (n) => Deno.env.get(n)): Relay {
  const config = { url: get("EMAIL_RELAY_URL"), secret: get("EMAIL_RELAY_SECRET") };
  return (mail) => sendThroughRelay(mail, config);
}

/** Writes a message to public.mail_outbox, which the class-demo inbox shows (demo accounts, and relay failures). */
export type Outbox = (to: string, subject: string, body: string) => Promise<void>;

/**
 * Where one message goes. Demo addresses go to the outbox and nothing is mailed. Real addresses go through the relay;
 * if the relay fails for good the message is kept in the outbox too, so the team can still see it and why it failed.
 */
export async function deliver(
  mail: Mail,
  deps: { relay: Relay; outbox: Outbox; log?: (line: string) => void },
): Promise<{ via: "outbox" } | { via: "relay"; result: RelayResult }> {
  const log = deps.log ?? console.log;
  if (isDemoAddress(mail.to)) {
    await deps.outbox(mail.to, mail.subject, mail.text);
    return { via: "outbox" };
  }
  const result = await deps.relay(mail);
  if (result.ok) {
    log(`mail ${mail.id}: sent through the relay (tries ${result.tries}${result.duplicate ? ", duplicate" : ""})`);
  } else {
    log(`mail ${mail.id}: relay failed (${result.error}, tries ${result.tries}); kept in mail_outbox`);
    await deps.outbox(mail.to, mail.subject, mail.text).catch(() => {});
  }
  return { via: "relay", result };
}
