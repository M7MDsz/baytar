// US-42: reading the veterinarian's own words in a treatment note (US-37) to suggest a reminder. The owner always
// sees and can change the suggestion before saving; nothing is set from it on its own.

/// Most dose times a reminder can have (the server's limit).
const maxDoseTimes = 6;

/// Longest course a reminder can cover, in days (the server's limit).
const maxCourseDays = 90;

String _plain(String s) {
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  final b = StringBuffer();
  for (final r in s.toLowerCase().runes) {
    final c = String.fromCharCode(r);
    final i = arabic.indexOf(c);
    b.write(i >= 0 ? '$i' : c);
  }
  // Without harakat and tatweel («يومياً» → «يوميا»), and أ إ آ → ا, ة → ه, ى → ي, so a word reads the same however it
  // is spelled.
  return b
      .toString()
      .replaceAll(RegExp('[ً-ْٰـ]'), '')
      .replaceAll(RegExp('[أإآ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي');
}

int? _number(String s) {
  final m = RegExp(r'(\d+)').firstMatch(s);
  return m == null ? null : int.parse(m.group(1)!);
}

// «ثلاث مرات»، «أربع مرات»…: the word must come before «مرات», so «مستمر» never reads as «ست».
const _arabicCounts = {'ثلاث': 3, 'اربع': 4, 'خمس': 5, 'ست': 6};

/// Doses a day in a medicine's frequency, for example «مرتين يومياً» → 2, «كل ٨ ساعات» → 3, «twice daily» → 2.
/// Null when the text does not say (the owner then picks the times).
int? dosesPerDay(String frequency) {
  final f = _plain(frequency);
  if (f.trim().isEmpty) return null;
  int? n;
  final every = RegExp(r'(كل|every)\s*(\d+)\s*(ساع|hour|h\b)').firstMatch(f);
  if (every != null) {
    final hours = int.parse(every.group(2)!);
    if (hours > 0 && hours <= 24) n = (24 / hours).round();
  } else if (RegExp(r'(\d+)\s*(مرات|مره|times|x)').hasMatch(f)) {
    n = _number(f);
  } else if (f.contains('twice') || f.contains('مرتين') || f.contains('مرتان')) {
    n = 2;
  } else if (f.contains('once') || RegExp(r'(^|\s)مره(\s|$)').hasMatch(f) || f.trim() == 'يوميا') {
    n = 1;
  } else if (f.contains('صباحا ومساء') || f.contains('صباحا و مساء')) {
    n = 2;
  } else if (f.contains('three times') || f.contains('thrice')) {
    n = 3;
  } else {
    final word = RegExp(r'(ثلاث|اربع|خمس|ست)\S*\s+مرات').firstMatch(f);
    if (word != null) n = _arabicCounts[word.group(1)];
  }
  if (n == null || n < 1) return null;
  return n > maxDoseTimes ? maxDoseTimes : n;
}

/// Days in a medicine's duration, for example «٥ أيام» → 5, «أسبوعين» → 14, «10 days» → 10. Null when unclear.
int? courseDays(String duration) {
  final d = _plain(duration);
  if (d.trim().isEmpty) return null;
  final n = _number(d);
  int? days;
  if (d.contains('اسبوعين') || d.contains('اسبوعان')) {
    days = 14;
  } else if (d.contains('اسبوع') || d.contains('اسابيع') || d.contains('week')) {
    days = 7 * (n ?? 1);
  } else if (d.contains('شهرين')) {
    days = 60;
  } else if (d.contains('شهر') || d.contains('month')) {
    days = 30 * (n ?? 1);
  } else if (d.contains('يومين') || d.contains('يومان')) {
    days = 2;
  } else if (d.contains('ايام') || d.contains('days')) {
    days = n;
  } else if (d.contains('يوم') || d.contains('day')) {
    days = n ?? 1;
  } else {
    days = n;
  }
  if (days == null || days < 1) return null;
  return days > maxCourseDays ? maxCourseDays : days;
}

/// Evenly spread times of day for [n] doses, between 8 in the morning and 8 in the evening when they fit.
List<String> defaultTimes(int n) => switch (n.clamp(1, maxDoseTimes)) {
      1 => const ['08:00'],
      2 => const ['08:00', '20:00'],
      3 => const ['08:00', '14:00', '20:00'],
      4 => const ['08:00', '12:00', '16:00', '20:00'],
      5 => const ['06:00', '10:00', '14:00', '18:00', '22:00'],
      _ => const ['02:00', '06:00', '10:00', '14:00', '18:00', '22:00'],
    };

/// 'HH:MM' for a time of day.
String hhmm(int hour, int minute) => '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

/// The hour and minute of 'HH:MM'.
(int, int) parseHhmm(String s) {
  final p = s.split(':');
  return (int.parse(p[0]), int.parse(p[1]));
}

/// The times in order, without repeats.
List<String> sortedTimes(Iterable<String> times) => (times.toSet().toList()..sort());

/// Parts of a medicine line joined with « · », each kept in its own direction: «قطرة Otomax» next to «4 قطرات» would
/// otherwise pull the 4 across the dot (QA of 5 Dec). U+2068 and U+2069 isolate each part.
String dotted(List<String> parts) => parts.map((p) => '\u2068${p.trim()}\u2069').join(' · ');

/// «يوم واحد»، «يومان»، «٥ أيام»، «١٤ يوماً».
String daysLabel(int n, String Function(Object) digits) {
  if (n == 1) return 'يوم واحد';
  if (n == 2) return 'يومان';
  final mod100 = n % 100;
  if (mod100 >= 3 && mod100 <= 10) return '${digits(n)} أيام';
  return '${digits(n)} يوماً';
}
