part of '../l10n.dart';

/// Follow-up consultations with the same vet on the same case (US-41).
class FollowUpsStrings extends _Strings {
  const FollowUpsStrings(super.isEnglish);

  // The section on the outcome and record pages.
  String get followUpConsultation => _t('استشارة متابعة', 'Follow-up consultation');
  String get followsEarlier => _t('للاستشارة السابقة', 'Follows an earlier consultation');
  String followsOn(String day) => _t('تتابع استشارة $day', 'Follows the consultation on $day');
  String get followUpAppointment => _t('موعد متابعة', 'Follow-up appointment');
  String bookWithVetHint(String? vetName) => _t(
        'احجز متابعة مع ${vetName ?? 'الطبيب'} للحالة نفسها، بدون فتح حالة جديدة.',
        'Book a follow-up with ${vetName ?? 'the vet'} for the same case, without opening a new one.',
      );
  String get bookFollowUp => _t('حجز موعد متابعة', 'Book a follow-up');
  String availableUntil(String day) => _t('متاح حتى $day', 'Available until $day');
  String get yourFollowUp => _t('موعد المتابعة', 'Your follow-up appointment');
  String get busyOneLine => _t(
        'لهذه الحالة موعد قادم بالفعل. يمكنك حجز المتابعة بعد انتهائه أو إلغائه.',
        'This case already has an upcoming appointment. You can book the follow-up once it has ended or been canceled.',
      );
  String get closedNewCase => _t(
        'انتهت مدة حجز المتابعة (١٤ يوماً بعد الاستشارة). لمشكلة جديدة أنشئ حالة جديدة.',
        'The time to book a follow-up has passed (14 days after the consultation). For a new problem, create a new case.',
      );

  // On a follow-up's appointment page.
  String get followUpToEarlier => _t('متابعة لاستشارة سابقة', 'Follow-up to an earlier consultation');
  String get viewEarlierOutcome => _t('اعرض نتيجة الاستشارة السابقة', 'View the outcome of the earlier consultation');

  // Booking screen.
  String followUpWith(String? vetName) =>
      _t('متابعة مع ${vetName ?? 'الطبيب'}', vetName == null ? 'Follow-up with the vet' : 'Follow-up with $vetName');
  String get sameCase => _t('الحالة نفسها، لا حاجة لوصفها من جديد.', 'Same case, no need to describe it again.');
  String bookUntil(String day) => _t('يمكنك حجز المتابعة حتى $day.', 'You can book the follow-up until $day.');
  String get availableTimes => _t('المواعيد المتاحة', 'Available times');
  String get confirmFollowUp => _t('تأكيد موعد المتابعة', 'Confirm follow-up');
  String followUpBooked(String when) => _t('تم حجز موعد المتابعة $when', 'Follow-up booked for $when');
  String get busyTwoLines => _t(
        'لهذه الحالة موعد قادم بالفعل.\nيمكنك حجز المتابعة بعد انتهائه أو إلغائه.',
        'This case already has an upcoming appointment.\nYou can book the follow-up once it has ended or been canceled.',
      );

  // Server refusals (`follow_up_status`, `book_follow_up`).
  String get appointmentNotFound =>
      _t('لم نجد هذه الاستشارة في حسابك.', "We couldn't find this consultation in your account.");
  String get unavailable => _t(
        'المتابعة متاحة بعد استشارة مكتملة اعتمد الطبيب نتيجتها.',
        'A follow-up can be booked after a completed consultation whose outcome the vet has approved.',
      );
  String get closed => _t(
        'انتهت مدة حجز المتابعة (١٤ يوماً بعد الاستشارة).',
        'The time to book a follow-up has passed (14 days after the consultation).',
      );
  String get alreadyBooked =>
      _t('حجزت موعد متابعة لهذه الاستشارة من قبل.', "You've already booked a follow-up for this consultation.");
  String get caseAlreadyBooked => _t('لهذه الحالة موعد قادم بالفعل.', 'This case already has an upcoming appointment.');
  String get slotUnavailable =>
      _t('هذا الوقت لم يعد متاحاً. اختر وقتاً آخر.', 'This time is no longer available. Please choose another one.');
  String get slotAfterWindow => _t(
        'اختر موعداً قبل انتهاء مدة المتابعة (١٤ يوماً بعد الاستشارة).',
        'Choose a time before the follow-up period ends (14 days after the consultation).',
      );
}
