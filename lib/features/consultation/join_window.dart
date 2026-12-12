import '../../core/session.dart';
import '../../l10n/l10n.dart';

/// When the Join button is shown. The server checks the same windows again (join_consultation).
/// Owner: 10 minutes before to 15 minutes after the start (US-14). Veterinarian: 15 before to 15 after (US-19).
/// Someone who already joined ([joinedAt]) may reconnect until the 30-minute slot ends, unless the
/// consultation has ended ([endedAt]) (QA L-1).
bool canJoinNow(DateTime startsAt, UserRole role, {DateTime? now, DateTime? joinedAt, DateTime? endedAt}) {
  final t = now ?? DateTime.now();
  if (joinedAt != null && endedAt == null && t.isBefore(startsAt.add(const Duration(minutes: 30)))) return true;
  final before = role == UserRole.vet ? 15 : 10;
  return !t.isBefore(startsAt.subtract(Duration(minutes: before))) &&
      !t.isAfter(startsAt.add(const Duration(minutes: 15)));
}

/// 'too_early' or 'too_late' when outside the window, otherwise null.
String? joinBlockedReason(DateTime startsAt, UserRole role, {DateTime? now, DateTime? joinedAt, DateTime? endedAt}) {
  if (canJoinNow(startsAt, role, now: now, joinedAt: joinedAt, endedAt: endedAt)) return null;
  return (now ?? DateTime.now()).isBefore(startsAt) ? 'too_early' : 'too_late';
}

Map<String, String> get joinRefusedText => l10n.consultation.joinRefused;
