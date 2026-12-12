// Supabase Auth "Send Email" hook: Baytar's sign-up (and other Auth) code emails, in Arabic then English, through the
// team's email relay.
// The logic is in hook.ts (unit tested). Deployed with verify_jwt off: Auth signs each call with the hook secret
// (SEND_EMAIL_HOOK_SECRET) instead of sending a user token. Turned on in the project's Auth settings
// (hook_send_email_uri = <project>/functions/v1/send-email).

import { createClient } from "npm:@supabase/supabase-js@2";
import { relayFromEnv } from "../_shared/mail_relay.ts";
import { outboxWriter } from "../_shared/outbox.ts";
import { handleSendEmail } from "./hook.ts";

const admin = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, {
  auth: { persistSession: false },
});

function inBackground(work: Promise<unknown>) {
  const runtime = (globalThis as { EdgeRuntime?: { waitUntil(p: Promise<unknown>): void } }).EdgeRuntime;
  runtime?.waitUntil(work);
}

Deno.serve((req) =>
  handleSendEmail(req, {
    secret: Deno.env.get("SEND_EMAIL_HOOK_SECRET"),
    relay: relayFromEnv(),
    outbox: outboxWriter(admin),
    background: inBackground,
  })
);
