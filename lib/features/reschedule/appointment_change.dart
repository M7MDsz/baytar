import '../../l10n/l10n.dart';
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

Map<String, String> get changeErrors => {
      'too_late_to_change': l10n.reschedule.tooLateToChange,
      'slot_unavailable': l10n.reschedule.slotUnavailable,
      'not_booked': l10n.reschedule.notBooked,
    };
