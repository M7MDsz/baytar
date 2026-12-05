import '../booking/owner_appointment.dart';

/// US-12, US-13: an appointment can be rescheduled or cancelled only while it starts more than [cutoff] from now,
/// and a rescheduled appointment can only move to a slot that also starts more than [cutoff] from now.
/// The cutoff comes from the database (change_cutoff(), sent as [OwnerAppointment.changeCutoff]), which
/// reschedule_appointment and cancel_appointment also use (QA L-9).
bool isBeyondChangeCutoff(DateTime startsAt, Duration cutoff, {DateTime? now}) =>
    startsAt.isAfter((now ?? DateTime.now()).add(cutoff));

/// Changes are allowed only while the appointment starts more than its cutoff from now (US-12, US-13).
bool canChangeAppointment(OwnerAppointment a, {DateTime? now}) =>
    a.status == 'booked' && isBeyondChangeCutoff(a.startsAt, a.changeCutoff, now: now);

const changeErrors = {
  'too_late_to_change': 'لا يمكن تغيير الموعد أو إلغاؤه قبل بدايته بأقل من 12 ساعة.',
  'slot_unavailable': 'لم يعد هذا الموعد متاحاً. اختر موعداً آخر.',
  'not_booked': 'هذا الموعد لم يعد محجوزاً.',
};
