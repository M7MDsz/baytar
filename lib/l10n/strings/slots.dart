part of '../l10n.dart';

/// The veterinarian's schedule (US-33): the agenda, the day strip and the sheet that publishes time slots.
class SlotsStrings extends _Strings {
  const SlotsStrings(super.isEnglish);

  // Errors from the database.
  String get errorNotVerified => _t(
        'لا يمكنك نشر مواعيد قبل التحقق من ترخيصك.',
        "You can't publish time slots until your license is verified.",
      );
  String get errorInPast => _t('لا يمكن إضافة موعد في وقت مضى.', "You can't add a time slot in the past.");
  String get errorOverlaps => _t('يتداخل هذا الموعد مع موعد آخر لك.', 'This time slot overlaps another one of yours.');
  String get errorBooked => _t('لا يمكن حذف موعد محجوز.', "A booked time slot can't be deleted.");

  // Counts and countdowns. [digits] is [n] already written with the digits of the language in use.
  /// «موعد واحد»، «موعدان»، «٣ مواعيد»، «١١ موعداً».
  String slotCount(int n, String digits) => isEnglish
      ? (n == 1 ? '1 slot' : '$digits slots')
      : switch (n) {
          1 => 'موعد واحد',
          2 => 'موعدان',
          _ when n <= 10 => '$digits مواعيد',
          _ => '$digits موعداً',
        };
  String get countdownNow => _t('الآن', 'Now');
  String get countdownStarted => _t('بدأ', 'Started');
  String inMinutes(int m, String digits) => isEnglish
      ? (m == 1 ? 'In 1 minute' : 'In $digits minutes')
      : switch (m) {
          1 => 'بعد دقيقة',
          2 => 'بعد دقيقتين',
          _ when m <= 10 => 'بعد $digits دقائق',
          _ => 'بعد $digits دقيقة',
        };
  String inHours(int h, String digits) => isEnglish
      ? (h == 1 ? 'In 1 hour' : 'In $digits hours')
      : switch (h) {
          1 => 'بعد ساعة',
          2 => 'بعد ساعتين',
          _ when h <= 10 => 'بعد $digits ساعات',
          _ => 'بعد $digits ساعة',
        };
  String inDays(int days, String digits) => isEnglish
      ? (days == 1 ? 'Tomorrow' : 'In $digits days')
      : switch (days) {
          1 => 'بعد يوم',
          2 => 'بعد يومين',
          _ => 'بعد $digits أيام',
        };

  // Agenda.
  String get title => _t('جدول مواعيدي', 'My schedule');
  String get addSlot => _t('إضافة موعد', 'Add time slot');
  String get deleteSlotTitle => _t('حذف الموعد', 'Delete time slot');
  String deleteSlotMessage(String when) => _t('حذف موعد $when؟', 'Delete the time slot on $when?');
  String get delete => _t('حذف', 'Delete');
  String get noSlotsYet => _t('لم تنشر أي مواعيد بعد.', "You haven't published any time slots yet.");
  String get addAvailableTimes => _t('أضف أوقاتاً متاحة', "Add the times you're available");
  String get morning => _t('الصباح', 'Morning');
  String get evening => _t('المساء', 'Afternoon and evening');
  String get today => _t('اليوم', 'Today');
  String get tomorrow => _t('غداً', 'Tomorrow');
  String daySummary(String count, String booked, String open) =>
      _t('$count · $booked محجوز · $open متاح', '$count · $booked booked · $open available');
  String get booked => _t('محجوز', 'Booked');
  String get available => _t('متاح', 'Available');
  String get passedUnbooked => _t('مضى دون حجز', 'Passed without a booking');
  String get options => _t('خيارات', 'Options');

  // Next appointment card.
  String get nextAppointment => _t('الموعد القادم', 'Next appointment');
  String owner(String name) => _t('المالك: $name', 'Owner: $name');
  String get joinConsultation => _t('الانضمام إلى الاستشارة', 'Join consultation');
  String get caseDetails => _t('تفاصيل الحالة', 'Case details');

  // New slot sheet.
  String get newSlot => _t('موعد جديد (30 دقيقة)', 'New time slot (30 minutes)');
  String get chooseDay => _t('اختر اليوم', 'Choose the day');
  String get chooseStartTime => _t('اختر وقت البداية', 'Choose the start time');
  String get repeatWeekly => _t('التكرار أسبوعياً', 'Repeat weekly');
  String get noRepeat => _t('بدون تكرار', "Don't repeat");
  String get oneMoreWeek => _t('أسبوع واحد إضافي', '1 more week');
  String get twoMoreWeeks => _t('أسبوعان إضافيان', '2 more weeks');
  String get threeMoreWeeks => _t('3 أسابيع إضافية', '3 more weeks');
  String get fourMoreWeeks => _t('4 أسابيع إضافية', '4 more weeks');
  String get add => _t('إضافة', 'Add');
}
