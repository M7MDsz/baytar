import '../../core/catalog.dart';
import '../../l10n/l10n.dart';

class VetAppointment {
  const VetAppointment({
    required this.id,
    required this.caseId,
    required this.startsAt,
    required this.animalName,
    required this.species,
    required this.ownerFirstName,
    this.status = 'booked',
    this.noShowBy,
    this.endedAt,
  });

  final String id;
  final String caseId;
  final DateTime startsAt;
  final String animalName;
  final String species;
  final String ownerFirstName;
  final String status;
  final String? noShowBy;
  final DateTime? endedAt;

  String get speciesLabel => label(speciesLabels, species);

  /// Still to come or running: booked, not ended, and the 30-minute slot has not passed.
  bool isUpcomingAt(DateTime now) =>
      status == 'booked' && endedAt == null && startsAt.add(const Duration(minutes: 30)).isAfter(now);

  bool get isUpcoming => isUpcomingAt(DateTime.now());

  /// How a past consultation finished, as the veterinarian sees it.
  String get pastStatusLabel => switch (status) {
        'completed' => l10n.vetAppointments.statusCompleted,
        'missed' when noShowBy == 'vet' => l10n.vetAppointments.statusYouMissed,
        'missed' when noShowBy == 'owner' => l10n.vetAppointments.statusOwnerMissed,
        _ => l10n.vetAppointments.statusEnded,
      };

  factory VetAppointment.fromMap(Map<String, dynamic> m) => VetAppointment(
        id: m['appointment_id'] as String,
        caseId: m['case_id'] as String,
        startsAt: DateTime.parse(m['starts_at'] as String).toLocal(),
        animalName: m['animal_name'] as String,
        species: m['species'] as String,
        ownerFirstName: m['owner_first_name'] as String,
        status: (m['status'] as String?) ?? 'booked',
        noShowBy: m['no_show_by'] as String?,
        endedAt: m['ended_at'] == null ? null : DateTime.parse(m['ended_at'] as String).toLocal(),
      );
}
