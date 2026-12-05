// US-40 Reset a Forgotten Password. Two steps, both without signing in:
//   {action: "request", email}                  -> a 6-digit code for that email
//   {action: "confirm", email, code, password}  -> the new password, and every session of the account signed out
// The code is Supabase's own recovery code (generateLink), so it lasts 10 minutes (otp_expiry) and works once.
// The answer to "request" is the same whether or not the email has an account, so it reveals nothing.
// Delivery: until the Baytar Gmail is set up as the mail server, the message goes to public.mail_outbox, which the
// local demo inbox shows (see the US-40 migration).

import { createClient, type SupabaseClient } from "npm:@supabase/supabase-js@2";
import { MAX_WRONG_CODES, normalCode, normalEmail, passwordProblem, resetMessage, waitSeconds } from "./rules.ts";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: { ...cors, "Content-Type": "application/json" } });
}

async function deliver(admin: SupabaseClient, email: string, code: string) {
  const { subject, body } = resetMessage(code);
  await admin.from("mail_outbox").delete().lt("created_at", new Date(Date.now() - 86_400_000).toISOString());
  await admin.from("mail_outbox").insert({ to_email: email, subject, body });
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });

  const input = await req.json().catch(() => ({}));
  const email = normalEmail(input.email);
  if (!email) return json({ error: "bad_email" }, 400);

  const url = Deno.env.get("SUPABASE_URL")!;
  const admin = createClient(url, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, { auth: { persistSession: false } });
  const now = new Date();
  const { data: row } = await admin.from("password_reset_requests").select().eq("email", email).maybeSingle();

  if (input.action === "request") {
    const wait = waitSeconds(row?.requested_at, now);
    if (wait > 0) return json({ error: "wait", retry_after: wait }, 429);
    await admin.from("password_reset_requests").upsert({ email, requested_at: now.toISOString(), wrong_codes: 0 });
    const { data, error } = await admin.auth.admin.generateLink({ type: "recovery", email });
    const code = data?.properties?.email_otp;
    if (!error && code) await deliver(admin, email, code);
    return json({ ok: true });
  }

  if (input.action === "confirm") {
    const code = normalCode(input.code);
    if (!code) return json({ error: "invalid_code" }, 400);
    const problem = passwordProblem(input.password);
    if (problem) return json({ error: problem }, 400);
    if (!row) return json({ error: "invalid_code" }, 400);
    if (row.wrong_codes >= MAX_WRONG_CODES) return json({ error: "too_many_attempts" }, 429);

    const anon = createClient(url, Deno.env.get("SUPABASE_ANON_KEY")!, { auth: { persistSession: false } });
    const { data, error } = await anon.auth.verifyOtp({ email, token: code, type: "recovery" });
    if (error || !data.user || !data.session) {
      await admin.from("password_reset_requests").update({ wrong_codes: row.wrong_codes + 1 }).eq("email", email);
      return json({ error: "invalid_code" }, 400);
    }
    const { error: updateError } = await admin.auth.admin.updateUserById(data.user.id, { password: input.password });
    if (updateError) return json({ error: "weak_password" }, 400);
    // Every session of the account ends, including any on a lost or shared device.
    await admin.auth.admin.signOut(data.session.access_token, "global");
    await admin.from("password_reset_requests").delete().eq("email", email);
    // A forgotten password often follows failed attempts; the new password starts with a clean count (US-30).
    await admin.from("login_attempts").delete().eq("email", email);
    await admin.from("login_attempts_by_client").delete().eq("email", email);
    return json({ ok: true });
  }

  return json({ error: "bad_request" }, 400);
});
