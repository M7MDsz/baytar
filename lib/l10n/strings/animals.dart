part of '../l10n.dart';

/// The owner's animals: the list, the profile and the add/edit form (US-01, US-02).
class AnimalsStrings extends _Strings {
  const AnimalsStrings(super.isEnglish);

  // List.
  String get addAnimal => _t('إضافة حيوان', 'Add animal');
  String get noAnimalsYet => _t(
        'لم تضف أي حيوان بعد.\nابدأ بإضافة ملف لحيوانك.',
        "You haven't added any animals yet.\nStart by adding a profile for your animal.",
      );

  // Profile.
  String get profileTitle => _t('ملف الحيوان', 'Animal profile');
  String get edit => _t('تعديل', 'Edit');
  String get species => _t('النوع', 'Species');
  String get breed => _t('السلالة', 'Breed');
  String get sex => _t('الجنس', 'Sex');
  String get age => _t('العمر', 'Age');
  String get birthDate => _t('تاريخ الميلاد', 'Date of birth');
  String get weight => _t('الوزن', 'Weight');
  String weightKg(double kg) => _t('$kg كجم', '$kg kg');
  String get knownConditions => _t('حالات معروفة', 'Known conditions');
  String get allergies => _t('الحساسية', 'Allergies');
  String get consultationHistory => _t('سجل الاستشارات', 'Consultation history');
  String get medicalHistory => _t('السجل الطبي', 'Medical history');
  String pastConsultationsOf(String name) =>
      _t('استشارات $name السابقة ونتائجها', 'Past consultations and outcomes for $name');

  // Age. The Arabic counts are arabicYears and arabicMonths in animal.dart; these are the English ones.
  String englishYears(int n) => switch (n) { 0 => 'Under a year', 1 => '1 year', _ => '$n years' };
  String englishMonths(int n) => switch (n) { 0 => 'Under a month', 1 => '1 month', _ => '$n months' };

  /// An age entered with a fraction, such as 1.5.
  String fractionalYears(double years) => _t('$years سنة', '$years years');

  // Add / edit form.
  String get newAnimal => _t('حيوان جديد', 'New animal');
  String get editProfile => _t('تعديل ملف الحيوان', 'Edit animal profile');
  String get photoOptional => _t('صورة الحيوان (اختياري)', 'Animal photo (optional)');
  String get photoFormat => _t('الصورة يجب أن تكون JPG أو PNG', 'The photo must be a JPG or PNG');
  String get name => _t('الاسم', 'Name');
  String get nameField => _t('اسم الحيوان', 'Animal name');
  String get speciesField => _t('نوع الحيوان', 'Species');
  String get clearDate => _t('مسح التاريخ', 'Clear date');
  String get or => _t('أو', 'or');
  String get ageInYears => _t('العمر بالسنوات', 'Age in years');
  String get ageOrBirthDateRequired => _t('العمر أو تاريخ الميلاد مطلوب *', 'Age or date of birth is required *');
  String get weightInKg => _t('الوزن (كجم)', 'Weight (kg)');
  String get conditions => _t('أمراض أو حالات معروفة', 'Known illnesses or conditions');
  String get save => _t('حفظ', 'Save');
  String get changesSaved => _t('تم حفظ التغييرات', 'Changes saved');
  String get profileSaved => _t('تم حفظ ملف الحيوان', 'Animal profile saved');
}
