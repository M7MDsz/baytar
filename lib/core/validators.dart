/// Form validators. Each returns a message in the language in use, or null when the value is valid.
library;

import '../l10n/l10n.dart';

String? requiredText(String? v, String field) =>
    (v == null || v.trim().isEmpty) ? l10n.common.enterField(field) : null;

String? requiredChoice(Object? v, String field) => v == null ? l10n.common.chooseField(field) : null;

String? optionalPositiveNumber(String? v, String field) {
  if (v == null || v.trim().isEmpty) return null;
  final n = num.tryParse(v.trim());
  if (n == null || n <= 0) return l10n.common.positiveNumber(field);
  return null;
}

/// Animal age: at least one of age or date of birth is required (US-01).
String? ageOrBirthDate({required String? age, required DateTime? birthDate}) {
  if (birthDate != null) {
    return birthDate.isAfter(DateTime.now()) ? l10n.common.birthDateInFuture : null;
  }
  if (age == null || age.trim().isEmpty) return l10n.common.enterAgeOrBirthDate;
  final n = num.tryParse(age.trim());
  if (n == null || n < 0 || n > 60) return l10n.common.enterValidAge;
  return null;
}
