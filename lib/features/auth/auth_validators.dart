/// Sign-up and sign-in rules (US-29, US-30). Each returns a message in the language in use, or null when valid.
library;

import '../../l10n/l10n.dart';

final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');
final _mobile = RegExp(r'^05\d{8}$');

String? validateFullName(String? v) {
  final t = v?.trim() ?? '';
  if (t.isEmpty) return l10n.auth.enterFullName;
  if (t.length < 3) return l10n.auth.nameTooShort;
  return null;
}

String? validateEmail(String? v) {
  final t = v?.trim() ?? '';
  if (t.isEmpty) return l10n.auth.enterEmail;
  if (!_email.hasMatch(t)) return l10n.auth.invalidEmail;
  return null;
}

/// Saudi mobile: 10 digits starting with 05.
String? validateMobile(String? v) {
  final t = v?.trim() ?? '';
  if (t.isEmpty) return l10n.auth.enterMobile;
  if (!_mobile.hasMatch(t)) return l10n.auth.invalidMobile;
  return null;
}

/// At least 8 characters with both letters and numbers.
String? validateNewPassword(String? v) {
  final t = v ?? '';
  if (t.isEmpty) return l10n.auth.enterNewPassword;
  if (t.length < 8) return l10n.auth.passwordTooShort;
  if (!RegExp(r'[A-Za-z؀-ۿ]').hasMatch(t) || !RegExp(r'\d').hasMatch(t)) {
    return l10n.auth.passwordNeedsLettersAndNumbers;
  }
  return null;
}

/// US-40: the confirmation must repeat the new password exactly.
String? validatePasswordMatch(String password, String? confirmation) {
  if ((confirmation ?? '').isEmpty) return l10n.auth.reenterPassword;
  if (confirmation != password) return l10n.auth.passwordsDoNotMatch;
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
  if (!RegExp(r'^\d{6}$').hasMatch(t)) return l10n.auth.enterSixDigitCode;
  return null;
}
