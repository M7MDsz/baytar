import 'package:baytar/core/catalog.dart';
import 'package:baytar/core/formatting.dart';
import 'package:baytar/core/validators.dart';
import 'package:baytar/features/auth/sign_in_screen.dart';
import 'package:baytar/l10n/l10n.dart';
import 'package:baytar/l10n/language_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The app's own setup: the language scope around a MaterialApp that follows the chosen locale.
Widget app(Widget home) => AppLanguageScope(
      builder: (context, locale) => MaterialApp(
        locale: locale,
        supportedLocales: AppLanguage.supported,
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: home,
      ),
    );

/// A const widget that reads its text through l10n: it must still update when the language changes.
class _ConstProbe extends StatelessWidget {
  const _ConstProbe();

  @override
  Widget build(BuildContext context) => Text(l10n.common.retry, key: const ValueKey('probe'));
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ar');
    await initializeDateFormatting('en');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppLanguage.instance.value = AppLanguage.arabic;
  });

  tearDown(() => AppLanguage.instance.value = AppLanguage.arabic);

  group('language choice', () {
    test('Arabic is the default', () {
      expect(AppLanguage.instance.isEnglish, isFalse);
      expect(l10n.common.retry, 'إعادة المحاولة');
      expect(speciesLabels['cat'], 'قطة');
    });

    test('the choice is saved and read back on the next start', () async {
      await AppLanguage.instance.choose(AppLanguage.english);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('baytar.language'), 'en');

      AppLanguage.instance.value = AppLanguage.arabic; // a fresh start
      await AppLanguage.instance.load();
      expect(AppLanguage.instance.isEnglish, isTrue);
      expect(l10n.common.retry, 'Try again');
    });

    test('a saved Arabic choice stays Arabic', () async {
      SharedPreferences.setMockInitialValues({'baytar.language': 'ar'});
      await AppLanguage.instance.load();
      expect(AppLanguage.instance.isEnglish, isFalse);
    });

    test('?lang= in the web address, before or inside the #/route part', () {
      String? lang(String url) => AppLanguage.languageFromAddress(Uri.parse(url));
      expect(lang('https://m7mdsz.github.io/baytar/?lang=en#/sign-in'), 'en');
      expect(lang('https://m7mdsz.github.io/baytar/#/sign-in?lang=en'), 'en');
      expect(lang('http://127.0.0.1:8094/?lang=AR'), 'ar');
      expect(lang('http://127.0.0.1:8094/#/sign-in'), isNull);
      expect(lang('http://127.0.0.1:8094/?lang=fr'), isNull);
    });
  });

  group('texts follow the language', () {
    test('lists, form checks and dates', () async {
      await AppLanguage.instance.choose(AppLanguage.english);
      expect(labelList(specialtyLabels, ['equine', 'surgery']), 'Horses, Surgery');
      expect(requiredText('', 'Name'), 'Name is required');
      expect(formatDayTime(DateTime(2026, 12, 12, 15, 30)), 'Saturday, December 12, 3:30 PM');

      await AppLanguage.instance.choose(AppLanguage.arabic);
      expect(labelList(specialtyLabels, ['equine', 'surgery']), 'خيول، جراحة');
      expect(requiredText('', 'الاسم'), 'أدخل الاسم');
      expect(formatDate(DateTime(2026, 12, 12)), '2026/12/12');
    });
  });

  group('the switch flips texts and direction', () {
    testWidgets('a const widget and the page direction follow the language, and back', (tester) async {
      await tester.pumpWidget(app(const Scaffold(body: Column(children: [_ConstProbe(), LanguageToggle()]))));
      final probe = find.byKey(const ValueKey('probe'));
      expect(tester.widget<Text>(probe).data, 'إعادة المحاولة');
      expect(Directionality.of(tester.element(probe)), TextDirection.rtl);

      await tester.tap(find.byKey(const ValueKey('language-toggle')));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(probe).data, 'Try again');
      expect(Directionality.of(tester.element(probe)), TextDirection.ltr);
      expect(find.text('العربية'), findsOneWidget); // the switch now offers Arabic, written in Arabic

      await tester.tap(find.byKey(const ValueKey('language-toggle')));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(probe).data, 'إعادة المحاولة');
      expect(Directionality.of(tester.element(probe)), TextDirection.rtl);
    });

    testWidgets('sign-in page: the switch is on the header, at the end side, and turns the page into English',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(const SignInScreen()));
      await tester.pumpAndSettle();

      final toggle = find.byKey(const ValueKey('language-toggle'));
      expect(find.text('English'), findsOneWidget);
      expect(find.text('تسجيل الدخول'), findsOneWidget);
      expect(tester.getCenter(toggle).dx, lessThan(195)); // end side = left in Arabic

      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('تسجيل الدخول'), findsNothing);
      expect(Directionality.of(tester.element(find.text('Sign in'))), TextDirection.ltr);
      expect(tester.getCenter(toggle).dx, greaterThan(195)); // end side = right in English
      expect(AppLanguage.instance.isEnglish, isTrue);
    });

    testWidgets('account page picker: choosing English switches and saves', (tester) async {
      await tester.pumpWidget(app(const Scaffold(body: LanguagePicker())));
      expect(find.text('اللغة'), findsOneWidget);

      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      expect(find.text('Language'), findsOneWidget);
      expect(Directionality.of(tester.element(find.text('Language'))), TextDirection.ltr);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('baytar.language'), 'en');

      await tester.tap(find.text('العربية'));
      await tester.pumpAndSettle();
      expect(find.text('اللغة'), findsOneWidget);
      expect(prefs.getString('baytar.language'), 'ar');
    });
  });
}
