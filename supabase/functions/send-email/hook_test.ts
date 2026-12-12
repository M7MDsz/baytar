// Unit tests for the Send Email hook. Requests are signed exactly as Supabase Auth signs them (Standard Webhooks).
// No network: run with
//   deno test supabase/functions/send-email/

import { assert, assertEquals } from "jsr:@std/assert@1";
import { Webhook } from "npm:standardwebhooks@1.0.0";
import type { Mail, RelayResult } from "../_shared/mail_relay.ts";
import { handleSendEmail, type HookDeps, recipients } from "./hook.ts";

const RAW = btoa("baytar-hook-test-secret-32-bytes");
const SECRET = `v1,whsec_${RAW}`;

function signed(body: unknown, opts: { secret?: string; id?: string } = {}): Request {
  const payload = JSON.stringify(body);
  const id = opts.id ?? "msg_test_1";
  const now = new Date();
  const signature = new Webhook(opts.secret ?? RAW).sign(id, now, payload);
  return new Request("http://localhost/send-email", {
    method: "POST",
    body: payload,
    headers: {
      "content-type": "application/json",
      "webhook-id": id,
      "webhook-timestamp": String(Math.floor(now.getTime() / 1000)),
      "webhook-signature": signature,
    },
  });
}

function event(action: string, email = "new.owner@baytar.invalid", extra: Record<string, unknown> = {}) {
  return {
    user: { id: "u1", email, aud: "authenticated", role: "authenticated" },
    email_data: {
      email_action_type: action,
      token: "123456",
      token_hash: "h",
      redirect_to: "",
      site_url: "",
      ...extra,
    },
  };
}

function deps(result: RelayResult | Promise<RelayResult>, extra: Partial<HookDeps> = {}) {
  const relayed: Mail[] = [];
  const outboxed: string[] = [];
  const background: Promise<unknown>[] = [];
  const d: HookDeps = {
    secret: SECRET,
    relay: (m) => (relayed.push(m), Promise.resolve(result)),
    outbox: (to) => (outboxed.push(to), Promise.resolve()),
    background: (p) => background.push(p),
    log: () => {},
    ...extra,
  };
  return { d, relayed, outboxed, background };
}

const SENT: RelayResult = { ok: true, duplicate: false, tries: 1 };

Deno.test("a signed sign-up event sends the bilingual code email to the new account", async () => {
  const t = deps(SENT);
  const res = await handleSendEmail(signed(event("signup")), t.d);
  assertEquals(res.status, 200);
  assertEquals(await res.json(), {});
  assertEquals(t.relayed.length, 1);
  const m = t.relayed[0];
  assertEquals(m.to, "new.owner@baytar.invalid");
  assertEquals(m.subject, "رمز تفعيل حسابك في بيطار · Your Baytar activation code");
  assert(m.text.includes("123456") && m.html.includes("123456"));
  assert(m.html.includes('dir="rtl" lang="ar"') && m.html.includes('dir="ltr" lang="en"'), "Arabic and English parts");
  assert(m.text.indexOf("مرحباً بك في بيطار") < m.text.indexOf("Welcome to Baytar"), "Arabic first");
  assertEquals(m.id, "baytar-auth-msg_test_1-0", "the hook's own id, so an Auth retry is not mailed twice");
});

Deno.test("a request without a valid signature is refused and nothing is sent", async () => {
  const t = deps(SENT);
  const forged = signed(event("signup"), { secret: btoa("someone-else-secret-of-32-bytes!") });
  const res = await handleSendEmail(forged, t.d);
  assertEquals(res.status, 401);
  assertEquals(res.headers.get("content-type"), "application/json");
  assertEquals(t.relayed.length + t.outboxed.length, 0);
});

Deno.test("without the hook secret nothing is sent", async () => {
  const t = deps(SENT, { secret: undefined });
  assertEquals((await handleSendEmail(signed(event("signup")), t.d)).status, 500);
  assertEquals(t.relayed.length, 0);
});

Deno.test("only POST is accepted", async () => {
  const t = deps(SENT);
  assertEquals((await handleSendEmail(new Request("http://localhost/send-email"), t.d)).status, 405);
});

Deno.test("demo accounts (example.com) get their code in the outbox, not by mail", async () => {
  const t = deps(SENT);
  const res = await handleSendEmail(signed(event("signup", "new.owner@example.com")), t.d);
  assertEquals(res.status, 200);
  assertEquals(t.outboxed, ["new.owner@example.com"]);
  assertEquals(t.relayed.length, 0);
});

Deno.test("a clear relay refusal is reported, in the words the app maps to 'code not sent'", async () => {
  const t = deps({ ok: false, error: "daily quota reached", tries: 1 });
  const res = await handleSendEmail(signed(event("signup")), t.d);
  assertEquals(res.status, 500);
  const body = await res.json();
  assertEquals(body.error.http_code, 500);
  assert(String(body.error.message).toLowerCase().includes("sending confirmation"));
});

Deno.test("a slow relay does not hold up sign-up: the answer comes in time and the tries go on in the background", async () => {
  let finish!: (r: RelayResult) => void;
  const slow = new Promise<RelayResult>((done) => finish = done);
  const t = deps(slow, { waitMs: 10 });
  const res = await handleSendEmail(signed(event("signup")), t.d);
  assertEquals(res.status, 200);
  assertEquals(t.background.length, 1);
  finish(SENT);
  await t.background[0];
});

Deno.test("notification emails without a code are not sent", async () => {
  const t = deps(SENT);
  const res = await handleSendEmail(signed(event("password_changed_notification")), t.d);
  assertEquals(res.status, 200);
  assertEquals(t.relayed.length, 0);
});

Deno.test("a secure email change sends one code to the old address and the other to the new one", () => {
  assertEquals(
    recipients({ email: "old@gmail.com", new_email: "new@gmail.com" }, {
      email_action_type: "email_change",
      token: "111111",
      token_new: "222222",
    }),
    [{ to: "old@gmail.com", code: "111111" }, { to: "new@gmail.com", code: "222222" }],
  );
  assertEquals(
    recipients({ email: "old@gmail.com", new_email: "new@gmail.com" }, {
      email_action_type: "email_change",
      token_new: "222222",
    }),
    [{ to: "new@gmail.com", code: "222222" }],
  );
  assertEquals(recipients({ email: "a@gmail.com" }, { email_action_type: "signup", token: "333333" }), [{
    to: "a@gmail.com",
    code: "333333",
  }]);
  assertEquals(recipients({}, { email_action_type: "signup", token: "333333" }), []);
});
