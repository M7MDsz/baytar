/// Sign-up and sign-in rules (US-29, US-30). Each returns an Arabic message, or null when valid.
library;

final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');
final _mobile = RegExp(r'^05\d{8}$');

String? validateFullName(String? v) {
  final t = v?.trim() ?? '';
  if (t.isEmpty) return 'أدخل الاسم الكامل';
  if (t.length < 3) return 'الاسم قصير جداً';
  return null;
}

String? validateEmail(String? v) {
  final t = v?.trim() ?? '';
  if (t.isEmpty) return 'أدخل البريد الإلكتروني';
  if (!_email.hasMatch(t)) return 'صيغة البريد الإلكتروني غير صحيحة';
  return null;
}

/// Saudi mobile: 10 digits starting with 05.
String? validateMobile(String? v) {
  final t = v?.trim() ?? '';
  if (t.isEmpty) return 'أدخل رقم الجوال';
  if (!_mobile.hasMatch(t)) return 'رقم الجوال يجب أن يكون 10 أرقام ويبدأ بـ 05';
  return null;
}

/// At least 8 characters with both letters and numbers.
String? validateNewPassword(String? v) {
  final t = v ?? '';
  if (t.isEmpty) return 'أدخل كلمة المرور';
  if (t.length < 8) return 'كلمة المرور 8 أحرف على الأقل';
  if (!RegExp(r'[A-Za-z؀-ۿ]').hasMatch(t) || !RegExp(r'\d').hasMatch(t)) {
    return 'كلمة المرور يجب أن تحتوي على حروف وأرقام';
  }
  return null;
}

/// US-40: the confirmation must repeat the new password exactly.
String? validatePasswordMatch(String password, String? confirmation) {
  if ((confirmation ?? '').isEmpty) return 'أعد إدخال كلمة المرور';
  if (confirmation != password) return 'كلمتا المرور غير متطابقتين';
  return null;
}

/// A typed code with Arabic-Indic (٠-٩) or Persian (۰-۹) digits as Western digits and no spaces, as the server
/// expects it (US-29, US-40): an Arabic keyboard types «٨٥١٣٣٨».
String normalizeCode(String? v) => (v ?? '').replaceAll(RegExp(r'\s'), '').replaceAllMapped(
      RegExp('[٠-٩۰-۹]'),
      (m) {
        final c = m[0]!.codeUnitAt(0);
        return String.fromCharCode(0x30 + c - (c >= 0x06F0 ? 0x06F0 : 0x0660));
      },
    );

String? validateOtp(String? v) {
  final t = normalizeCode(v);
  if (!RegExp(r'^\d{6}$').hasMatch(t)) return 'أدخل الرمز المكوّن من 6 أرقام';
  return null;
}
