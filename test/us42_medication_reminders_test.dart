import 'package:baytar/features/medication_reminders/dose_schedule.dart';
import 'package:baytar/features/medication_reminders/medication_reminder.dart';
import 'package:baytar/features/medication_reminders/medication_reminders_repository.dart';
import 'package:baytar/features/medication_reminders/medication_reminders_section.dart';
import 'package:baytar/features/medication_reminders/reminder_sheet.dart';
import 'package:baytar/features/treatment_notes/treatment_note.dart';
import 'package:baytar/core/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

class _FakeRepo implements MedicationRemindersRepository {
  _FakeRepo(this._notes);

  final List<TreatmentNote> _notes;
  final reminders_ = <MedicationReminder>[];
  final sets = <(String, int, List<String>, int)>[];
  final stops = <(String, int)>[];

  @override
  Future<List<TreatmentNote>> notes(String appointmentId) async => _notes;

  @override
  Future<List<MedicationReminder>> reminders(String appointmentId) async => [...reminders_];

  @override
  Future<DateTime?> set(String noteId, int position, List<String> times, int days) async {
    sets.add((noteId, position, times, days));
    reminders_.removeWhere((r) => r.noteId == noteId && r.position == position);
    final today = DateTime(2026, 12, 5);
    reminders_.add(MedicationReminder(
      noteId: noteId,
      position: position,
      medicineName: 'x',
      dose: 'x',
      doseTimes: times,
      startsOn: today,
      endsOn: today.add(Duration(days: days - 1)),
      nextDueAt: DateTime(2026, 12, 5, 20),
    ));
    return DateTime(2026, 12, 5, 20);
  }

  @override
  Future<void> stop(String noteId, int position) async {
    stops.add((noteId, position));
    reminders_.removeWhere((r) => r.noteId == noteId && r.position == position);
  }
}

TreatmentNote note(String id, List<Medicine> medicines, {String? corrects}) => TreatmentNote(
      id: id,
      appointmentId: 'a1',
      vetName: 'سارة القحطاني',
      licenseNumber: 'L-100',
      issuedAt: DateTime(2026, 12, 4, 10),
      careInstructions: 'نظّف الأذن بلطف',
      correctsNoteId: corrects,
      medicines: medicines,
    );

const amox = Medicine(name: 'أموكسيسيلين', dose: '250 ملغ', frequency: 'مرتين يومياً', duration: '5 أيام');
const drops = Medicine(name: 'قطرة أذن', dose: '3 نقاط', frequency: 'كل 8 ساعات', duration: 'أسبوع');

