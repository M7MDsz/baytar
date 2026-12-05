import '../../core/supabase.dart';

/// US-43: close a consultation as missed because the other side never joined.
class NoShowRepository {
  /// Returns who did not join: 'owner' or 'vet'.
  Future<String> report(String appointmentId) async =>
      await db.rpc('report_no_show', params: {'p_appointment': appointmentId}) as String;
}
