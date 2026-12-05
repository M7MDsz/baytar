import 'package:baytar/core/session.dart';
import 'package:baytar/features/no_show/no_show.dart';
import 'package:baytar/features/no_show/no_show_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

// US-43 Mark a No-Show.
void main() {
  setUpAll(() => initializeDateFormatting('ar'));

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  Widget host(Widget child) => MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      );

  group('US-43 when a no-show can be reported', () {
    final start = DateTime(2026, 12, 5, 10);
    bool can({int after = 16, String status = 'booked', DateTime? ended, bool joined = true, bool otherJoined = false}) =>
        canReportNoShow(
          startsAt: start,
          status: status,
          endedAt: ended,
          myJoinedAt: joined ? start : null,
          otherJoinedAt: otherJoined ? start : null,
          now: start.add(Duration(minutes: after)),
        );

    test('15 minutes after the start, by someone who joined, when the other side did not', () {
      expect(can(), isTrue);
      expect(can(after: 15), isTrue);
      expect(can(after: 14), isFalse);
      expect(can(joined: false), isFalse);
      expect(can(otherJoined: true), isFalse);
      expect(can(status: 'completed'), isFalse);
      expect(can(status: 'missed'), isFalse);
      expect(can(ended: start), isFalse);
    });

    test('before the 15 minutes, the time it opens is known', () {
      final opens = noShowOpensAt(startsAt: start, status: 'booked', myJoinedAt: start, now: start.add(const Duration(minutes: 5)));
      expect(opens, start.add(noShowAfter));
      expect(noShowOpensAt(startsAt: start, status: 'booked', now: start), isNull, reason: 'not joined');
      expect(noShowOpensAt(startsAt: start, status: 'booked', myJoinedAt: start, now: start.add(const Duration(minutes: 20))), isNull);
    });

    test('every refusal of the server has words', () {
      for (final code in ['not_booked', 'too_early_for_no_show', 'join_first', 'other_side_joined']) {
        expect(noShowErrors[code], isNotNull, reason: code);
      }
    });

    testWidgets('the owner confirms, the consultation closes, and the page reloads', (tester) async {
      phone(tester);
      final reported = <String>[];
      var reloaded = false;
      await tester.pumpWidget(host(NoShowButton(
        appointmentId: 'a1',
        role: UserRole.owner,
        startsAt: DateTime.now().subtract(const Duration(minutes: 20)),
        status: 'booked',
        myJoinedAt: DateTime.now().subtract(const Duration(minutes: 19)),
        onReported: () => reloaded = true,
        report: (id) async {
          reported.add(id);
          return 'vet';
        },
      )));
      await tester.tap(find.text('الطبيب لم ينضم'));
      await tester.pumpAndSettle();
      expect(find.text('الطبيب لم ينضم؟'), findsOneWidget);
      await tester.tap(find.text('إغلاق الاستشارة'));
      await tester.pumpAndSettle();
      expect(reported, ['a1']);
      expect(reloaded, isTrue);
    });

    testWidgets('backing out of the question reports nothing', (tester) async {
      phone(tester);
      final reported = <String>[];
      await tester.pumpWidget(host(NoShowButton(
        appointmentId: 'a1',
        role: UserRole.vet,
        startsAt: DateTime.now().subtract(const Duration(minutes: 20)),
        status: 'booked',
        myJoinedAt: DateTime.now().subtract(const Duration(minutes: 19)),
        onReported: () {},
        report: (id) async {
          reported.add(id);
          return 'owner';
        },
      )));
      await tester.tap(find.text('المالك لم ينضم'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تراجع'));
      await tester.pumpAndSettle();
      expect(reported, isEmpty);
    });

    testWidgets('before 15 minutes there is a note with the time instead of the button', (tester) async {
      await tester.pumpWidget(host(NoShowButton(
        appointmentId: 'a1',
        role: UserRole.owner,
        startsAt: DateTime.now().subtract(const Duration(minutes: 3)),
        status: 'booked',
        myJoinedAt: DateTime.now().subtract(const Duration(minutes: 2)),
        onReported: () {},
      )));
      expect(find.text('الطبيب لم ينضم'), findsNothing);
      expect(find.textContaining('يمكنك إغلاق الاستشارة كفائتة من'), findsOneWidget);
    });

    testWidgets('a missed consultation offers the owner a new booking straight away', (tester) async {
      await tester.pumpWidget(host(const OwnerMissedBanner(noShowBy: 'vet', vetId: 'v1', vetName: 'سارة')));
      expect(find.text('موعد جديد مع الطبيب نفسه'), findsOneWidget);
      expect(find.text('اختيار طبيب آخر'), findsOneWidget);
      await tester.pumpWidget(host(const OwnerMissedBanner(noShowBy: 'owner', vetId: 'v1', vetName: 'سارة')));
      expect(find.text('حجز موعد جديد'), findsOneWidget);
      expect(find.text('اختيار طبيب آخر'), findsNothing);
    });
  });
}
