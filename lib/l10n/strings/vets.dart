part of '../l10n.dart';

/// Browsing, filtering and viewing vets (US-08, US-09, US-10, US-38).
class VetsStrings extends _Strings {
  const VetsStrings(super.isEnglish);

  // Vet list.
  String get title => _t('الأطباء البيطريون', 'Vets');
  String get filter => _t('تصفية', 'Filter');
  String get searchHint => _t('ابحث عن طبيب', 'Search for a vet');
  String get clearSearch => _t('مسح', 'Clear');
  String get noneAvailable => _t('لا يوجد طبيب بيطري متاح حالياً.', 'No vets are available right now.');
  String get noMatch => _t(
        'لا يوجد طبيب يطابق كل الشروط المختارة.\nجرّب إزالة بعض الشروط أو توسيعها.',
        'No vet matches all the selected filters.\nTry removing or widening some of them.',
      );
  String get clearFilters => _t('مسح الشروط', 'Clear filters');
  String get noTimesYet => _t(
        'لا يوجد طبيب بيطري متاح حالياً. ستظهر المواعيد عند نشرها.',
        'No vets are available right now. Times will show here once they are published.',
      );

  // Vet card.
  String get verified => _t('موثّق', 'Verified');
  String nextAvailable(String when) => _t('أقرب موعد: $when', 'Next available: $when');
  String get noAvailableTimes => _t('لا توجد مواعيد متاحة', 'No available times');

  // Filters sheet.
  String get filterTitle => _t('تصفية الأطباء', 'Filter vets');
  String get specialty => _t('التخصص', 'Specialty');
  String get animalType => _t('نوع الحيوان', 'Animal type');
  String get language => _t('اللغة', 'Language');
  String get available => _t('متاح', 'Available');
  String get apply => _t('تطبيق', 'Apply');
  String get clearAll => _t('مسح الكل', 'Clear all');

  /// Availability filter options, by the number of days.
  Map<int, String> get availability => {
        1: _t('خلال 24 ساعة', 'Within 24 hours'),
        3: _t('خلال 3 أيام', 'Within 3 days'),
        7: _t('خلال أسبوع', 'Within a week'),
      };

  // Vet profile.
  String get profileTitle => _t('ملف الطبيب', 'Vet profile');
  String get unavailable => _t('هذا الطبيب غير متاح حالياً.', 'This vet is not available right now.');
  String get licenseVerified => _t('ترخيص موثّق من بيطار', 'License verified by Baytar');
  String get licenseNumber => _t('رقم الترخيص', 'License number');
  String get validUntil => _t('صالح حتى', 'Valid until');
  String get specialties => _t('التخصصات', 'Specialties');
  String get animals => _t('الحيوانات', 'Animals');
  String get languages => _t('اللغات', 'Languages');
  String get about => _t('نبذة', 'About');
  String get seeTimesAndBook => _t('عرض المواعيد والحجز', 'See times and book');
  String get ownerReviews => _t('آراء المالكين', 'Reviews from owners');
}
