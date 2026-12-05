-- US-40 Reset a Forgotten Password: "every session is signed out" must hold at once (QA of 5 Dec 2026).
-- The reset removes every session of the account in Supabase Auth, but an access token Auth already issued stays
-- valid until it expires (up to an hour), so a phone that was signed in could still read and change data.
-- PostgREST runs refuse_ended_session() before every API request: a signed-in request whose session no longer exists
-- is refused with 401 and the code session_ended. The app also checks its session (lib/core/session.dart) and signs
-- out on that device.

create function public.refuse_ended_session() returns void
language plpgsql stable security definer set search_path = '' as $$
declare
  claims jsonb := nullif(current_setting('request.jwt.claims', true), '')::jsonb;
begin
  if claims ->> 'role' = 'authenticated' and claims ? 'session_id'
     and not exists (select 1 from auth.sessions s where s.id = (claims ->> 'session_id')::uuid) then
    raise sqlstate 'PGRST' using
      message = '{"code":"session_ended","message":"This session has ended. Sign in again."}',
      detail = '{"status":401,"headers":{}}';
  end if;
end;
$$;

revoke execute on function public.refuse_ended_session() from public;
grant execute on function public.refuse_ended_session() to anon, authenticated, service_role;

do $$
begin
  if exists (select 1 from pg_roles where rolname = 'authenticator') then
    alter role authenticator set pgrst.db_pre_request = 'public.refuse_ended_session';
  end if;
end;
$$;

notify pgrst, 'reload config';
