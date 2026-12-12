// Supabase Auth "Send Email" hook (US-29 / US-31 sign-up codes, and any other Auth email with a code).
// With the hook on, Supabase Auth sends no email itself: it POSTs {user, email_data} here, signed the Standard
// Webhooks way with the hook secret, and this function writes the email, Arabic then English
// (_shared/email_templates.ts), and sends it through the team's email relay (_shared/mail_relay.ts). Demo accounts
// (@example.com) go to public.mail_outbox.
// Auth waits about 5 seconds for an answer, so the relay gets WAIT_MS: when it has answered by then, a refusal is
// reported (the app shows "the code could not be sent"); when it is still trying, the answer is "sent" and the tries
// go on in the background with the same message id, so a slow or lost relay reply never sends the code twice.

import { Webhook } from "npm:standardwebhooks@1.0.0";
import { authEmail } from "../_shared/email_templates.ts";
import { deliver, type Mail, type Outbox, type Relay } from "../_shared/mail_relay.ts";

export const WAIT_MS = 3000;

export type HookDeps = {
  /** SEND_EMAIL_HOOK_SECRET, as Supabase shows it: "v1,whsec_<base64>". */
  secret: string | undefined;
  relay: Relay;
  outbox: Outbox;
  /** Keeps work running after the answer (EdgeRuntime.waitUntil). */
  background: (work: Promise<unknown>) => void;
  waitMs?: number;
  log?: (line: string) => void;
};

type HookUser = { email?: string; new_email?: string };
type EmailData = { email_action_type?: string; token?: string; token_new?: string };

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: { "Content-Type": "application/json" } });
}

/** The error shape Supabase Auth expects from a hook. The message matches the one the app maps to "code not sent". */
function failure(status: number, message: string): Response {
  return json({ error: { http_code: status, message } }, status);
}

/**
 * Who gets which code. A secure email change sends two codes: `token` to the current address and `token_new` to the
 * new one (Supabase's own naming, kept for compatibility). Every other email is one code to the account's address.
 */
export function recipients(user: HookUser, data: EmailData): { to: string; code: string }[] {
  if (data.email_action_type === "email_change") {
    if (data.token && data.token_new && user.email && user.new_email) {
      return [{ to: user.email, code: data.token }, { to: user.new_email, code: data.token_new }];
    }
    const to = user.new_email || user.email;
    const code = data.token || data.token_new;
    return to && code ? [{ to, code }] : [];
  }
  return user.email && data.token ? [{ to: user.email, code: data.token }] : [];
}

export async function handleSendEmail(req: Request, deps: HookDeps): Promise<Response> {
  if (req.method !== "POST") return failure(405, "POST only");
  if (!deps.secret) return failure(500, "Error sending confirmation email: hook secret not set");
  const payload = await req.text();
  let event: { user?: HookUser; email_data?: EmailData };
  try {
    const wh = new Webhook(deps.secret.replace(/^v1,/, "").replace(/^whsec_/, ""));
    event = wh.verify(payload, Object.fromEntries(req.headers)) as typeof event;
  } catch {
    return failure(401, "invalid signature");
  }

  const action = event.email_data?.email_action_type ?? "";
  const hookId = req.headers.get("webhook-id") || crypto.randomUUID();
  const mails: Mail[] = [];
  for (const [i, r] of recipients(event.user ?? {}, event.email_data ?? {}).entries()) {
    const email = authEmail(action, r.code);
    if (email) mails.push({ id: `baytar-auth-${hookId}-${i}`, to: r.to, ...email });
  }
  // Notification emails (no code) are turned off for Baytar; anything else without a code is not sent.
  if (mails.length === 0) return json({});

  const delivery = Promise.all(mails.map((mail) => deliver(mail, deps)));
  let timer: ReturnType<typeof setTimeout> | undefined;
  const waiting = new Promise<"waiting">((done) => timer = setTimeout(() => done("waiting"), deps.waitMs ?? WAIT_MS));
  try {
    const outcome = await Promise.race([delivery, waiting]);
    if (outcome === "waiting") {
      deps.background(delivery.catch(() => {}));
      return json({});
    }
    const refused = outcome.find((d) => d.via === "relay" && !d.result.ok);
    return refused ? failure(500, "Error sending confirmation email") : json({});
  } catch (e) {
    (deps.log ?? console.error)(`send-email: ${e instanceof Error ? e.message : "failed"}`);
    return failure(500, "Error sending confirmation email");
  } finally {
    clearTimeout(timer);
  }
}
