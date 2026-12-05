import '../../core/formatting.dart';

/// US-44: one consultation as `consultation_record_document` returns it: everything the PDF shows about that one
/// consultation and nothing from any other case.
class RecordDocument {
  const RecordDocument({
    required this.recordCode,
    required this.generatedAt,
    required this.startsAt,
    required this.animal,
    required this.ownerName,
    required this.vetName,
    required this.licenseNumber,
    required this.findings,
    required this.guidance,
    required this.approvedAt,
    this.caseNumber,
    this.startedAt,
    this.endedAt,
    this.description,
    this.ownerMobile,
    this.specialties = const [],
    this.ownerNotes,
    this.notes = const [],
    this.referral,
  });

  final String recordCode;
  final DateTime generatedAt;
  final String? caseNumber;
  final DateTime startsAt;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final String? description;
  final RecordAnimal animal;
  final String ownerName;
  final String? ownerMobile;
  final String vetName;
  final String licenseNumber;
  final List<String> specialties;
  final String findings;
  final String guidance;
  final String? ownerNotes;
  final DateTime approvedAt;
  final List<RecordNote> notes;
  final RecordReferral? referral;

  /// Minutes between the start and the end of the call, when both are known.
  int? get durationMinutes {
    if (startedAt == null || endedAt == null || !endedAt!.isAfter(startedAt!)) return null;
    return (endedAt!.difference(startedAt!).inSeconds / 60).round().clamp(1, 600);
  }

  /// The notes in force: every note no later note corrects.
  List<RecordNote> get currentNotes {
    final corrected = {for (final n in notes) ?n.correctsNoteId};
    return [for (final n in notes) if (!corrected.contains(n.id)) n];
  }

  /// The notes a later note replaced.
  List<RecordNote> get correctedNotes {
    final corrected = {for (final n in notes) ?n.correctsNoteId};
    return [for (final n in notes) if (corrected.contains(n.id)) n];
  }

  String get fileName => 'Baytar-Record-${caseNumber ?? recordCode}.pdf';

  factory RecordDocument.fromMap(Map<String, dynamic> m) {
    final animal = m['animal'] as Map<String, dynamic>? ?? const {};
    final owner = m['owner'] as Map<String, dynamic>? ?? const {};
    final vet = m['vet'] as Map<String, dynamic>? ?? const {};
    final outcome = m['outcome'] as Map<String, dynamic>? ?? const {};
    final referral = m['referral'] as Map<String, dynamic>?;
    return RecordDocument(
      recordCode: m['record_code'] as String,
      generatedAt: parseTsOrNull(m['generated_at']) ?? DateTime.now(),
      caseNumber: m['case_number'] as String?,
      startsAt: parseTs(m['starts_at']),
      startedAt: parseTsOrNull(m['started_at']),
      endedAt: parseTsOrNull(m['ended_at']),
      description: m['description'] as String?,
      animal: RecordAnimal.fromMap(animal),
      ownerName: owner['full_name'] as String? ?? '',
      ownerMobile: owner['mobile'] as String?,
      vetName: vet['full_name'] as String? ?? '',
      licenseNumber: vet['license_number'] as String? ?? '',
      specialties: [for (final s in (vet['specialties'] as List? ?? const [])) s as String],
      findings: outcome['findings'] as String? ?? '',
      guidance: outcome['guidance'] as String? ?? '',
      ownerNotes: outcome['owner_notes'] as String?,
      approvedAt: parseTs(outcome['approved_at']),
      notes: [for (final n in (m['notes'] as List? ?? const [])) RecordNote.fromMap(n as Map<String, dynamic>)],
      referral: referral == null ? null : RecordReferral.fromMap(referral),
    );
  }
}

class RecordAnimal {
  const RecordAnimal({
    required this.name,
    required this.species,
    required this.sex,
    this.breed,
    this.ageYears,
    this.birthDate,
    this.weightKg,
    this.conditions,
    this.allergies,
  });

  final String name;
  final String species;
  final String sex;
  final String? breed;
  final double? ageYears;
  final DateTime? birthDate;
  final double? weightKg;
  final String? conditions;
  final String? allergies;

