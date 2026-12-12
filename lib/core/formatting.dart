import 'package:intl/intl.dart';

import '../l10n/l10n.dart';

final _formats = <String, DateFormat>{};

/// A date format for the language in use: [arabic] is the pattern for Arabic, [english] the one for English.
/// [localized] false formats without a locale (Western digits in both languages).
DateFormat dateFormat(String arabic, String english, {bool localized = true}) {
  final pattern = l10n.isEnglish ? english : arabic;
  final locale = localized ? l10n.localeName : null;
  return _formats.putIfAbsent('$locale|$pattern', () => DateFormat(pattern, locale));
}

String formatDay(DateTime d) => dateFormat('EEEE d MMMM', 'EEEE, MMMM d').format(d.toLocal());
String formatDayTime(DateTime d) => dateFormat('EEEE d MMMM، h:mm a', 'EEEE, MMMM d, h:mm a').format(d.toLocal());
String formatTime(DateTime d) => dateFormat('h:mm a', 'h:mm a').format(d.toLocal());
String formatDate(DateTime d) => dateFormat('yyyy/MM/dd', 'MMM d, y', localized: false).format(d.toLocal());

bool isSameDay(DateTime a, DateTime b) {
  final x = a.toLocal(), y = b.toLocal();
  return x.year == y.year && x.month == y.month && x.day == y.day;
}

DateTime parseTs(Object? v) => DateTime.parse(v as String).toLocal();

DateTime? parseTsOrNull(Object? v) => v == null ? null : parseTs(v);

/// An email that may wrap after the @ instead of mid-word: on a 360 px phone «admin.demo@example.com» broke as
/// «…example.co» / «m».
String wrappableEmail(String email) => email.replaceFirst('@', '@\u200B');
