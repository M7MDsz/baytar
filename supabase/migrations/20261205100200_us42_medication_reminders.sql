-- US-42 Get Medication Reminders.
-- The owner turns on a reminder for a medicine in the treatment note (US-37), with the times of day (Riyadh time)
-- and for how many days. A job every minute sends an in-app notification (and a push where the phone has one, US-35)
-- at each dose time until the course ends. The owner can turn it off at any time. A reminder on a note that a
-- newer note corrects stops on its own: the correction is what the owner follows now.

create table public.medication_reminders (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles (id) on delete cascade,
  note_id uuid not null references public.treatment_notes (id) on delete cascade,
  position smallint not null,
  medicine_name text not null,
  dose text not null,
  dose_times time[] not null check (cardinality(dose_times) between 1 and 6),
  starts_on date not null,
  ends_on date not null check (ends_on >= starts_on and ends_on <= starts_on + 89),
  created_at timestamptz not null default now(),
  unique (note_id, position)
);

-- One row per dose already announced, so a dose is never announced twice.
create table public.medication_reminder_doses (
  reminder_id uuid not null references public.medication_reminders (id) on delete cascade,
  due_at timestamptz not null,
  sent_at timestamptz not null default now(),
  primary key (reminder_id, due_at)
);

alter table public.medication_reminders enable row level security;
alter table public.medication_reminder_doses enable row level security;

create policy medication_reminders_owner_select on public.medication_reminders
  for select to authenticated using (owner_id = auth.uid());

revoke insert, update, delete on public.medication_reminders from anon, authenticated;
revoke all on public.medication_reminder_doses from anon, authenticated;

-- The next dose time after now, or null when the course is over.
create function public.medication_reminder_next(m public.medication_reminders) returns timestamptz
language sql stable set search_path = public as $$
  select min((d::date + t) at time zone 'Asia/Riyadh')
  from generate_series(greatest(m.starts_on, (now() at time zone 'Asia/Riyadh')::date), m.ends_on, interval '1 day') d,
       unnest(m.dose_times) t
  where (d::date + t) at time zone 'Asia/Riyadh' > now()
$$;

-- p_times: 'HH:MM' in Riyadh time, 1 to 6 different times; p_days: 1 to 90, counting today. Returns the next dose.
create function public.set_medication_reminder(p_note uuid, p_position int, p_times text[], p_days int)
returns timestamptz
language plpgsql security definer set search_path = public as $$
declare
  n public.treatment_notes;
  med public.treatment_note_medicines;
  v_times time[];
  v_today date := (now() at time zone 'Asia/Riyadh')::date;
  m public.medication_reminders;
begin
  select tn.* into n from public.treatment_notes tn
    join public.appointments a on a.id = tn.appointment_id
    where tn.id = p_note and a.owner_id = auth.uid();
  if not found then
    raise exception 'note_not_found';
  end if;
  if exists (select 1 from public.treatment_notes x where x.corrects_note_id = n.id) then
    raise exception 'note_corrected';
  end if;
  select * into med from public.treatment_note_medicines where note_id = n.id and position = p_position;
  if not found then
    raise exception 'medicine_not_found';
  end if;
  if p_times is null or cardinality(p_times) not between 1 and 6
     or exists (select 1 from unnest(p_times) x where x !~ '^([01][0-9]|2[0-3]):[0-5][0-9]$') then
    raise exception 'bad_times';
  end if;
  select array_agg(distinct x::time order by x::time) into v_times from unnest(p_times) x;
  if cardinality(v_times) <> cardinality(p_times) then
    raise exception 'bad_times';
  end if;
  if p_days is null or p_days not between 1 and 90 then
    raise exception 'bad_days';
  end if;

  insert into public.medication_reminders
    (owner_id, note_id, position, medicine_name, dose, dose_times, starts_on, ends_on)
  values (auth.uid(), n.id, p_position, med.name, med.dose, v_times, v_today, v_today + p_days - 1)
  on conflict (note_id, position) do update
    set dose_times = excluded.dose_times, starts_on = excluded.starts_on, ends_on = excluded.ends_on
  returning * into m;
  return public.medication_reminder_next(m);
end;
$$;

create function public.stop_medication_reminder(p_note uuid, p_position int) returns void
language sql security definer set search_path = public as $$
  delete from public.medication_reminders where note_id = p_note and position = p_position and owner_id = auth.uid()
$$;

-- The owner's reminders for one consultation's notes, for the reminder section.
create function public.my_medication_reminders(p_appointment uuid)
returns table (
  note_id uuid,
  "position" smallint,
  medicine_name text,
  dose text,
  dose_times text[],
  starts_on date,
  ends_on date,
  next_due_at timestamptz
)
language sql stable security definer set search_path = public as $$
  select m.note_id, m.position, m.medicine_name, m.dose,
         array(select to_char(t, 'HH24:MI') from unnest(m.dose_times) t order by t),
         m.starts_on, m.ends_on, public.medication_reminder_next(m)
  from public.medication_reminders m
  join public.treatment_notes n on n.id = m.note_id
  where m.owner_id = auth.uid() and n.appointment_id = p_appointment
  order by m.position
$$;

-- Every minute: announce each dose that fell due in the last 15 minutes and was not announced yet.
create function public.send_due_medication_reminders() returns integer
language plpgsql security definer set search_path = public as $$
declare
  r record;
  v_now timestamptz := now();
  v_today date := (now() at time zone 'Asia/Riyadh')::date;
  v_sent integer := 0;
begin
  for r in
    select m.id, m.owner_id, m.medicine_name, m.dose, n.appointment_id, an.name as animal_name, due.due_at
    from public.medication_reminders m
    join public.treatment_notes n on n.id = m.note_id
    join public.cases c on c.id = n.case_id
    join public.animals an on an.id = c.animal_id
    cross join lateral (
      select (d::date + t) at time zone 'Asia/Riyadh' as due_at
      from generate_series(greatest(m.starts_on, v_today - 1), least(m.ends_on, v_today), interval '1 day') d,
           unnest(m.dose_times) t
    ) due
    where due.due_at <= v_now and due.due_at > v_now - interval '15 minutes'
      and not exists (select 1 from public.treatment_notes x where x.corrects_note_id = m.note_id)
  loop
    insert into public.medication_reminder_doses (reminder_id, due_at) values (r.id, r.due_at) on conflict do nothing;
    if found then
      perform public.notify(r.owner_id, 'reminder', 'موعد دواء ' || r.animal_name,
        'حان وقت ' || r.medicine_name || ' (' || r.dose || ').', '/outcomes/' || r.appointment_id);
      v_sent := v_sent + 1;
    end if;
  end loop;
  return v_sent;
end;
$$;

revoke execute on function public.send_due_medication_reminders() from public, anon, authenticated;

select cron.schedule('medication-reminders', '* * * * *', 'select public.send_due_medication_reminders()');
