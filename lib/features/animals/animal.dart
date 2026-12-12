import '../../core/catalog.dart';
import '../../l10n/l10n.dart';

class Animal {
  const Animal({
    required this.id,
    required this.name,
    required this.species,
    required this.sex,
    this.breed,
    this.birthDate,
    this.ageYears,
    this.weightKg,
    this.photoPath,
    this.conditions,
    this.allergies,
  });

  final String id;
  final String name;
  final String species;
  final String sex;
  final String? breed;
  final DateTime? birthDate;
  final double? ageYears;
  final double? weightKg;
  final String? photoPath;
  final String? conditions;
  final String? allergies;

  String get speciesLabel => label(speciesLabels, species);
  String get sexLabel => label(sexLabels, sex);

  /// Age in years from the date of birth when known, otherwise the entered age.
  /// «سنة واحدة»، «سنتان»، «3 سنوات»، «12 سنة»، «1.5 سنة»؛ under a year in months (QA: «3 سنة» read wrong).
  /// In English: "1 year", "3 years", "1.5 years", "5 months".
  String get ageLabel {
    if (birthDate != null) {
      final days = DateTime.now().difference(birthDate!).inDays;
      if (days < 365) return _months((days / 30).floor());
      return _years((days / 365).floor());
    }
    if (ageYears == null) return '';
    final a = ageYears!;
    return a == a.roundToDouble() ? _years(a.toInt()) : l10n.animals.fractionalYears(a);
  }

  static String _years(int n) => l10n.isEnglish ? l10n.animals.englishYears(n) : arabicYears(n);

  static String _months(int n) => l10n.isEnglish ? l10n.animals.englishMonths(n) : arabicMonths(n);

  factory Animal.fromMap(Map<String, dynamic> m) => Animal(
        id: m['id'] as String,
        name: m['name'] as String,
        species: m['species'] as String,
        sex: m['sex'] as String,
        breed: m['breed'] as String?,
        birthDate: m['birth_date'] == null ? null : DateTime.parse(m['birth_date'] as String),
        ageYears: (m['age_years'] as num?)?.toDouble(),
        weightKg: (m['weight_kg'] as num?)?.toDouble(),
        photoPath: m['photo_path'] as String?,
        conditions: m['conditions'] as String?,
        allergies: m['allergies'] as String?,
      );
}

/// An age in whole years, as Arabic counts it.
String arabicYears(int n) => switch (n) {
      0 => 'أقل من سنة',
      1 => 'سنة واحدة',
      2 => 'سنتان',
      >= 3 && <= 10 => '$n سنوات',
      _ => '$n سنة',
    };

/// An age in whole months, as Arabic counts it.
String arabicMonths(int n) => switch (n) {
      0 => 'أقل من شهر',
      1 => 'شهر واحد',
      2 => 'شهران',
      >= 3 && <= 10 => '$n أشهر',
      _ => '$n شهراً',
    };
