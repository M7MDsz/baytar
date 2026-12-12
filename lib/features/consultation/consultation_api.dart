import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase.dart';
import '../../l10n/l10n.dart';
import 'join_window.dart';

class JoinRefused implements Exception {
  const JoinRefused(this.reason);

  final String reason;

  String get message => joinRefusedText[reason] ?? l10n.consultation.joinFailed;
}

typedef RoomAccess = ({String url, String token});

/// Asks the server for a video token. Throws [JoinRefused] with the reason when entry is refused.
Future<RoomAccess> fetchRoomAccess(String appointmentId) async {
  try {
    final res = await db.functions.invoke('consultation-token', body: {'appointmentId': appointmentId});
    final data = res.data as Map<String, dynamic>;
    return (url: data['url'] as String, token: data['token'] as String);
  } on FunctionException catch (e) {
    final details = e.details;
    final reason = details is Map ? details['error'] as String? : null;
    throw JoinRefused(reason ?? 'server_error');
  }
}

/// Leaves the video room without letting LiveKit's own wait fail in the background after the page is gone.
///
/// A room that never started connecting (entry refused, for example too early) has nothing to leave. LiveKit's
/// `disconnect()` would wait 10 s for a disconnect event that never comes, then throw "Timeout" as an uncaught error.
/// A started room is left as usual, and a failure while leaving is not shown once the person has left.
Future<void> leaveRoom({required bool started, required Future<void> Function() disconnect}) async {
  if (!started) return;
  try {
    await disconnect();
  } catch (_) {
    // Already leaving: nothing to tell the person.
  }
}
