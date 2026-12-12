import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';
import 'auth_repository.dart';
import 'auth_validators.dart';

/// US-40 Reset a Forgotten Password. Step 1: the email; the server sends a 6-digit code (10 minutes, once).
/// Step 2: the code and the new password, twice. On success every session of the account is signed out and the
/// screen returns the email to the sign-in screen, which says so.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.repository});

  /// For tests; the real one by default.
  final AuthRepository? repository;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static const resendAfter = 60;

  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  late final AuthRepository _repo = widget.repository ?? AuthRepository();
  bool _sent = false;
  bool _busy = false;
  bool _hidden = true;

  /// The [resetRefusals] key of the last refusal; its text is read on every build so it follows the language.
  String? _error;
  int _wait = 0;
  Timer? _ticker;

  void _startCountdown(int seconds) {
    _ticker?.cancel();
    setState(() => _wait = seconds);
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _wait = _wait > 0 ? _wait - 1 : 0);
      if (_wait == 0) t.cancel();
    });
  }

  Future<void> _send() async {
    setState(() => _error = null);
    if (validateEmail(_email.text) != null) {
      _form.currentState!.validate();
      return;
    }
    setState(() => _busy = true);
    try {
      await _repo.sendPasswordReset(_email.text);
      if (!mounted) return;
      setState(() => _sent = true);
      _startCountdown(resendAfter);
    } on ResetRefused catch (e) {
      if (!mounted) return;
      if (e.reason == 'wait') {
        // A code was sent a moment ago: go on to the code step and count down to the next one.
        setState(() => _sent = true);
        _startCountdown(e.retryAfter ?? resendAfter);
      } else {
        setState(() => _error = e.reason);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _change() async {
    setState(() => _error = null);
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await _repo.resetPassword(email: _email.text, code: _code.text, newPassword: _password.text);
      if (mounted) context.pop(_email.text.trim().toLowerCase());
    } on ResetRefused catch (e) {
      if (mounted) setState(() => _error = e.reason);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _changeEmail() {
    _ticker?.cancel();
    setState(() {
      _sent = false;
      _error = null;
      _wait = 0;
      _code.clear();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    for (final c in [_email, _code, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final email = _email.text.trim().toLowerCase();
    final error = _error == null ? null : resetRefusals[_error];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.auth.resetTitle)),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: [
          Center(child: _Medallion(_sent ? Icons.mark_email_read_outlined : Icons.lock_reset)),
          const SizedBox(height: 16),
          Text(
            _sent ? l10n.auth.resetCodeStep : l10n.auth.resetIntro,
            textAlign: TextAlign.center,
            style: text.titleMedium!.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (!_sent)
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(labelText: l10n.auth.email, prefixIcon: const Icon(Icons.mail_outline)),
                  validator: validateEmail,
                  onFieldSubmitted: (_) => _send(),
                )
              else ...[
                NoticeBanner(
                  l10n.auth.resetCodeSent(email),
                  icon: Icons.mark_email_unread_outlined,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _code,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.center,
                  style: text.titleLarge!.copyWith(letterSpacing: 8),
                  decoration: InputDecoration(labelText: l10n.auth.sixDigitCode, counterText: ''),
                  validator: validateOtp,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _password,
                  obscureText: _hidden,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    labelText: l10n.auth.newPassword,
                    helperText: l10n.auth.newPasswordHelper,
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      tooltip: _hidden ? l10n.auth.showPassword : l10n.auth.hidePassword,
                      onPressed: () => setState(() => _hidden = !_hidden),
                      icon: Icon(_hidden ? Icons.visibility : Icons.visibility_off),
                    ),
                  ),
                  validator: validateNewPassword,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _confirm,
                  obscureText: _hidden,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    labelText: l10n.auth.confirmPassword,
                    prefixIcon: const Icon(Icons.lock_outline),
                  ),
                  validator: (v) => validatePasswordMatch(_password.text, v),
                  onFieldSubmitted: (_) => _change(),
                ),
              ],
              if (error != null) ...[
                const SizedBox(height: 14),
                NoticeBanner(error, tone: Tone.danger, icon: Icons.error_outline),
              ],
              const SizedBox(height: 20),
              BusyButton(
                busy: _busy,
                onPressed: _sent ? _change : _send,
                label: _sent ? l10n.auth.changePassword : l10n.auth.sendCode,
              ),
              if (_sent)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  // Wraps on narrow screens instead of overflowing.
                  child: Wrap(alignment: WrapAlignment.spaceBetween, children: [
                    TextButton(onPressed: _busy ? null : _changeEmail, child: Text(l10n.auth.changeEmail)),
                    TextButton(
                      onPressed: _busy || _wait > 0 ? null : _send,
                      child: Text(_wait > 0 ? l10n.auth.resendIn(_wait) : l10n.auth.resendCode),
                    ),
                  ]),
                ),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Icon on a soft juniper disc at the top of the short account screens.
class _Medallion extends StatelessWidget {
  const _Medallion(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
        width: 88,
        height: 88,
        decoration: BoxDecoration(
          color: Palette.juniperSoft,
          shape: BoxShape.circle,
          border: Border.all(color: Palette.surface, width: 4),
          boxShadow: softShadow,
        ),
        child: Icon(icon, size: 38, color: Palette.juniper),
      );
}
