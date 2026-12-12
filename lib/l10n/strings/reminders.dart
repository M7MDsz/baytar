part of '../l10n.dart';

/// Medication reminders (US-42): the section under the treatment notes and the sheet that sets the times and days.
class RemindersStrings extends _Strings {
  const RemindersStrings(super.isEnglish);

  // Errors from the database.
  String get errorNoteNotFound =>
      _t('لم نجد ملاحظة العلاج هذه في حسابك.', "We couldn't find this treatment note in your account.");
  String get errorNoteCorrected => _t(
        'صحح الطبيب هذه الملاحظة. فعّل التذكير من الملاحظة الجديدة.',
        'The vet corrected this note. Turn on the reminder from the new note.',
      );
  String get errorMedicineNotFound =>
      _t('لم نجد هذا الدواء في ملاحظة العلاج.', "We couldn't find this medicine in the treatment note.");
  String get errorBadTimes => _t('اختر من وقت واحد إلى ستة أوقات مختلفة.', 'Choose between 1 and 6 different times.');
  String get errorBadDays => _t('اختر مدة من يوم إلى ٩٠ يوماً.', 'Choose a duration between 1 and 90 days.');

  // Section.
  String get sectionTitle => _t('تذكير الدواء', 'Medicine reminders');
  String get intro => _t(
        'فعّل التذكير لأي دواء، ويصلك إشعار في كل موعد جرعة حتى نهاية المدة. يمكنك إيقافه متى شئت.',
        "Turn on a reminder for any medicine and you'll get a notification at every dose time until the course ends. "
            'You can turn it off at any time.',
      );
  String get saved => _t('تم حفظ التذكير.', 'Reminder saved.');
  String nextReminder(String medicine, String when) =>
      _t('سيصلك تذكير $medicine $when.', "You'll get a reminder for $medicine on $when.");
  String stopped(String medicine) => _t('أُوقف تذكير $medicine.', 'Reminder for $medicine turned off.');
  String get staleNotice => _t(
        'صحح الطبيب ملاحظة العلاج، فتوقفت تذكيرات الملاحظة القديمة. فعّل التذكير من الأدوية الحالية.',
        "The vet corrected the treatment note, so the old note's reminders have stopped. "
            'Turn on reminders from the current medicines.',
      );
  String remindMe(String medicine) => _t('ذكّرني بـ $medicine', 'Remind me about $medicine');
  String courseEnded(String day) => _t('انتهت مدة التذكير يوم $day.', 'The reminders ended on $day.');
  String nextDose(String when, String lastDay) =>
      _t('الجرعة القادمة: $when · حتى $lastDay', 'Next dose: $when · until $lastDay');
  String get editTimes => _t('تعديل الأوقات', 'Edit times');

  // Sheet.
  String title(String medicine) => _t('تذكير $medicine', 'Reminder for $medicine');
  String get doseTimes => _t('أوقات الجرعات', 'Dose times');
  String get doseTime => _t('وقت الجرعة', 'Dose time');
  String get cancel => _t('تراجع', 'Cancel');
  String get done => _t('تم', 'Done');
  String get removeTime => _t('حذف الوقت', 'Remove time');
  String get anotherTime => _t('وقت آخر', 'Add time');
  String get tapToChange =>
      _t('اضغط على الوقت لتغييره. بتوقيت السعودية.', 'Tap a time to change it. Times are in Saudi Arabia time.');
  String get duration => _t('المدة', 'Duration');
  String get oneDayLess => _t('يوم أقل', 'One day less');
  String get oneDayMore => _t('يوم أكثر', 'One day more');

  /// English day count; the Arabic one is `daysLabel` in dose_schedule.dart.
  String days(int n) => n == 1 ? '1 day' : '$n days';
  String startsToday(String days) => _t('تبدأ اليوم وتنتهي بعد $days.', 'Starts today and ends after $days.');
  String get turnOn => _t('تشغيل التذكير', 'Turn on reminder');
}
