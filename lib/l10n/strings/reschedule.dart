part of '../l10n.dart';

/// Rescheduling an appointment (US-12) and the rules shared with cancelling it (US-13).
class RescheduleStrings extends _Strings {
  const RescheduleStrings(super.isEnglish);

  String get title => _t('تغيير الموعد', 'Reschedule appointment');
  String get currentAppointment => _t('الموعد الحالي', 'Current appointment');
  String get availableTimes => _t('المواعيد المتاحة', 'Available times');
  String get confirmNewTime => _t('تأكيد الموعد الجديد', 'Confirm new time');
  String rescheduledTo(String when) => _t('تم تغيير الموعد إلى $when', 'Appointment moved to $when');

  /// [error] is why the change failed; the original appointment stays.
  String originalUnchanged(String error) =>
      _t('$error\nموعدك الأصلي لم يتغير.', '$error\nYour original appointment is unchanged.');

  // Server refusals when rescheduling or cancelling.
  String get tooLateToChange => _t(
        'لا يمكن تغيير الموعد أو إلغاؤه قبل بدايته بأقل من 12 ساعة.',
        "Appointments can't be rescheduled or canceled less than 12 hours before they start.",
      );
  String get slotUnavailable =>
      _t('لم يعد هذا الموعد متاحاً. اختر موعداً آخر.', 'This time is no longer available. Please choose another one.');
  String get notBooked => _t('هذا الموعد لم يعد محجوزاً.', 'This appointment is no longer booked.');
}
