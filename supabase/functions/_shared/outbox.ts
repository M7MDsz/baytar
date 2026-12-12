// public.mail_outbox writer (see the US-40 migration). Only the service role can read or write the table.
import type { SupabaseClient } from "npm:@supabase/supabase-js@2";
import type { Outbox } from "./mail_relay.ts";

/** Keeps a message in the outbox; messages older than a day are removed on the way. */
export function outboxWriter(admin: SupabaseClient): Outbox {
  return async (to, subject, body) => {
    await admin.from("mail_outbox").delete().lt("created_at", new Date(Date.now() - 86_400_000).toISOString());
    const { error } = await admin.from("mail_outbox").insert({ to_email: to, subject, body });
    if (error) throw new Error(`mail_outbox: ${error.message}`);
  };
}
