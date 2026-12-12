part of '../l10n.dart';

/// Veterinarian registration (US-31): the sign-up form with the license, and the vet's verification status page.
class VetRegistrationStrings extends _Strings {
  const VetRegistrationStrings(super.isEnglish);

  // Errors from the database and checks on the license file.
  String get errorLicenseTaken => _t('رقم الترخيص مسجّل مسبقاً.', 'This license number is already registered.');
  String get errorExpiryNotFuture =>
      _t('تاريخ انتهاء الترخيص يجب أن يكون في المستقبل.', 'The license expiry date must be in the future.');
  String get errorMissingFields => _t('أكمل جميع الحقول المطلوبة.', 'Fill in all the required fields.');
  String get errorAlreadyRegistered =>
      _t('تم إرسال بيانات الترخيص مسبقاً.', 'Your license details have already been submitted.');
  String get errorNotVetAccount => _t('هذا الحساب ليس حساب طبيب بيطري.', 'This account is not a vet account.');
  String get licenseWrongType =>
      _t('ملف الترخيص يجب أن يكون PDF أو JPG أو PNG.', 'The license file must be a PDF, JPG or PNG.');
  String get licenseTooBig => _t('حجم ملف الترخيص أكبر من 10 ميجابايت.', 'The license file is larger than 10 MB.');

  // Registration form.
  String get titleRegister => _t('تسجيل طبيب بيطري', 'Sign up as a vet');
  String get titleComplete => _t('إكمال بيانات الترخيص', 'Complete your license details');
  String get fullName => _t('الاسم الكامل', 'Full name');
  String get gender => _t('الجنس', 'Gender');
  String get male => _t('طبيب', 'Male');
  String get female => _t('طبيبة', 'Female');
  String get email => _t('البريد الإلكتروني', 'Email');
  String get mobile => _t('رقم الجوال', 'Mobile number');
  String get password => _t('كلمة المرور', 'Password');
  String get passwordHelper => _t('8 أحرف على الأقل، حروف وأرقام', 'At least 8 characters, with letters and numbers');
  String get licenseDetails => _t('بيانات الترخيص', 'License details');
  String get licenseNumberField => _t('رقم الترخيص المهني', 'Professional license number');
  String get enterLicenseNumber => _t('أدخل رقم الترخيص', 'Enter the license number');
  String get licenseExpiryField => _t('تاريخ انتهاء الترخيص', 'License expiry date');
  String get chooseLicenseExpiry => _t('اختر تاريخ انتهاء الترخيص', 'Choose the license expiry date');
  String get chooseDate => _t('اختر التاريخ', 'Choose a date');
  String get attachLicenseRequired => _t('أرفق صورة الترخيص', 'Attach a copy of your license');
  String get attachLicense =>
      _t('إرفاق ملف الترخيص (PDF أو صورة، 10 م.ب)', 'Attach the license file (PDF or image, up to 10 MB)');
  String get licenseAttached => _t('تم إرفاق الترخيص · تغيير', 'License attached · Change');
  String get specialties => _t('التخصصات', 'Specialties');
  String get animalsTreated => _t('الحيوانات التي تعالجها', 'Animals you treat');
  String get languages => _t('اللغات', 'Languages');

  /// Under a group of chips when none is chosen; [title] is the group's label.
  String chooseAtLeastOne(String title) => _t('اختر $title', 'Choose at least one');
  String get bioField => _t('نبذة عنك (اختياري)', 'About you (optional)');
  String get submitForVerification => _t('إرسال للتحقق', 'Submit for verification');
  String get signUp => _t('تسجيل', 'Sign up');
  String get pendingNotice => _t(
        'بعد التسجيل تكون حالة حسابك «بانتظار التحقق» حتى يراجع المشرف ترخيصك.',
        'After you sign up, your account is “Pending verification” until an admin reviews your license.',
      );

  // Verification status page.
  String get profileTitle => _t('ملفي المهني', 'My professional profile');
  String get licenseNotSent => _t('لم تُرسل بيانات ترخيصك بعد.', "You haven't sent your license details yet.");
  String get completeRegistration => _t('إكمال التسجيل', 'Complete registration');
  String get statusVerified => _t('موثّق · يمكنك نشر المواعيد', 'Verified · You can publish time slots');
  String get statusRejected => _t('مرفوض', 'Rejected');
  String get statusLicenseExpired => _t('انتهى الترخيص', 'License expired');
  String get statusPending => _t('بانتظار التحقق', 'Pending verification');
  String get rejectionReason => _t('سبب الرفض', 'Reason for rejection');
  String get licenseNumber => _t('رقم الترخيص', 'License number');
  String get validUntil => _t('صالح حتى', 'Valid until');
}
