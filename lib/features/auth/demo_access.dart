import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../core/supabase.dart';
import '../../l10n/l10n.dart';
import 'auth_repository.dart';

/// The showcase site's one-tap sign-in. `?demo=owner`, `?demo=vet` or `?demo=admin` in the address signs straight in
/// with that demo account: the Arabic one, or the English one when the app is in English.
///
/// The accounts come from the BAYTAR_DEMO_ACCOUNTS build define, a JSON object with a shared `password` and an email
/// per role under `ar` and `en`. Only the showcase build passes it, so every other build ignores `?demo=` and the
/// repository holds no sign-in details.
class DemoAccess {
  DemoAccess._();

  static const _accounts = String.fromEnvironment('BAYTAR_DEMO_ACCOUNTS');

  /// Signs in when the address asks for a demo role. If that fails, the person simply lands on the sign-in page.
  static Future<void> signInFromAddress() async {
    if (!kIsWeb || _accounts.isEmpty) return;
    final account = pick(_accounts, Uri.base, english: AppLanguage.instance.isEnglish);
    if (account == null || db.auth.currentUser?.email == account.email) return;
    final repository = AuthRepository();
    try {
      if (db.auth.currentSession != null) await repository.signOut();
      await repository.signIn(account.email, account.password);
    } catch (e) {
      debugPrint('Demo sign-in failed: $e');
    }
  }

  /// The account `?demo=<role>` asks for, read before or inside the `#` part of [address]. Null when the address asks
  /// for none, the role is unknown, or [accounts] is not valid.
  @visibleForTesting
  static ({String email, String password})? pick(String accounts, Uri address, {required bool english}) {
    var role = address.queryParameters['demo'];
    final fragment = address.fragment;
    final q = fragment.indexOf('?');
    if (role == null && q >= 0) role = Uri.splitQueryString(fragment.substring(q + 1))['demo'];
    if (role == null) return null;
    final Object? all;
    try {
      all = jsonDecode(accounts);
    } on FormatException {
      return null;
    }
    if (all is! Map) return null;
    final emails = all[english ? 'en' : 'ar'];
    final email = emails is Map ? emails[role.toLowerCase()] : null;
    final password = all['password'];
    if (email is! String || password is! String || email.isEmpty || password.isEmpty) return null;
    return (email: email, password: password);
  }
}
