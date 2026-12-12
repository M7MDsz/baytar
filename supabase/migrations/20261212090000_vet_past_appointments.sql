-- The veterinarian's past consultations (US-34 follow-up): every booking of the calling veterinarian that is over,
-- newest first. A booking is over once it was ended or closed as missed, or once its 30-minute slot has passed.
-- Same fields as vet_upcoming_appointments plus the status, who did not join and the end time, so the list can say
-- how each one finished. Cancelled bookings never appear.

create function public.vet_past_appointments()
returns table (
  appointment_id uuid,
  case_id uuid,
  starts_at timestamptz,
  animal_name text,
  species text,
  owner_first_name text,
  status public.appointment_status,
  no_show_by text,
  ended_at timestamptz
)
language sql stable security definer set search_path = public as $$
  select a.id, a.case_id, a.starts_at, an.name, an.species, split_part(btrim(p.full_name), ' ', 1),
         a.status, a.no_show_by, a.ended_at
  from public.appointments a
  join public.cases c on c.id = a.case_id
  join public.animals an on an.id = c.animal_id
  join public.profiles p on p.id = a.owner_id
  where a.vet_id = auth.uid()
    and a.status <> 'cancelled'
    and (a.status <> 'booked' or a.ended_at is not null or a.starts_at + interval '30 minutes' <= now())
  order by a.starts_at desc
  limit 200
$$;

revoke all on function public.vet_past_appointments() from public, anon;
grant execute on function public.vet_past_appointments() to authenticated;
