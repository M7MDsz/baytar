-- US-43 Mark a No-Show.
-- 15 minutes after the start, someone who joined a consultation can report that the other side never joined: the
-- veterinarian reports the owner, or the owner reports the veterinarian. The consultation closes as 'missed'
-- (Sprint 4 shared schema) with no_show_by naming who did not join, and the other side is notified. The case has
-- no booked consultation any more, so the owner can book again straight away.

create function public.no_show_after() returns interval
language sql immutable as $$ select interval '15 minutes' $$;

-- Returns who did not join: 'owner' or 'vet'.
create function public.report_no_show(p_appointment uuid) returns text
language plpgsql security definer set search_path = public as $$
declare
  a public.appointments;
  by_owner boolean;
  v_absent text;
begin
  select * into a from public.appointments where id = p_appointment for update;
  if not found or auth.uid() is null or auth.uid() not in (a.owner_id, a.vet_id) then
    raise exception 'appointment_not_found';
  end if;
  by_owner := a.owner_id = auth.uid();
  if a.status <> 'booked' or a.ended_at is not null then
    raise exception 'not_booked';
  end if;
  if now() < a.starts_at + public.no_show_after() then
    raise exception 'too_early_for_no_show';
  end if;
  -- Only someone who was there can say the other side was not.
  if (by_owner and a.owner_joined_at is null) or (not by_owner and a.vet_joined_at is null) then
    raise exception 'join_first';
  end if;
  if (by_owner and a.vet_joined_at is not null) or (not by_owner and a.owner_joined_at is not null) then
    raise exception 'other_side_joined';
  end if;

  v_absent := case when by_owner then 'vet' else 'owner' end;
  update public.appointments set status = 'missed', no_show_by = v_absent, ended_at = now() where id = a.id;

  if by_owner then
    perform public.notify(a.vet_id, 'no_show', 'استشارة فائتة',
      'أبلغ المالك أنك لم تنضم إلى الاستشارة في موعدها.', '/vet/appointments');
  else
    perform public.notify(a.owner_id, 'no_show', 'لم تنضم إلى الاستشارة',
      'انتظرك الطبيب ولم تنضم في الموعد. يمكنك حجز موعد جديد للحالة نفسها.', '/appointments/' || a.id);
  end if;
  return v_absent;
end;
$$;

-- A missed consultation never took place, so it gets no outcome and no treatment note: the veterinarian who joined
-- alone could otherwise still document one, and the owner would see an outcome of a consultation that never happened.
create function public.refuse_missed_consultation() returns trigger
language plpgsql set search_path = public as $$
begin
  if exists (select 1 from public.appointments where id = new.appointment_id and status = 'missed') then
    raise exception 'consultation_missed';
  end if;
  return new;
end;
$$;

create trigger consultation_outcomes_not_missed
  before insert or update on public.consultation_outcomes
  for each row execute function public.refuse_missed_consultation();

create trigger treatment_notes_not_missed
  before insert on public.treatment_notes
  for each row execute function public.refuse_missed_consultation();

-- A missed consultation still belongs to the veterinarian who held it: the case, its animal and its files stay
-- readable for them (US-17), so the case page does not turn into "not assigned to you" right after the report.
-- Otherwise identical to 20261023130400.
create or replace function public.is_assigned_vet(p_case uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.appointments
    where case_id = p_case and vet_id = auth.uid() and status in ('booked', 'completed', 'missed')
  )
$$;

create or replace function public.can_vet_see_animal(p_animal uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.appointments a join public.cases c on c.id = a.case_id
    where c.animal_id = p_animal and a.vet_id = auth.uid() and a.status in ('booked', 'completed', 'missed')
  )
$$;
