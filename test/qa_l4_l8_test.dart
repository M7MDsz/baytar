import 'package:baytar/core/session.dart';
import 'package:baytar/features/animals/animal.dart';
import 'package:baytar/features/vets/vet_filters_sheet.dart';
import 'package:baytar/features/voice/voice_recorder_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// QA L-4 (unknown role), L-8 (no recording before an animal is chosen), US-09 availability label, and the animal's
// age in correct Arabic (Sprint 4 QA: «3 سنة»).
void main() {
  Map<String, dynamic> profile(String role) => {'id': 'u', 'role': role, 'full_name': 'Test User', 'email': 'u@example.com'};

  test('known roles parse; an unknown role throws UnknownRole instead of a generic error (QA L-4)', () {
    expect(Profile.fromMap(profile('owner')).role, UserRole.owner);
    expect(Profile.fromMap(profile('vet')).role, UserRole.vet);
    expect(Profile.fromMap(profile('admin')).role, UserRole.admin);
    expect(() => Profile.fromMap(profile('pharmacist')), throwsA(isA<UnknownRole>()));
  });

  test('the sign-out notice is read once', () {
    final s = Session.instance;
    s.notice = unknownRoleNotice;
    expect(s.takeNotice(), unknownRoleNotice);
    expect(s.takeNotice(), isNull);
  });

  testWidgets('the record button is off until enabled (QA L-8)', (tester) async {
    Future<void> pump(bool enabled) => tester.pumpWidget(MaterialApp(
          home: Scaffold(body: VoiceRecorderField(value: null, onChanged: (_) {}, enabled: enabled)),
        ));
    await pump(false);
    expect(tester.widget<ButtonStyleButton>(find.byWidgetPredicate((w) => w is ButtonStyleButton)).onPressed, isNull);
    await pump(true);
    expect(tester.widget<ButtonStyleButton>(find.byWidgetPredicate((w) => w is ButtonStyleButton)).onPressed, isNotNull);
  });

  test('the 1-day availability filter says 24 hours, not today (US-09)', () {
    expect(availabilityLabels[1], 'خلال 24 ساعة');
  });

  test('ages read as Arabic counts them (Sprint 4 QA)', () {
    expect([for (final n in [0, 1, 2, 3, 10, 11, 15]) arabicYears(n)],
        ['أقل من سنة', 'سنة واحدة', 'سنتان', '3 سنوات', '10 سنوات', '11 سنة', '15 سنة']);
    expect([for (final n in [0, 1, 2, 5, 11]) arabicMonths(n)], ['أقل من شهر', 'شهر واحد', 'شهران', '5 أشهر', '11 شهراً']);
  });
}
