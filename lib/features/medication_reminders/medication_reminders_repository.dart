import '../../core/supabase.dart';
import '../treatment_notes/treatment_note.dart';
import '../treatment_notes/treatment_notes_repository.dart';
import 'medication_reminder.dart';

/// US-42: the owner's medicine reminders for one consultation.
class MedicationRemindersRepository {
  /// The consultation's treatment notes (US-37), oldest first.
  Future<List<TreatmentNote>> notes(String appointmentId) => TreatmentNotesRepository().forAppointment(appointmentId);

  Future<List<MedicationReminder>> reminders(String appointmentId) async {
    final rows = await db.rpc('my_medication_reminders', params: {'p_appointment': appointmentId}) as List;
    return rows.map((r) => MedicationReminder.fromMap(r as Map<String, dynamic>)).toList();
  }

  /// Turns on (or changes) the reminder for the medicine at [position] of [noteId]. Returns the next dose time.
  Future<DateTime?> set(String noteId, int position, List<String> times, int days) async {
    final next = await db.rpc('set_medication_reminder', params: {
      'p_note': noteId,
      'p_position': position,
      'p_times': times,
      'p_days': days,
    });
    return next == null ? null : DateTime.parse(next as String).toLocal();
  }

  Future<void> stop(String noteId, int position) =>
      db.rpc('stop_medication_reminder', params: {'p_note': noteId, 'p_position': position});
}
