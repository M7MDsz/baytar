import 'package:baytar/features/follow_ups/follow_up.dart';
import 'package:baytar/features/follow_ups/follow_up_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

// US-41 Book a Follow-up Consultation.
void main() {
  setUpAll(() => initializeDateFormatting('ar'));

  Widget host(Widget child) => MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      );

  group('US-41 the follow-up status', () {
    test('reads every state, and anything unknown is unavailable', () {
      for (final s in FollowUpState.values) {
        expect(FollowUpState.parse(s.name), s);
      }
      expect(FollowUpState.parse('something_new'), FollowUpState.unavailable);
    });

    test('a follow-up knows the consultation it follows', () {
      final s = FollowUpStatus.fromMap({
        'state': 'unavailable',
        'follows_id': 'a1',
        'follows_starts_at': '2026-11-30T09:00:00Z',
      });
      expect(s.isFollowUp, isTrue);
      expect(FollowUpStatus.fromMap({'state': 'available'}).isFollowUp, isFalse);
    });

    test('every refusal of the server has words for the owner', () {
      for (final code in ['follow_up_unavailable', 'follow_up_closed', 'follow_up_exists', 'case_already_booked', 'slot_unavailable']) {
        expect(followUpErrors[code], isNotNull, reason: code);
      }
    });

    testWidgets('available: offers the booking button with the vet and the deadline', (tester) async {
      await tester.pumpWidget(host(FollowUpSection(
        appointmentId: 'a1',
        load: () async => FollowUpStatus.fromMap({
          'state': 'available',
          'vet_name': 'سارة القحطاني',
          'vet_id': 'v1',
          'closes_at': '2026-12-14T09:00:00Z',
        }),
      )));
      await tester.pumpAndSettle();
      expect(find.text('حجز موعد متابعة'), findsOneWidget);
      expect(find.textContaining('سارة القحطاني'), findsOneWidget);
      expect(find.textContaining('متاح حتى'), findsOneWidget);
    });

    testWidgets('booked: shows the follow-up instead of the button', (tester) async {
      await tester.pumpWidget(host(FollowUpSection(
        appointmentId: 'a1',
        load: () async => FollowUpStatus.fromMap({
          'state': 'booked',
          'vet_name': 'سارة القحطاني',
          'follow_up_id': 'a2',
          'follow_up_starts_at': '2026-12-08T09:00:00Z',
          'follow_up_status': 'booked',
        }),
      )));
      await tester.pumpAndSettle();
      expect(find.text('موعد المتابعة'), findsOneWidget);
      expect(find.text('حجز موعد متابعة'), findsNothing);
    });

    testWidgets('closed and busy explain why; unavailable shows nothing', (tester) async {
      await tester.pumpWidget(host(FollowUpSection(appointmentId: 'a1', load: () async => FollowUpStatus.fromMap({'state': 'closed'}))));
      await tester.pumpAndSettle();
      expect(find.textContaining('انتهت مدة حجز المتابعة'), findsOneWidget);

      await tester.pumpWidget(host(FollowUpSection(key: UniqueKey(), appointmentId: 'a1', load: () async => FollowUpStatus.fromMap({'state': 'busy'}))));
      await tester.pumpAndSettle();
      expect(find.textContaining('موعد قادم بالفعل'), findsOneWidget);

      await tester.pumpWidget(host(FollowUpSection(key: UniqueKey(), appointmentId: 'a1', load: () async => FollowUpStatus.fromMap({'state': 'unavailable'}))));
      await tester.pumpAndSettle();
      expect(find.byType(Card), findsNothing);
      expect(find.textContaining('متابعة'), findsNothing);
    });

    testWidgets('a follow-up links back to the consultation it follows', (tester) async {
      await tester.pumpWidget(host(FollowUpSection(
        appointmentId: 'a2',
        load: () async => FollowUpStatus.fromMap({'state': 'unavailable', 'follows_id': 'a1', 'follows_starts_at': '2026-11-30T09:00:00Z'}),
      )));
      await tester.pumpAndSettle();
      expect(find.text('استشارة متابعة'), findsOneWidget);
      expect(find.textContaining('تتابع استشارة'), findsOneWidget);
    });

    testWidgets('a server error hides the section', (tester) async {
      await tester.pumpWidget(host(FollowUpSection(appointmentId: 'a1', load: () async => throw Exception('appointment_not_found'))));
      await tester.pumpAndSettle();
      expect(find.textContaining('متابعة'), findsNothing);
    });
  });
}
