-- US-41 Book a Follow-up Consultation.
-- After a completed consultation whose outcome the veterinarian approved, the owner can book a follow-up with the
-- same veterinarian for the same case, up to 14 days after the consultation, without creating a new case. The
-- follow-up points to the consultation it follows (appointments.follow_up_of, Sprint 4 shared schema); the outcome
-- and record pages of both consultations link to each other.

create function public.follow_up_window() returns interval
language sql immutable as $$ select interval '14 days' $$;

-- What the follow-up section shows for one of the owner's consultations.
-- state: 'available'   a follow-up can be booked until closes_at;
--        'booked'      a follow-up exists (follow_up_id, follow_up_starts_at, follow_up_status);
--        'closed'      the 14 days have passed;
--        'busy'        the case already has another booked consultation;
--        'unavailable' the consultation is not completed or its outcome is not approved.
-- follows_id / follows_starts_at: when this consultation is itself a follow-up, the one it follows.
create function public.follow_up_status(p_appointment uuid)
returns table (
  state text,
  closes_at timestamptz,
  vet_id uuid,
  vet_name text,
  follow_up_id uuid,
  follow_up_starts_at timestamptz,
  follow_up_status public.appointment_status,
  follows_id uuid,
  follows_starts_at timestamptz
)
language plpgsql stable security definer set search_path = public as $$
declare
  a public.appointments;
  f public.appointments;
  prev public.appointments;
  v_closes timestamptz;
  v_state text;
begin
  select * into a from public.appointments where id = p_appointment and owner_id = auth.uid();
  if not found then
    raise exception 'appointment_not_found';
  end if;
  v_closes := coalesce(a.ended_at, a.starts_at + interval '30 minutes') + public.follow_up_window();
  select * into f from public.appointments
    where follow_up_of = a.id and status not in ('cancelled', 'missed') order by created_at desc limit 1;
  if a.follow_up_of is not null then
    select * into prev from public.appointments where id = a.follow_up_of;
  end if;
  v_state := case
    when f.id is not null then 'booked'
    when a.status <> 'completed'
      or not exists (select 1 from public.consultation_outcomes o where o.appointment_id = a.id and o.status = 'approved')
      then 'unavailable'
    when now() > v_closes then 'closed'
    when exists (select 1 from public.appointments x where x.case_id = a.case_id and x.status = 'booked') then 'busy'
    else 'available'
  end;
  return query select v_state, v_closes, a.vet_id, (select p.full_name from public.profiles p where p.id = a.vet_id),
    f.id, f.starts_at, f.status, prev.id, prev.starts_at;
end;
$$;

-- Books p_slot of the same veterinarian as a follow-up of p_appointment. Returns the new appointment's id.
create function public.book_follow_up(p_appointment uuid, p_slot uuid) returns uuid
language plpgsql security definer set search_path = public as $$
declare
  a public.appointments;
  s public.slots;
  new_id uuid;
begin
  select * into a from public.appointments where id = p_appointment and owner_id = auth.uid() for update;
  if not found then
    raise exception 'appointment_not_found';
  end if;
  if a.status <> 'completed'
     or not exists (select 1 from public.consultation_outcomes o where o.appointment_id = a.id and o.status = 'approved') then
    raise exception 'follow_up_unavailable';
  end if;
  if now() > coalesce(a.ended_at, a.starts_at + interval '30 minutes') + public.follow_up_window() then
    raise exception 'follow_up_closed';
  end if;
  -- A follow-up that was cancelled or that one side missed (US-43) leaves room for another.
  if exists (select 1 from public.appointments where follow_up_of = a.id and status not in ('cancelled', 'missed')) then
    raise exception 'follow_up_exists';
  end if;
  if exists (select 1 from public.appointments where case_id = a.case_id and status = 'booked') then
    raise exception 'case_already_booked';
  end if;

  select * into s from public.slots where id = p_slot for update;
  if not found
     or s.vet_id <> a.vet_id
     or s.starts_at <= now()
     or not public.is_verified_vet(s.vet_id)
     or exists (select 1 from public.appointments where slot_id = p_slot and status <> 'cancelled') then
    raise exception 'slot_unavailable';
  end if;
  -- The follow-up itself must take place within the 14 days, not only be booked within them.
  if s.starts_at > coalesce(a.ended_at, a.starts_at + interval '30 minutes') + public.follow_up_window() then
    raise exception 'slot_after_window';
  end if;

  insert into public.appointments (slot_id, starts_at, case_id, owner_id, vet_id, follow_up_of)
  values (s.id, s.starts_at, a.case_id, a.owner_id, a.vet_id, a.id)
  returning id into new_id;

  perform public.notify(a.vet_id, 'booking', 'موعد متابعة', 'حجز مالك موعد متابعة لاستشارة سابقة معك.', '/vet/appointments');
  return new_id;
exception
  when unique_violation then
    raise exception 'slot_unavailable';
end;
$$;