// US-42 Get Medication Reminders.
void main() {
  setUpAll(() => initializeDateFormatting('ar'));

  group('reading the note', () {
    test('doses a day from what the veterinarian wrote', () {
      expect(dosesPerDay('مرتين يومياً'), 2);
      expect(dosesPerDay('مرة يومياً'), 1);
      expect(dosesPerDay('مرة واحدة في اليوم'), 1);
      expect(dosesPerDay('ثلاث مرات يومياً'), 3);
      expect(dosesPerDay('٣ مرات يومياً'), 3);
      expect(dosesPerDay('كل ٨ ساعات'), 3);
      expect(dosesPerDay('كل 12 ساعة'), 2);
      expect(dosesPerDay('صباحاً ومساءً'), 2);
      expect(dosesPerDay('twice daily'), 2);
      expect(dosesPerDay('every 6 hours'), 4);
      expect(dosesPerDay('عند الحاجة'), isNull);
      expect(dosesPerDay('ثلاث مرات بشكل مستمر'), 3, reason: '«مستمر» is not «ست»');
      expect(dosesPerDay('كل ساعة'), isNull, reason: 'no number of hours');
      expect(dosesPerDay('10 مرات'), maxDoseTimes);
    });

    test('days from the duration', () {
      expect(courseDays('5 أيام'), 5);
      expect(courseDays('٧ أيام'), 7);
      expect(courseDays('أسبوع'), 7);
      expect(courseDays('أسبوعين'), 14);
      expect(courseDays('3 أسابيع'), 21);
      expect(courseDays('شهر'), 30);
      expect(courseDays('يومين'), 2);
      expect(courseDays('10 days'), 10);
      expect(courseDays('حتى يتحسن'), isNull);
      expect(courseDays('6 أشهر'), maxCourseDays);
    });

    test('suggested times spread through the day, in order', () {
      expect(defaultTimes(1), ['08:00']);
      expect(defaultTimes(2), ['08:00', '20:00']);
      expect(defaultTimes(3), ['08:00', '14:00', '20:00']);
      expect(defaultTimes(9).length, maxDoseTimes);
      expect(sortedTimes(['20:00', '08:00', '20:00']), ['08:00', '20:00']);
    });

    test('days read naturally in Arabic', () {
      expect(daysLabel(1, arabicDigits), 'يوم واحد');
      expect(daysLabel(2, arabicDigits), 'يومان');
      expect(daysLabel(5, arabicDigits), '٥ أيام');
      expect(daysLabel(14, arabicDigits), '١٤ يوماً');
    });

    test('every refusal of the server has words', () {
      for (final code in ['note_not_found', 'note_corrected', 'medicine_not_found', 'bad_times', 'bad_days']) {
        expect(reminderErrors[code], isNotNull, reason: code);
      }
    });

    test('a reminder reads back with its times and days', () {
      final r = MedicationReminder.fromMap({
        'note_id': 'n1',
        'position': 1,
        'medicine_name': 'أموكسيسيلين',
        'dose': '250 ملغ',
        'dose_times': ['08:00', '20:00'],
        'starts_on': '2026-12-05',
        'ends_on': '2026-12-09',
        'next_due_at': '2026-12-05T17:00:00Z',
      });
      expect(r.doseTimes, ['08:00', '20:00']);
      expect(r.days, 5);
      expect(r.nextDueAt, isNotNull);
    });
  });

  group('the reminder section', () {
    Future<void> open(WidgetTester tester, _FakeRepo repo, {ReminderChoice? choice}) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: SingleChildScrollView(
              child: MedicationRemindersSection(
                appointmentId: 'a1',
                repository: repo,
                pickReminder: (_, m, current) async => choice,
              ),
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
    }

    testWidgets('one switch per medicine of the current note', (tester) async {
      await open(tester, _FakeRepo([note('n1', [amox, drops])]));
      expect(find.text('تذكير الدواء'), findsOneWidget);
      expect(find.byType(Switch), findsNWidgets(2));
    });

    testWidgets('nothing when the consultation has no medicine', (tester) async {
      await open(tester, _FakeRepo([note('n1', const [])]));
      expect(find.text('تذكير الدواء'), findsNothing);
    });

    testWidgets('a corrected note offers only the correction\'s medicines', (tester) async {
      await open(tester, _FakeRepo([note('n1', [amox, drops]), note('n2', [amox], corrects: 'n1')]));
      expect(find.byType(Switch), findsOneWidget);
    });

    testWidgets('turning it on saves the chosen times and days and shows the next dose', (tester) async {
      final repo = _FakeRepo([note('n1', [amox, drops])]);
      await open(tester, repo, choice: (times: ['08:00', '20:00'], days: 5));
      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      final (noteId, position, times, days) = repo.sets.single;
      expect((noteId, position, days), ('n1', 1, 5));
      expect(times, ['08:00', '20:00']);
      expect(find.textContaining('الجرعة القادمة'), findsOneWidget);
      expect(find.text('تعديل الأوقات'), findsOneWidget);
    });

    testWidgets('backing out of the sheet saves nothing', (tester) async {
      final repo = _FakeRepo([note('n1', [amox])]);
      await open(tester, repo);
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(repo.sets, isEmpty);
      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    });

    testWidgets('turning it off stops it at once', (tester) async {
      final repo = _FakeRepo([note('n1', [amox])]);
      await repo.set('n1', 1, ['08:00'], 3);
      await open(tester, repo);
      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(repo.stops.single, ('n1', 1));
      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    });
  });

  testWidgets('the sheet starts from the note: twice a day for 5 days', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    ReminderChoice? chosen;
    await tester.pumpWidget(MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => chosen = await showReminderSheet(context, medicine: amox),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(InputChip), findsNWidgets(2));
    expect(find.text('٥ أيام'), findsOneWidget);
    await tester.tap(find.byTooltip('يوم أكثر'));
    await tester.pump();
    expect(find.text('٦ أيام'), findsOneWidget);
    await tester.tap(find.text('تشغيل التذكير'));
    await tester.pumpAndSettle();
    expect(chosen?.times, ['08:00', '20:00']);
    expect(chosen?.days, 6);
  });
}
