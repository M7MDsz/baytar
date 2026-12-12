import '../../core/formatting.dart';
import '../../l10n/l10n.dart';

/// US-41: where a follow-up stands for one of the owner's consultations (`follow_up_status`).
enum FollowUpState {
  /// A follow-up with the same veterinarian can be booked until [FollowUpStatus.closesAt].
  available,

  /// A follow-up is already booked (or held) for this consultation.
  booked,

  /// The 14 days after the consultation have passed.
  closed,

  /// The case already has another booked consultation.
  busy,

  /// The consultation is not completed or its outcome is not approved yet.
  unavailable;

  static FollowUpState parse(Object? raw) => values.firstWhere((s) => s.name == raw, orElse: () => unavailable);
}

class FollowUpStatus {
  const FollowUpStatus({
    required this.state,
    this.closesAt,
    this.vetId,
    this.vetName,
    this.followUpId,
    this.followUpStartsAt,
    this.followUpStatus,
    this.followsId,
    this.followsStartsAt,
  });

  final FollowUpState state;
  final DateTime? closesAt;
  final String? vetId;
  final String? vetName;

  /// The follow-up booked for this consultation, when [state] is booked.
  final String? followUpId;
  final DateTime? followUpStartsAt;
  final String? followUpStatus;

  /// When this consultation is itself a follow-up: the consultation it follows.
  final String? followsId;
  final DateTime? followsStartsAt;

  bool get isFollowUp => followsId != null;

  factory FollowUpStatus.fromMap(Map<String, dynamic> m) => FollowUpStatus(
        state: FollowUpState.parse(m['state']),
        closesAt: parseTsOrNull(m['closes_at']),
        vetId: m['vet_id'] as String?,
        vetName: m['vet_name'] as String?,
        followUpId: m['follow_up_id'] as String?,
        followUpStartsAt: parseTsOrNull(m['follow_up_starts_at']),
        followUpStatus: m['follow_up_status'] as String?,
        followsId: m['follows_id'] as String?,
        followsStartsAt: parseTsOrNull(m['follows_starts_at']),
      );
}

/// Where to book a follow-up of one consultation.
String followUpPath(String appointmentId) => '/follow-up/$appointmentId';

/// The codes `follow_up_status` and `book_follow_up` raise, in the app's words.
Map<String, String> get followUpErrors => {
      'appointment_not_found': l10n.followUps.appointmentNotFound,
      'follow_up_unavailable': l10n.followUps.unavailable,
      'follow_up_closed': l10n.followUps.closed,
      'follow_up_exists': l10n.followUps.alreadyBooked,
      'case_already_booked': l10n.followUps.caseAlreadyBooked,
      'slot_unavailable': l10n.followUps.slotUnavailable,
      'slot_after_window': l10n.followUps.slotAfterWindow,
    };
