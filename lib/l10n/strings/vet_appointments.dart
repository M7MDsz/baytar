part of '../l10n.dart';

/// The veterinarian's start page (US-34): upcoming appointments and the Join button.
class VetAppointmentsStrings extends _Strings {
  const VetAppointmentsStrings(super.isEnglish);

  String get title => _t('مواعيدي القادمة', 'Upcoming appointments');
  String get noUpcoming => _t('لا توجد مواعيد قادمة', 'No upcoming appointments.');
  String get today => _t('اليوم', 'Today');
  String get later => _t('القادمة', 'Later');
  String owner(String name) => _t('المالك: $name', 'Owner: $name');
  String get join => _t('انضمام', 'Join');
}
