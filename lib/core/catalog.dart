/// Fixed lists shared by animal profiles, veterinarian registration and filters.
/// Codes are stored in the database; labels are shown in the app, in the language in use.
library;

import '../l10n/l10n.dart';

Map<String, String> get speciesLabels => l10n.common.species;

Map<String, String> get specialtyLabels => l10n.common.specialties;

Map<String, String> get languageLabels => l10n.common.languages;

Map<String, String> get sexLabels => l10n.common.sexes;

String label(Map<String, String> labels, String? code) => labels[code] ?? code ?? '';

String labelList(Map<String, String> labels, List<String> codes) =>
    codes.map((c) => label(labels, c)).join(l10n.common.listSeparator);
