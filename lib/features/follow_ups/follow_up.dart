import '../../core/formatting.dart';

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
const followUpErrors = {
  'appointment_not_found': 'لم نجد هذه الاستشارة في حسابك.',
  'follow_up_unavailable': 'المتابعة متاحة بعد استشارة مكتملة اعتمد الطبيب نتيجتها.',
  'follow_up_closed': 'انتهت مدة حجز المتابعة (١٤ يوماً بعد الاستشارة).',
  'follow_up_exists': 'حجزت موعد متابعة لهذه الاستشارة من قبل.',
  'case_already_booked': 'لهذه الحالة موعد قادم بالفعل.',
  'slot_unavailable': 'هذا الوقت لم يعد متاحاً. اختر وقتاً آخر.',
  'slot_after_window': 'اختر موعداً قبل انتهاء مدة المتابعة (١٤ يوماً بعد الاستشارة).',
};
