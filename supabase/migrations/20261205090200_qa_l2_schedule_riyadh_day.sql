-- QA L-2: "today" in the vet's schedule starts at midnight in Riyadh, not at midnight UTC (03:00 in Riyadh), so a
-- slot between 00:00 and 03:00 Riyadh time is no longer hidden. Otherwise identical to 20261023110200.

create or replace function public.my_schedule()
returns table (id uuid, starts_at timestamptz, ends_at timestamptz, booked boolean)
language sql stable security definer set search_path = public as $$
  select s.id, s.starts_at, s.ends_at,
         exists (select 1 from public.appointments a where a.slot_id = s.id and a.status <> 'cancelled')
  from public.slots s
  where s.vet_id = auth.uid()
    and s.ends_at > (date_trunc('day', now() at time zone 'Asia/Riyadh') at time zone 'Asia/Riyadh')
  order by s.starts_at
$$;
