import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/errors.dart';
import '../../core/supabase.dart';
import 'auth_validators.dart';

class AccountExists implements Exception {}

/// The server refused a sign-up for a reason the user can act on. [reason] is a key of [signUpRefusals].
class SignUpRefused implements Exception {
  const SignUpRefused(this.reason);

  final String reason;
}

const signUpRefusals = {
  'email_invalid': 'البريد الإلكتروني غير صالح. تأكد منه وحاول مرة أخرى.',
  'code_not_sent': 'تعذّر إرسال رمز التحقق الآن، حاول لاحقاً.',
  'weak_password': 'كلمة المرور ضعيفة. استخدم 8 أحرف على الأقل تجمع بين حروف وأرقام.',
};

/// The Arabic text for a failed sign-up, shown in a snack bar on the owner and veterinarian forms.
String signUpErrorMessage(Object error) => switch (error) {
      AccountExists() => 'يوجد حساب مسجّل بهذا البريد الإلكتروني',
      SignUpRefused(:final reason) => signUpRefusals[reason]!,
      _ => friendlyError(error),
    };

/// Turns Supabase's sign-up error into [AccountExists] or [SignUpRefused]. Anything else is returned unchanged.
Object signUpFailure(AuthException e) {
  final message = e.message.toLowerCase();
  return switch (e.code) {
    'user_already_exists' || 'email_exists' => AccountExists(),
    'email_address_invalid' => const SignUpRefused('email_invalid'),
    'weak_password' => const SignUpRefused('weak_password'),
    'email_address_not_authorized' ||
    'over_email_send_rate_limit' ||
    'over_request_rate_limit' ||
    'unexpected_failure' =>
      const SignUpRefused('code_not_sent'),
    _ when message.contains('already registered') => AccountExists(),
    _ when message.contains('sending confirmation') || message.contains('rate limit') || e.statusCode == '429' =>
      const SignUpRefused('code_not_sent'),
    _ => e,
  };
}

/// With email confirmation on, sign-up returns no session and the 6-digit code comes next; with it off, the
/// session is already there.
SignUpOutcome signUpOutcome(Session? session) => session == null ? SignUpOutcome.codeSent : SignUpOutcome.signedIn;

/// What happened after a successful sign-up.
enum SignUpOutcome {
  /// The server needs the 6-digit code from the email first.
  codeSent,

  /// The server confirmed the account straight away and returned a session: the user is signed in.
  signedIn,
}

class SignInRefused implements Exception {
  const SignInRefused(this.reason);

  /// invalid_credentials, locked, email_not_confirmed, or unreachable when the sign-in server did not answer.
  final String reason;
}

/// What the sign-in function answers on purpose. Any other failure (no such function, a server error, an app pointed
/// at another backend) is a connection problem and must not be shown as a wrong password.
const signInRefusalCodes = {'invalid_credentials', 'locked', 'email_not_confirmed'};

/// The reason to show for a failed call to the sign-in function.
String signInFailureReason(Object? details) {
  final code = details is Map ? details['error'] : null;
  return code is String && signInRefusalCodes.contains(code) ? code : 'unreachable';
}

/// US-40: why the password-reset function refused, as a key of [resetRefusals].
class ResetRefused implements Exception {
  const ResetRefused(this.reason, {this.retryAfter});

  final String reason;

  /// For 'wait': seconds until another code can be requested.
  final int? retryAfter;
}

const resetRefusals = {
  'bad_email': 'صيغة البريد الإلكتروني غير صحيحة',
  'wait': 'أُرسل رمز قبل قليل. يمكنك طلب رمز جديد بعد دقيقة.',
  'invalid_code': 'الرمز غير صحيح أو انتهت صلاحيته.',
  'too_many_attempts': 'أُدخل رمز خاطئ 5 مرات. اطلب رمزاً جديداً.',
  'weak_password': 'كلمة المرور ضعيفة. استخدم 8 أحرف على الأقل تجمع بين حروف وأرقام.',
  'unreachable': 'تعذّر الوصول إلى خادم بيطار. تأكد من اتصال الإنترنت ثم حاول مرة أخرى.',
};

/// The function's error body ({error, retry_after}) as a [ResetRefused]; unknown answers count as 'unreachable'.
ResetRefused resetFailure(Object? details) {
  final code = details is Map ? details['error'] : null;
  if (code is! String || !resetRefusals.containsKey(code)) return const ResetRefused('unreachable');
  final wait = details is Map ? details['retry_after'] : null;
  return ResetRefused(code, retryAfter: wait is num ? wait.toInt() : null);
}

class AuthRepository {
  /// Creates the account. [role] is 'owner' or 'vet'. Throws [AccountExists] or [SignUpRefused] with a reason the
  /// screen can show. Returns [SignUpOutcome.signedIn] when the server confirmed the account without the emailed code.
  Future<SignUpOutcome> signUp({
    required String fullName,
    required String email,
    required String mobile,
    required String password,
    required bool termsAccepted,
    String role = 'owner',
  }) async {
    final AuthResponse res;
    try {
      res = await db.auth.signUp(
        email: email.trim().toLowerCase(),
        password: password,
        data: {'full_name': fullName.trim(), 'mobile': mobile.trim(), 'role': role, 'terms_accepted': termsAccepted},
      );
    } on AuthException catch (e) {
      throw signUpFailure(e);
    }
    // Supabase answers an already-registered email with a user that has no identities.
    if (res.user?.identities?.isEmpty ?? false) throw AccountExists();
    return signUpOutcome(res.session);
  }

  Future<void> verifySignUpCode(String email, String code) =>
      db.auth.verifyOTP(type: OtpType.signup, email: email.trim().toLowerCase(), token: normalizeCode(code));

  Future<void> resendSignUpCode(String email) =>
      db.auth.resend(type: OtpType.signup, email: email.trim().toLowerCase());

  /// Goes through the sign-in Edge Function, which counts failures and locks after 5.
  Future<void> signIn(String email, String password) async {
    try {
      final res = await db.functions.invoke('sign-in', body: {'email': email, 'password': password});
      final data = res.data as Map<String, dynamic>;
      await db.auth.setSession(data['refresh_token'] as String);
    } on FunctionException catch (e) {
      throw SignInRefused(signInFailureReason(e.details));
    }
  }

  /// US-40: asks the password-reset function for a 6-digit code. The answer is the same whether or not the email
  /// has an account. Throws [ResetRefused] ('wait' with [ResetRefused.retryAfter] seconds, or 'unreachable').
  Future<void> sendPasswordReset(String email) => _reset({'action': 'request', 'email': email});

  /// US-40: sets the new password with the code. Every session of the account is signed out, including this
  /// device's, so the user signs in again with the new password. Throws [ResetRefused] with a [resetRefusals] key.
  Future<void> resetPassword({required String email, required String code, required String newPassword}) =>
      _reset({'action': 'confirm', 'email': email, 'code': normalizeCode(code), 'password': newPassword});

  Future<void> _reset(Map<String, dynamic> body) async {
    try {
      await db.functions.invoke('password-reset', body: body);
    } on FunctionException catch (e) {
      throw resetFailure(e.details);
    } catch (_) {
      throw const ResetRefused('unreachable');
    }
  }

  /// Takes this device's push token off the account first, so the next account signed in here does not receive
  /// its notifications (QA H-1). Signing out never fails or hangs because of that step.
  Future<void> signOut() async {
    try {
      await db.rpc('set_push_token', params: {'p_token': null}).timeout(const Duration(seconds: 5));
    } catch (_) {
      // Offline or already signed out: the session still ends below.
    }
    await db.auth.signOut();
  }
}
