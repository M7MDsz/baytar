import '../../core/supabase.dart';
import 'follow_up.dart';

/// US-41: a follow-up consultation with the same veterinarian, on the same case.
class FollowUpsRepository {
  /// Null when the consultation is not the caller's.
  Future<FollowUpStatus?> status(String appointmentId) async {
    final rows = await db.rpc('follow_up_status', params: {'p_appointment': appointmentId}) as List;
    return rows.isEmpty ? null : FollowUpStatus.fromMap(rows.first as Map<String, dynamic>);
  }

  /// Books [slotId] as a follow-up of [appointmentId]. Returns the new appointment's id.
  Future<String> book(String appointmentId, String slotId) async =>
      await db.rpc('book_follow_up', params: {'p_appointment': appointmentId, 'p_slot': slotId}) as String;
}
