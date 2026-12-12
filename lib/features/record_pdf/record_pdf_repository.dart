import '../../core/supabase.dart';
import '../../l10n/l10n.dart';
import 'record_document.dart';

/// The codes `consultation_record_document` raises, in the app's words.
Map<String, String> get recordPdfErrors => {
      'record_not_found': l10n.records.errorNotFound,
      'record_not_ready': l10n.records.errorNotReady,
    };

/// What `verify_consultation_record` confirms about a code: no medical details and no names of the owner or animal.
class VerifiedRecord {
  const VerifiedRecord({
    required this.caseNumber,
    required this.consultationDate,
    required this.vetName,
    required this.licenseNumber,
    required this.approvedAt,
    required this.species,
  });

  final String? caseNumber;
  final DateTime consultationDate;
  final String vetName;
  final String licenseNumber;
  final DateTime approvedAt;
  final String species;

  factory VerifiedRecord.fromMap(Map<String, dynamic> m) => VerifiedRecord(
        caseNumber: m['case_number'] as String?,
        consultationDate: DateTime.parse(m['consultation_date'] as String),
        vetName: m['vet_name'] as String? ?? '',
        licenseNumber: m['license_number'] as String? ?? '',
        approvedAt: DateTime.parse(m['approved_at'] as String).toLocal(),
        species: m['species'] as String? ?? 'other',
      );
}

/// A code as people type it: trimmed, upper case, the dashes put back when only the 11 characters were typed.
String normalizeRecordCode(String input) {
  final t = input.trim().toUpperCase().replaceAll(RegExp(r'[\s_]'), '');
  final bare = t.replaceAll('-', '');
  if (bare.length == 11 && bare.startsWith('BTR')) return 'BTR-${bare.substring(3, 7)}-${bare.substring(7)}';
  return t;
}

bool looksLikeRecordCode(String code) => RegExp(r'^BTR-[A-HJ-NP-Z2-9]{4}-[A-HJ-NP-Z2-9]{4}$').hasMatch(code);

/// US-44.
class RecordPdfRepository {
  /// Everything the PDF shows about one of the owner's consultations; the code is created on the first download.
  Future<RecordDocument> document(String appointmentId) async =>
      RecordDocument.fromMap(await db.rpc('consultation_record_document', params: {'p_appointment': appointmentId})
          as Map<String, dynamic>);

  /// Whether the consultation's outcome is approved, so a record exists to download.
  Future<bool> approved(String appointmentId) async =>
      (await db.rpc('owner_outcomes', params: {'p_appointment': appointmentId}) as List).isNotEmpty;

  /// Null when no record has this code.
  Future<VerifiedRecord?> verify(String code) async {
    final rows = await db.rpc('verify_consultation_record', params: {'p_code': normalizeRecordCode(code)}) as List;
    return rows.isEmpty ? null : VerifiedRecord.fromMap(rows.first as Map<String, dynamic>);
  }
}