  factory RecordAnimal.fromMap(Map<String, dynamic> m) => RecordAnimal(
        name: m['name'] as String? ?? '',
        species: m['species'] as String? ?? 'other',
        sex: m['sex'] as String? ?? '',
        breed: m['breed'] as String?,
        ageYears: (m['age_years'] as num?)?.toDouble(),
        birthDate: m['birth_date'] == null ? null : DateTime.parse(m['birth_date'] as String),
        weightKg: (m['weight_kg'] as num?)?.toDouble(),
        conditions: m['conditions'] as String?,
        allergies: m['allergies'] as String?,
      );
}

class RecordNote {
  const RecordNote({
    required this.id,
    required this.issuedAt,
    required this.vetName,
    required this.licenseNumber,
    this.careInstructions,
    this.correctsNoteId,
    this.medicines = const [],
  });

  final String id;
  final DateTime issuedAt;
  final String vetName;
  final String licenseNumber;
  final String? careInstructions;
  final String? correctsNoteId;
  final List<RecordMedicine> medicines;

  factory RecordNote.fromMap(Map<String, dynamic> m) => RecordNote(
        id: m['id'] as String,
        issuedAt: parseTs(m['issued_at']),
        vetName: m['vet_name'] as String? ?? '',
        licenseNumber: m['license_number'] as String? ?? '',
        careInstructions: m['care_instructions'] as String?,
        correctsNoteId: m['corrects_note_id'] as String?,
        medicines: [for (final x in (m['medicines'] as List? ?? const [])) RecordMedicine.fromMap(x as Map<String, dynamic>)],
      );
}

class RecordMedicine {
  const RecordMedicine({required this.name, required this.dose, required this.frequency, required this.duration});

  final String name;
  final String dose;
  final String frequency;
  final String duration;

  factory RecordMedicine.fromMap(Map<String, dynamic> m) => RecordMedicine(
        name: m['name'] as String? ?? '',
        dose: m['dose'] as String? ?? '',
        frequency: m['frequency'] as String? ?? '',
        duration: m['duration'] as String? ?? '',
      );
}

class RecordReferral {
  const RecordReferral({required this.reason, required this.instructions, required this.createdAt});

  final String reason;
  final String instructions;
  final DateTime createdAt;

  factory RecordReferral.fromMap(Map<String, dynamic> m) => RecordReferral(
        reason: m['reason'] as String? ?? '',
        instructions: m['instructions'] as String? ?? '',
        createdAt: parseTs(m['created_at']),
      );
}

/// Arabic count words for the PDF: 1 → «سنة واحدة», 2 → «سنتان», 3–10 → «N سنوات», 11+ → «N سنة».
String countLabel(num n, {required String one, required String two, required String few, required String many}) {
  if (n != n.roundToDouble()) return '${_trim(n)} $many';
  final i = n.toInt();
  if (i == 1) return one;
  if (i == 2) return two;
  if (i >= 3 && i <= 10) return '$i $few';
  return '$i $many';
}

String _trim(num n) => n == n.roundToDouble() ? n.toInt().toString() : n.toStringAsFixed(1);

/// The animal's age from its birth date (months under a year) or the age the owner entered.
String? ageLabel(RecordAnimal a, {DateTime? today}) {
  final now = today ?? DateTime.now();
  if (a.birthDate != null) {
    final months = (now.year - a.birthDate!.year) * 12 + now.month - a.birthDate!.month - (now.day < a.birthDate!.day ? 1 : 0);
    if (months < 12) {
      return months <= 0
          ? 'أقل من شهر'
          : countLabel(months, one: 'شهر واحد', two: 'شهران', few: 'أشهر', many: 'شهراً');
    }
    return countLabel(months ~/ 12, one: 'سنة واحدة', two: 'سنتان', few: 'سنوات', many: 'سنة');
  }
  if (a.ageYears == null) return null;
  return countLabel(a.ageYears!, one: 'سنة واحدة', two: 'سنتان', few: 'سنوات', many: 'سنة');
}

String minutesLabel(int m) => countLabel(m, one: 'دقيقة واحدة', two: 'دقيقتان', few: 'دقائق', many: 'دقيقة');

String weightLabel(double kg) => '${_trim(kg)} كغ';

/// False for an empty allergy field and for the ways owners write "none" («لا يوجد»، «لا توجد»، «لا»، «none», «-»).
bool hasAllergy(String? allergies) {
  final t = (allergies ?? '').trim().toLowerCase().replaceAll(RegExp(r'[.\s]+$'), '');
  return t.isNotEmpty && !const {'لا يوجد', 'لايوجد', 'لا توجد', 'لا', 'لا شيء', 'none', 'no', 'n/a', '-', '—'}.contains(t);
}
