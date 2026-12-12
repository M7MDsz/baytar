part of '../l10n.dart';

/// Texts shared across the app: its name, the tabs, errors, form checks and the fixed lists (species, specialties).
class CommonStrings extends _Strings {
  const CommonStrings(super.isEnglish);

  String get appName => _t('بيطار', 'Baytar');

  // Language switch (sign-in page and account page).
  String get language => _t('اللغة', 'Language');
  String get arabic => 'العربية';
  String get english => 'English';

  /// The label on the compact switch: the language it switches TO, written in that language.
  String get switchToOther => isEnglish ? 'العربية' : 'English';
  String get switchLanguageHint => _t('التبديل إلى الإنجليزية', 'Switch to Arabic');

  // Bottom navigation tabs.
  String get tabMyAnimals => _t('حيواناتي', 'My animals');
  String get tabMyCases => _t('حالاتي', 'My cases');
  String get tabVets => _t('الأطباء', 'Vets');
  String get tabMyAppointments => _t('مواعيدي', 'Appointments');
  // The owner bar has five tabs, so its English label is the shorter word.
  String get tabMyBookings => _t('مواعيدي', 'Bookings');
  String get tabMyAccount => _t('حسابي', 'Account');
  String get tabMySchedule => _t('جدولي', 'Schedule');
  String get tabMyProfile => _t('ملفي', 'Profile');
  String get tabVerification => _t('التحقق', 'Verification');
  String get tabDashboard => _t('لوحة المتابعة', 'Dashboard');

  // Shared buttons.
  String get undo => _t('تراجع', 'Go back');
  String get retry => _t('إعادة المحاولة', 'Try again');
  String get close => _t('إغلاق', 'Close');
  String get backToHome => _t('العودة للرئيسية', 'Back to home');

  // System pages and notices.
  String get forbidden => _t('لا تملك صلاحية لفتح هذه الصفحة.', "You don't have access to this page.");
  String get unknownRole =>
      _t('لا يمكن فتح هذا الحساب في التطبيق. تواصل مع فريق بيطار.', "This account can't be opened in the app. Please contact the Baytar team.");
  String get sessionEnded => _t(
        'انتهت هذه الجلسة لأن كلمة مرور الحساب تغيّرت. سجّل الدخول بكلمة المرور الجديدة.',
        'You were signed out because the account password was changed. Sign in with the new password.',
      );

  // Errors.
  String get noInternet => _t('تعذر الاتصال بالإنترنت. حاول مرة أخرى.', "Couldn't connect to the internet. Please try again.");
  String get noPermission => _t('ليست لديك صلاحية لهذا الإجراء.', "You don't have permission to do this.");
  String get unexpectedError => _t('حدث خطأ غير متوقع. حاول مرة أخرى.', 'Something went wrong. Please try again.');

  // Form checks. [field] is the field's label.
  String enterField(String field) => _t('أدخل $field', '$field is required');
  String chooseField(String field) => _t('اختر $field', '$field is required');
  String positiveNumber(String field) =>
      _t('$field يجب أن يكون رقماً أكبر من صفر', '$field must be a number greater than zero');
  String get birthDateInFuture => _t('تاريخ الميلاد لا يمكن أن يكون في المستقبل', "Date of birth can't be in the future");
  String get enterAgeOrBirthDate => _t('أدخل العمر أو تاريخ الميلاد', 'Enter the age or the date of birth');
  String get enterValidAge => _t('أدخل عمراً صحيحاً بالسنوات', 'Enter a valid age in years');

  /// Separator between items of a list written in one line.
  String get listSeparator => _t('، ', ', ');

  // Fixed lists. Codes are stored in the database; these labels are shown.
  Map<String, String> get species => isEnglish
      ? const {
          'cat': 'Cat',
          'dog': 'Dog',
          'bird': 'Bird',
          'horse': 'Horse',
          'camel': 'Camel',
          'sheep_goat': 'Sheep & goats',
          'cattle': 'Cattle',
          'other': 'Other',
        }
      : const {
          'cat': 'قطة',
          'dog': 'كلب',
          'bird': 'طائر',
          'horse': 'خيل',
          'camel': 'إبل',
          'sheep_goat': 'أغنام وماعز',
          'cattle': 'أبقار',
          'other': 'أخرى',
        };

  Map<String, String> get specialties => isEnglish
      ? const {
          'general': 'General practice',
          'small_animals': 'Pets',
          'equine': 'Horses',
          'livestock': 'Livestock',
          'camels': 'Camels',
          'avian': 'Birds',
          'dermatology': 'Dermatology',
          'surgery': 'Surgery',
        }
      : const {
          'general': 'طب عام',
          'small_animals': 'حيوانات أليفة',
          'equine': 'خيول',
          'livestock': 'مواشي',
          'camels': 'إبل',
          'avian': 'طيور',
          'dermatology': 'جلدية',
          'surgery': 'جراحة',
        };

  Map<String, String> get languages => isEnglish
      ? const {'ar': 'Arabic', 'en': 'English', 'ur': 'Urdu'}
      : const {'ar': 'العربية', 'en': 'English', 'ur': 'اردو'};

  Map<String, String> get sexes => isEnglish ? const {'male': 'Male', 'female': 'Female'} : const {'male': 'ذكر', 'female': 'أنثى'};
}
