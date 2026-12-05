-- US-40 Reset a Forgotten Password.
-- The password-reset function sends a 6-digit code (Supabase's own recovery code, 10 minutes, single use) and then
-- sets the new password with it. These two tables are its bookkeeping; only the function (service role) uses them.

-- One row per email with a code in play: when the last code was requested (one request a minute) and how many
-- wrong codes were entered since (5 wrong codes and the email needs a new code).
create table public.password_reset_requests (
  email text primary key check (email = lower(email)),
  requested_at timestamptz not null default now(),
  wrong_codes smallint not null default 0
);

-- Messages the server would email. Until the Baytar Gmail is connected as the mail server (SMTP), the reset code
-- is delivered here and shown by the local demo inbox; messages older than a day are removed on the next send.
create table public.mail_outbox (
  id uuid primary key default gen_random_uuid(),
  to_email text not null,
  subject text not null,
  body text not null,
  created_at timestamptz not null default now()
);

create index mail_outbox_recent on public.mail_outbox (created_at desc);

alter table public.password_reset_requests enable row level security;
alter table public.mail_outbox enable row level security;
revoke all on public.password_reset_requests, public.mail_outbox from anon, authenticated;
