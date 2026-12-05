import '../../app/feature.dart';
import 'medication_reminders_section.dart';

/// US-42 Get Medication Reminders. The section sits under the treatment notes (US-37) on the owner's outcome
/// (US-16) and record (US-23); the database sends each dose's notification (a job every minute).
final medicationRemindersFeature = Feature(
  consultationSections: [
    ConsultationSection(
      order: 12,
      builder: (_, appointmentId) => MedicationRemindersSection(appointmentId: appointmentId),
    ),
  ],
);
