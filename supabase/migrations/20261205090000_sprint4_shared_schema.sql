-- Sprint 4 shared data model: the columns and the status the Sprint 4 stories build on, added once here so each
-- story's own migration depends only on this file.
--   * appointments.no_show_by and the 'missed' status: US-43 (Mark a No-Show). A consultation that one side never
--     joined closes as 'missed'; no_show_by says who did not join.
--   * appointments.follow_up_of: US-41 (Book a Follow-up Consultation). A follow-up points to the consultation it
--     follows, on the same case.
-- Nothing here uses the new enum value: Postgres only allows that after this migration has committed.

alter type public.appointment_status add value if not exists 'missed';

alter table public.appointments
  add column no_show_by text check (no_show_by in ('owner', 'vet')),
  add column follow_up_of uuid references public.appointments (id) on delete set null;

create index appointments_follow_up_of on public.appointments (follow_up_of) where follow_up_of is not null;
