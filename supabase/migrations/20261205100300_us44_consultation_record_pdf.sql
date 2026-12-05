-- US-44 Share a Consultation Record as PDF.
-- The owner downloads one past consultation (US-23) as a PDF to show an in-person clinic. consultation_record_document
-- gives the app everything the PDF shows about that one consultation and nothing from any other case: the animal,
-- the owner, the veterinarian and license number, the case description, the approved outcome, the treatment notes
-- (US-37) and the referral (US-21). Each record gets a verification code printed on the PDF; anyone holding the
-- PDF can check it with verify_consultation_record, which confirms the record without showing its medical details.

create table public.record_verifications (
  appointment_id uuid primary key references public.appointments (id) on delete cascade,
  code text not null unique check (code ~ '^BTR-[A-HJ-NP-Z2-9]{4}-[A-HJ-NP-Z2-9]{4}$'),
  created_at timestamptz not null default now()
);

alter table public.record_verifications enable row level security;
revoke all on public.record_verifications from anon, authenticated;

-- BTR-XXXX-XXXX from a random UUID, in letters and digits that cannot be misread (no I, O, 0, 1).
create function public.new_record_code() returns text
language sql volatile as $$
  with b as (select decode(replace(gen_random_uuid()::text, '-', ''), 'hex') as bytes)
  select 'BTR-' || string_agg(
           substr('ABCDEFGHJKLMNPQRSTUVWXYZ23456789', get_byte(b.bytes, i) % 32 + 1, 1)
             || case when i = 3 then '-' else '' end,
           '' order by i)
  from b, generate_series(0, 7) i
$$;

create function public.consultation_record_document(p_appointment uuid) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  a public.appointments;
  o public.consultation_outcomes;
  v_code text;
begin
  select * into a from public.appointments where id = p_appointment and owner_id = auth.uid();
  if not found then
    raise exception 'record_not_found';
  end if;
  select * into o from public.consultation_outcomes where appointment_id = a.id and status = 'approved';
  if not found then
    raise exception 'record_not_ready';
  end if;

  insert into public.record_verifications (appointment_id, code) values (a.id, public.new_record_code())
    on conflict (appointment_id) do nothing;
  select code into v_code from public.record_verifications where appointment_id = a.id;

  return (
    select jsonb_build_object(
      'record_code', v_code,
      'generated_at', now(),
      'case_number', c.case_number,
      'starts_at', a.starts_at,
      'started_at', a.started_at,
      'ended_at', a.ended_at,
      'description', c.description,
      'animal', jsonb_build_object(
        'name', an.name, 'species', an.species, 'breed', an.breed, 'sex', an.sex,
        'age_years', an.age_years, 'birth_date', an.birth_date, 'weight_kg', an.weight_kg,
        'conditions', an.conditions, 'allergies', an.allergies),
      'owner', jsonb_build_object('full_name', op.full_name, 'mobile', op.mobile),
      'vet', jsonb_build_object('full_name', vp.full_name, 'license_number', v.license_number, 'specialties', v.specialties),
      'outcome', jsonb_build_object(
        'findings', o.findings, 'guidance', o.guidance, 'owner_notes', o.owner_notes, 'approved_at', o.approved_at),
      'notes', coalesce((
        select jsonb_agg(jsonb_build_object(
                 'id', n.id, 'issued_at', n.issued_at, 'care_instructions', n.care_instructions,
                 'corrects_note_id', n.corrects_note_id, 'license_number', n.license_number, 'vet_name', n.vet_name,
                 'medicines', coalesce((
                   select jsonb_agg(jsonb_build_object('name', m.name, 'dose', m.dose, 'frequency', m.frequency,
                                                       'duration', m.duration) order by m.position)
                   from public.treatment_note_medicines m where m.note_id = n.id), '[]'::jsonb))
               order by n.issued_at)
        from public.treatment_notes n where n.appointment_id = a.id), '[]'::jsonb),
      'referral', (
        select jsonb_build_object('reason', r.reason, 'instructions', r.instructions, 'created_at', r.created_at)
        from public.referrals r where r.case_id = a.case_id and r.vet_id = a.vet_id
        order by r.created_at desc limit 1)
    )
    from public.cases c
    join public.animals an on an.id = c.animal_id
    join public.profiles op on op.id = a.owner_id
    join public.profiles vp on vp.id = a.vet_id
    join public.vet_profiles v on v.id = a.vet_id
    where c.id = a.case_id
  );
end;
$$;

-- Anyone, signed in or not, can check a code from a PDF. The answer confirms the record exists and who approved it
-- when; it carries no medical details and no names of the owner or the animal.
create function public.verify_consultation_record(p_code text)
returns table (
  case_number text,
  consultation_date date,
  vet_name text,
  license_number text,
  approved_at timestamptz,
  species text
)
language sql stable security definer set search_path = public as $$
  select c.case_number, (a.starts_at at time zone 'Asia/Riyadh')::date, vp.full_name, v.license_number,
         o.approved_at, an.species
  from public.record_verifications rv
  join public.appointments a on a.id = rv.appointment_id
  join public.cases c on c.id = a.case_id
  join public.animals an on an.id = c.animal_id
  join public.profiles vp on vp.id = a.vet_id
  join public.vet_profiles v on v.id = a.vet_id
  join public.consultation_outcomes o on o.appointment_id = a.id and o.status = 'approved'
  where rv.code = upper(btrim(p_code))
$$;

grant execute on function public.verify_consultation_record(text) to anon, authenticated;
