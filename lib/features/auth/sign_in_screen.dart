import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/errors.dart';
import '../../core/session.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';
import '../../l10n/language_switch.dart';
import 'auth_repository.dart';
import 'auth_validators.dart';

/// US-30. After sign-in the router opens the start page for the user's role.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _hidden = true;

  /// The messages are read again on every build, so they follow the language switch on this page.
  String Function()? _error;

  /// US-40: shown after a password reset.
  String Function()? _success;

  Future<void> _forgotPassword() async {
    final email = await context.push<String>('/forgot-password');
    if (email == null || !mounted) return;
    setState(() {
      _email.text = email;
      _password.clear();
      _error = null;
      _success = () => l10n.auth.passwordChanged;
    });
  }

  @override
  void initState() {
    super.initState();
    final notice = Session.instance.takeNotice();
    if (notice != null) _error = () => notice;
    Session.instance.addListener(_onSession);
  }

  /// Shows why the app signed the user out (QA L-4), also when this screen never left.
  void _onSession() {
    final notice = Session.instance.takeNotice();
    if (notice != null && mounted) setState(() => _error = () => notice);
  }

  Future<void> _submit() async {
    setState(() {
      _error = null;
      _success = null;
    });
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await AuthRepository().signIn(_email.text, _password.text);
    } on SignInRefused catch (e) {
      if (!mounted) return;
      if (e.reason == 'email_not_confirmed') {
        context.push('/verify-email?email=${Uri.encodeComponent(_email.text.trim())}');
      } else {
        setState(() => _error = () => switch (e.reason) {
              'locked' => l10n.auth.signInLocked,
              'unreachable' => l10n.auth.serverUnreachable,
              _ => l10n.auth.wrongCredentials,
            });
      }
    } catch (e) {
      if (mounted) setState(() => _error = () => friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    Session.instance.removeListener(_onSession);
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        // Light status bar icons over the juniper header.
        body: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light,
          child: Form(
            key: _form,
            child: ListView(padding: EdgeInsets.zero, children: [
              // The language switch sits on the header, where a first-time user sees it before anything else.
              const Stack(fit: StackFit.passthrough, children: [
                _Hero(),
                PositionedDirectional(
                  top: 0,
                  end: 0,
                  child: SafeArea(minimum: EdgeInsets.all(12), child: LanguageToggle(onDark: true)),
                ),
              ]),
              Transform.translate(
                offset: const Offset(0, -44),
                child: Entrance(
                  index: 5,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      AppCard(
                        padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          TextFormField(
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            textDirection: TextDirection.ltr,
                            decoration: InputDecoration(
                              labelText: l10n.auth.email,
                              prefixIcon: const Icon(Icons.mail_outline),
                            ),
                            validator: validateEmail,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _password,
                            obscureText: _hidden,
                            textDirection: TextDirection.ltr,
                            decoration: InputDecoration(
                              labelText: l10n.auth.password,
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                tooltip: _hidden ? l10n.auth.showPassword : l10n.auth.hidePassword,
                                onPressed: () => setState(() => _hidden = !_hidden),
                                icon: Icon(_hidden ? Icons.visibility : Icons.visibility_off),
                              ),
                            ),
                            validator: (v) => (v ?? '').isEmpty ? l10n.auth.enterPassword : null,
                            onFieldSubmitted: (_) => _submit(),
                          ),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: TextButton(
                              onPressed: _forgotPassword,
                              child: Text(l10n.auth.forgotPassword),
                            ),
                          ),
                          if (_success != null && _error == null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: NoticeBanner(_success!(), tone: Tone.success, icon: Icons.check_circle_outline),
                            ),
                          if (_error != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: NoticeBanner(_error!(), tone: Tone.danger, icon: Icons.error_outline),
                            ),
                          BusyButton(busy: _busy, onPressed: _submit, label: l10n.auth.signIn),
                        ]),
                      ),
                      const SizedBox(height: 22),
                      OutlinedButton.icon(
                        onPressed: () => context.push('/sign-up'),
                        icon: const Icon(Icons.pets),
                        label: Text(l10n.auth.signUpAsOwner),
                      ),
                      const SizedBox(height: 6),
                      TextButton.icon(
                        onPressed: () => context.push('/register/vet'),
                        icon: const Icon(Icons.medical_services_outlined, size: 20),
                        label: Text(l10n.auth.registerAsVet),
                      ),
                    ]),
                  ),
                ),
              ),
            ]),
          ),
        ),
      );
}

/// Juniper header with the logo on a white medallion ringed in emerald.
class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [Palette.juniperMid, Palette.juniper],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 36, 24, 76),
          child: Column(children: [
            // The logo settles in with a soft scale and fade, then the name and the form follow.
            TweenAnimationBuilder<double>(
              tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1 : 0, end: 1),
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeOutBack,
              builder: (context, t, child) => Opacity(
                opacity: t.clamp(0.0, 1.0),
                child: Transform.scale(scale: 0.8 + 0.2 * t, child: child),
              ),
              child: Container(
                width: 104,
                height: 104,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Palette.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: Palette.accent, width: 3),
                ),
                child: Image.asset('assets/logo/baytar-mark.png'),
              ),
            ),
            const SizedBox(height: 16),
            Entrance(
              index: 2,
              child: Column(children: [
                Text(l10n.common.appName, style: text.displaySmall!.copyWith(color: Colors.white)),
                const SizedBox(height: 2),
                Text(l10n.auth.tagline, style: text.bodyLarge!.copyWith(color: Colors.white.withValues(alpha: 0.85))),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
