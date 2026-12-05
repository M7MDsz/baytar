import 'package:baytar/features/auth/auth_repository.dart';
import 'package:baytar/features/auth/auth_validators.dart';
import 'package:baytar/features/auth/forgot_password_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _FakeAuth extends AuthRepository {
  final requests = <String>[];
  final confirms = <(String, String, String)>[];
  ResetRefused? refuseConfirm;
  ResetRefused? refuseRequest;

  @override
  Future<void> sendPasswordReset(String email) async {
    requests.add(email);
    if (refuseRequest != null) throw refuseRequest!;
  }

  @override
  Future<void> resetPassword({required String email, required String code, required String newPassword}) async {
    confirms.add((email, code, newPassword));
    if (refuseConfirm != null) throw refuseConfirm!;
  }
}

// US-40 Reset a Forgotten Password.
void main() {
  test('the server answer becomes a reason the screen can show', () {
    expect(resetFailure({'error': 'invalid_code'}).reason, 'invalid_code');
    final wait = resetFailure({'error': 'wait', 'retry_after': 42});
    expect((wait.reason, wait.retryAfter), ('wait', 42));
    expect(resetFailure({'error': 'something_new'}).reason, 'unreachable');
    expect(resetFailure('<html>').reason, 'unreachable');
    for (final r in ['invalid_code', 'too_many_attempts', 'weak_password', 'wait', 'unreachable']) {
      expect(resetRefusals[r], isNotNull);
    }
  });

  test('a code typed with Arabic digits is accepted and sent as Western digits (QA)', () {
    expect(normalizeCode(' ٨٥١ ٣٣٨ '), '851338');
    expect(normalizeCode('۸۵۱۳۳۸'), '851338');
    expect(validateOtp('٨٥١٣٣٨'), isNull);
    expect(validateOtp('851338'), isNull);
    expect(validateOtp('٨٥١٣٣'), isNotNull);
  });

  test('the confirmation must match the new password', () {
    expect(validatePasswordMatch('Baytar2027', 'Baytar2027'), isNull);
    expect(validatePasswordMatch('Baytar2027', 'Baytar2028'), isNotNull);
    expect(validatePasswordMatch('Baytar2027', ''), isNotNull);
  });

  Future<(_FakeAuth, ValueNotifier<String?>)> open(WidgetTester tester) async {
    // A tall phone, so the whole form fits on screen.
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final auth = _FakeAuth();
    final result = ValueNotifier<String?>(null);
    final router = GoRouter(routes: [
      GoRoute(
        path: '/',
        builder: (context, _) => Scaffold(
          body: TextButton(
            onPressed: () async => result.value = await context.push<String>('/forgot-password'),
            child: const Text('open'),
          ),
        ),
      ),
      GoRoute(path: '/forgot-password', builder: (_, _) => ForgotPasswordScreen(repository: auth)),
    ]);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return (auth, result);
  }

  testWidgets('email, then code and new password twice; success returns the email to sign-in', (tester) async {
    final (auth, result) = await open(tester);
    await tester.enterText(find.byType(TextFormField), ' Owner.Demo@example.com ');
    await tester.tap(find.text('إرسال الرمز'));
    await tester.pump();
    expect(auth.requests, [' Owner.Demo@example.com ']);
    expect(find.textContaining('صالح لمدة 10 دقائق'), findsOneWidget);
    expect(find.textContaining('إعادة الإرسال بعد'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '123456');
    await tester.enterText(fields.at(1), 'Baytar2027');
    await tester.enterText(fields.at(2), 'Baytar2028');
    await tester.ensureVisible(find.text('تغيير كلمة المرور'));
    await tester.tap(find.text('تغيير كلمة المرور'));
    await tester.pump();
    expect(find.text('كلمتا المرور غير متطابقتين', skipOffstage: false), findsOneWidget);
    expect(auth.confirms, isEmpty);

    await tester.enterText(fields.at(2), 'Baytar2027');
    await tester.ensureVisible(find.text('تغيير كلمة المرور'));
    await tester.tap(find.text('تغيير كلمة المرور'));
    await tester.pumpAndSettle();
    expect(auth.confirms.single, (' Owner.Demo@example.com ', '123456', 'Baytar2027'));
    expect(result.value, 'owner.demo@example.com');
  });

  testWidgets('a wrong code keeps the screen open with the reason', (tester) async {
    final (auth, result) = await open(tester);
    auth.refuseConfirm = const ResetRefused('invalid_code');
    await tester.enterText(find.byType(TextFormField), 'owner.demo@example.com');
    await tester.tap(find.text('إرسال الرمز'));
    await tester.pump();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '000000');
    await tester.enterText(fields.at(1), 'Baytar2027');
    await tester.enterText(fields.at(2), 'Baytar2027');
    await tester.ensureVisible(find.text('تغيير كلمة المرور'));
    await tester.tap(find.text('تغيير كلمة المرور'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(resetRefusals['invalid_code']!));
    expect(find.text(resetRefusals['invalid_code']!), findsOneWidget);
    expect(result.value, isNull);
    await tester.pump(const Duration(seconds: 61));
    expect(find.text('إعادة إرسال الرمز'), findsOneWidget);
  });
}
