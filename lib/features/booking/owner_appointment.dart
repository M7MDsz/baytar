import '../../core/formatting.dart';
import '../../l10n/l10n.dart';

class OwnerAppointment {
  const OwnerAppointment({
    required this.id,
    required this.caseId,
    required this.animalName,
    required this.vetId,
    required this.vetName,
    required this.startsAt,
    required this.status,
    required this.hasOutcome,
    this.caseNumber,
    this.endedAt,
    this.ownerJoinedAt,
    this.vetJoinedAt,
    this.changeCutoff = const Duration(hours: 12),
    this.noShowBy,
    this.followUpOf,
    this.vetGender,
    this.animalSpecies,
  });

  final String id;
  final String caseId;
  final String? caseNumber;
  final String animalName;
  final String vetId;
  final String vetName;
  final DateTime startsAt;

  /// booked, cancelled, completed or missed (US-43).
  final String status;
  final DateTime? endedAt;
  final bool hasOutcome;

  /// When the owner first joined the consultation; a joined owner may reconnect until the slot ends (QA L-1).
  final DateTime? ownerJoinedAt;

  /// When the veterinarian first joined (US-43: the owner can report a no-show only when the vet never did).
  final DateTime? vetJoinedAt;

  /// How long before the start a reschedule or cancel is still allowed. The server sends it (change_cutoff()),
  /// so the app and the database use one number (QA L-9). 12 hours when an older server leaves it out.
  final Duration changeCutoff;

  /// For a 'missed' consultation (US-43): 'owner' or 'vet', whoever did not join.
  final String? noShowBy;

  /// The consultation this one follows up (US-41), on the same case.
  final String? followUpOf;

  bool get isFollowUp => followUpOf != null;

  /// For the avatars; null until the vet_gender migration is applied.
  final String? vetGender;
  final String? animalSpecies;

  bool get isUpcoming => status == 'booked' && endedAt == null && startsAt.add(const Duration(minutes: 30)).isAfter(DateTime.now());

  String get statusLabel => switch (status) {
        'cancelled' => l10n.booking.statusCanceled,
        'completed' => l10n.booking.statusCompleted,
        'missed' => noShowBy == 'vet' ? l10n.booking.statusVetMissed : l10n.booking.statusYouMissed,
        _ => !isUpcoming
            ? l10n.booking.statusEnded
            : startsAt.isAfter(DateTime.now())
                ? l10n.booking.statusUpcoming
                : l10n.booking.statusInProgress,
      };

  factory OwnerAppointment.fromMap(Map<String, dynamic> m) => OwnerAppointment(
        id: m['id'] as String,
        caseId: m['case_id'] as String,
        caseNumber: m['case_number'] as String?,
        animalName: m['animal_name'] as String,
        vetId: m['vet_id'] as String,
        vetName: m['vet_name'] as String,
        startsAt: parseTs(m['starts_at']),
        status: m['status'] as String,
        endedAt: parseTsOrNull(m['ended_at']),
        ownerJoinedAt: parseTsOrNull(m['owner_joined_at']),
        vetJoinedAt: parseTsOrNull(m['vet_joined_at']),
        changeCutoff: m['change_cutoff_minutes'] == null
            ? const Duration(hours: 12)
            : Duration(minutes: (m['change_cutoff_minutes'] as num).toInt()),
        noShowBy: m['no_show_by'] as String?,
        followUpOf: m['follow_up_of'] as String?,
        hasOutcome: m['has_outcome'] as bool,
        vetGender: m['vet_gender'] as String?,
        animalSpecies: m['animal_species'] as String?,
      );
}
