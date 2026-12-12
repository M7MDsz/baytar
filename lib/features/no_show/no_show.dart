import '../../l10n/l10n.dart';

/// US-43 Mark a No-Show: how long after the start someone who joined can report that the other side never did.
/// The server uses the same number (no_show_after()).
const noShowAfter = Duration(minutes: 15);

/// True when the caller can report that the other side never joined: the consultation is still booked and open,
/// 15 minutes have passed since the start, the caller joined, and the other side did not.
bool canReportNoShow({
  required DateTime startsAt,
  required String status,
  DateTime? endedAt,
  DateTime? myJoinedAt,
  DateTime? otherJoinedAt,
  DateTime? now,
}) {
  final t = now ?? DateTime.now();
  return status == 'booked' &&
      endedAt == null &&
      !t.isBefore(startsAt.add(noShowAfter)) &&
      myJoinedAt != null &&
      otherJoinedAt == null;
}

/// When the caller could report a no-show but has to wait: the time the button appears. Null otherwise.
DateTime? noShowOpensAt({
  required DateTime startsAt,
  required String status,
  DateTime? endedAt,
  DateTime? myJoinedAt,
  DateTime? otherJoinedAt,
  DateTime? now,
}) {
  final t = now ?? DateTime.now();
  final opens = startsAt.add(noShowAfter);
  if (status != 'booked' || endedAt != null || myJoinedAt == null || otherJoinedAt != null) return null;
  return t.isBefore(opens) ? opens : null;
}

/// The codes `report_no_show` raises, in the app's words.
Map<String, String> get noShowErrors => {
      'appointment_not_found': l10n.noShow.appointmentNotFound,
      'not_booked': l10n.noShow.notBooked,
      'too_early_for_no_show': l10n.noShow.tooEarly,
      'join_first': l10n.noShow.joinFirst,
      'other_side_joined': l10n.noShow.otherSideJoined,
    };
