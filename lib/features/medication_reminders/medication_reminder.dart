import '../../core/formatting.dart';
import '../../l10n/l10n.dart';

/// US-42: a reminder the owner turned on for one medicine of a treatment note (`my_medication_reminders`).
class MedicationReminder {
  const MedicationReminder({
    required this.noteId,
    required this.position,
    required this.medicineName,
    required this.dose,
    required this.doseTimes,
    required this.startsOn,
    required this.endsOn,
    this.nextDueAt,
  });

  final String noteId;

  /// The medicine's place in the note, from 1.
  final int position;
  final String medicineName;
  final String dose;

  /// 'HH:MM', Riyadh time, in order.
  final List<String> doseTimes;
  final DateTime startsOn;
  final DateTime endsOn;

  /// Null once the course is over.
  final DateTime? nextDueAt;

  /// Days the course covers, counting the first.
  int get days => endsOn.difference(startsOn).inDays + 1;

  factory MedicationReminder.fromMap(Map<String, dynamic> m) => MedicationReminder(
        noteId: m['note_id'] as String,
        position: (m['position'] as num).toInt(),
        medicineName: m['medicine_name'] as String? ?? '',
        dose: m['dose'] as String? ?? '',
        doseTimes: [for (final t in (m['dose_times'] as List? ?? const [])) t as String],
        startsOn: DateTime.parse(m['starts_on'] as String),
        endsOn: DateTime.parse(m['ends_on'] as String),
        nextDueAt: parseTsOrNull(m['next_due_at']),
      );
}

/// The codes `set_medication_reminder` raises, in the app's words.
Map<String, String> get reminderErrors => {
      'note_not_found': l10n.reminders.errorNoteNotFound,
      'note_corrected': l10n.reminders.errorNoteCorrected,
      'medicine_not_found': l10n.reminders.errorMedicineNotFound,
      'bad_times': l10n.reminders.errorBadTimes,
      'bad_days': l10n.reminders.errorBadDays,
    };
