-- QA L-9: the 12-hour rule of US-12/US-13 lives in one place, change_cutoff(). reschedule_appointment and
-- cancel_appointment read it, and my_appointments hands it to the app, which no longer keeps its own copy.
-- QA L-1: my_appointments also returns owner_joined_at, so the app keeps showing Join while an owner who already
-- joined may still reconnect (join_consultation allows that until the 30-minute slot ends).
-- reschedule_appointment and cancel_appointment are otherwise identical to 20261103090100 and 20261023130300.
-- Sprint 4: my_appointments also returns no_show_by and vet_joined_at (US-43) and follow_up_of (US-41).

create function public.change_cutoff() returns interval
language sql immutable as $$ select interval '12 hours' $$;

create or replace function public.reschedule_appointment(p_appointment uuid, p_new_slot uuid) returns void
language plpgsql security definer set search_path = public as $$
declare
  a public.appointments;
  s public.slots;
begin
  select * into a from public.appointments where id = p_appointment for update;
  if not found or a.owner_id <> auth.uid() then
    raise exception 'appointment_not_found';
  end if;
  if a.status <> 'booked' then
    raise exception 'not_booked';
  end if;
  if a.starts_at <= now() + public.change_cutoff() then
    raise exception 'too_late_to_change';
  end if;

  select * into s from public.slots where id = p_new_slot for update;
  if not found
     or s.vet_id <> a.vet_id
     or s.starts_at <= now() + public.change_cutoff()
     or exists (select 1 from public.appointments where slot_id = s.id and status <> 'cancelled') then
    raise exception 'slot_unavailable';
  end if;

  update public.appointments
    set slot_id = s.id, starts_at = s.starts_at, rescheduled_at = now(), reminder_sent_at = null
    where id = a.id;

  perform public.notify(a.vet_id, 'reschedule', 'تغيير موعد', 'غيّر المالك موعد استشارة معك.', '/vet/appointments');
exception
  when unique_violation then
    raise exception 'slot_unavailable';
end;
$$;

create or replace function public.cancel_appointment(p_appointment uuid) returns void
language plpgsql security definer set search_path = public as $$
declare
  a public.appointments;
begin
  select * into a from public.appointments where id = p_appointment for update;
  if not found or a.owner_id <> auth.uid() then
    raise exception 'appointment_not_found';
  end if;
  if a.status <> 'booked' then
    raise exception 'not_booked';
  end if;
  if a.starts_at <= now() + public.change_cutoff() then
    raise exception 'too_late_to_change';
  end if;
  -- The partial unique index only covers 'booked', so the slot is free for other owners again.
  update public.appointments set status = 'cancelled', cancelled_at = now() where id = a.id;
  perform public.notify(a.vet_id, 'cancellation', 'إلغاء موعد', 'ألغى المالك موعد استشارة معك.', '/vet/appointments');
end;
$$;

drop function public.my_appointments(uuid);
create function public.my_appointments(p_appointment uuid default null)
returns table (
  id uuid,
  case_id uuid,
  case_number text,
  animal_name text,
  vet_id uuid,
  vet_name text,
  starts_at timestamptz,
  status public.appointment_status,
  ended_at timestamptz,
  has_outcome boolean,
  vet_gender text,
  animal_species text,
  owner_joined_at timestamptz,
  change_cutoff_minutes integer,
  no_show_by text,
  follow_up_of uuid,
  vet_joined_at timestamptz
)
language sql stable security definer set search_path = public as $$
  select a.id, a.case_id, c.case_number, an.name, a.vet_id, p.full_name, a.starts_at, a.status, a.ended_at,
         exists (select 1 from public.consultation_outcomes o where o.appointment_id = a.id and o.status = 'approved'),
         vp.gender, an.species::text, a.owner_joined_at,
         (extract(epoch from public.change_cutoff()) / 60)::integer,
         a.no_show_by, a.follow_up_of, a.vet_joined_at
  from public.appointments a
  join public.cases c on c.id = a.case_id
  join public.animals an on an.id = c.animal_id
  join public.profiles p on p.id = a.vet_id
  left join public.vet_profiles vp on vp.id = a.vet_id
  where a.owner_id = auth.uid()
    and (p_appointment is null or a.id = p_appointment)
  order by a.starts_at
$$;
