part of '../l10n.dart';

/// The veterinarian's start page (US-34): upcoming appointments with the Join button, and past consultations.
class VetAppointmentsStrings extends _Strings {
  const VetAppointmentsStrings(super.isEnglish);

  String get title => _t('مواعيدي', 'My appointments');
  String get upcomingTab => _t('القادمة', 'Upcoming');
  String get pastTab => _t('السابقة', 'Past');
  String get noUpcoming => _t('لا توجد مواعيد قادمة', 'No upcoming appointments.');
  String get noPast => _t('لا توجد استشارات سابقة بعد.', 'No past consultations yet.');
  String get today => _t('اليوم', 'Today');
  String get later => _t('القادمة', 'Later');
  String owner(String name) => _t('المالك: $name', 'Owner: $name');
  String get join => _t('انضمام', 'Join');

  // How a past consultation finished.
  String get statusCompleted => _t('مكتملة', 'Completed');
  String get statusOwnerMissed => _t('لم يحضر المالك', "Owner didn't join");
  String get statusYouMissed => _t('لم تنضم', "You didn't join");
  String get statusEnded => _t('انتهت', 'Ended');
}
