import 'dart:io';

import 'package:baytar/features/record_pdf/record_document.dart';
import 'package:baytar/features/record_pdf/record_pdf.dart';
import 'package:baytar/features/record_pdf/record_pdf_repository.dart';
import 'package:baytar/features/record_pdf/record_pdf_section.dart';
import 'package:baytar/features/record_pdf/verify_record_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

/// A consultation as `consultation_record_document` returns it (US-44).
Map<String, dynamic> sampleRow({bool referral = true, bool correction = true}) => {
      'record_code': 'BTR-7KQ4-M9XD',
      'generated_at': '2026-12-05T12:00:00Z',
      'case_number': 'BYT-26-00412',
      'starts_at': '2026-12-02T16:00:00Z',
      'started_at': '2026-12-02T16:01:00Z',
      'ended_at': '2026-12-02T16:19:00Z',
      'description': 'لونا تحك أذنها اليسرى كثيراً منذ ثلاثة أيام وتهز رأسها، ولاحظت رائحة غير طبيعية وإفرازات بنية داكنة.',
      'animal': {
        'name': 'لونا',
        'species': 'cat',
        'breed': 'شيرازي',
        'sex': 'female',
        'age_years': 2,
        'birth_date': null,
        'weight_kg': 3.8,
        'conditions': null,
        'allergies': 'البنسلين',
      },
      'owner': {'full_name': 'محمد العتيبي', 'mobile': '0551234567'},
      'vet': {'full_name': 'د. سارة القحطاني', 'license_number': 'L-100', 'specialties': ['general', 'small_animals']},
      'outcome': {
        'findings': 'التهاب في الأذن الخارجية اليسرى، والأرجح أنه بسبب عث الأذن مع عدوى بكتيرية ثانوية. لا علامات على إصابة الأذن الوسطى.',
        'guidance': 'تنظيف الأذن بمحلول التنظيف مرتين يومياً قبل القطرة، وإكمال العلاج كاملاً حتى لو تحسنت الأعراض. المتابعة بعد أسبوع.',
        'owner_notes': 'لا تبلل أذنها أثناء الاستحمام، وراقب إن ظهر ميلان في الرأس أو فقدان للتوازن.',
        'approved_at': '2026-12-02T16:24:00Z',
      },
      'notes': [
        {
          'id': 'n1',
          'issued_at': '2026-12-02T16:26:00Z',
          'care_instructions': 'نظف الأذن بلطف بقطعة قطن، دون أعواد قطنية داخل القناة.',
          'corrects_note_id': null,
          'vet_name': 'د. سارة القحطاني',
          'license_number': 'L-100',
          'medicines': [
            {'name': 'قطرة أوريديرم للأذن', 'dose': '3 قطرات', 'frequency': 'مرتين يومياً', 'duration': '7 أيام'},
            {'name': 'ميلوكسيكام', 'dose': '0.1 مل', 'frequency': 'مرة يومياً', 'duration': '3 أيام'},
          ],
        },
        if (correction)
          {
            'id': 'n2',
            'issued_at': '2026-12-02T18:10:00Z',
            'care_instructions': 'نظف الأذن بلطف بقطعة قطن، دون أعواد قطنية داخل القناة.',
            'corrects_note_id': 'n1',
            'vet_name': 'د. سارة القحطاني',
            'license_number': 'L-100',
            'medicines': [
              {'name': 'قطرة أوريديرم للأذن', 'dose': '4 قطرات', 'frequency': 'مرتين يومياً', 'duration': '7 أيام'},
              {'name': 'ميلوكسيكام', 'dose': '0.1 مل', 'frequency': 'مرة يومياً', 'duration': '3 أيام'},
            ],
          },
      ],
      'referral': referral
          ? {
              'reason': 'يحتاج فحصاً بالمنظار للتأكد من سلامة طبلة الأذن قبل أي غسيل للقناة.',
              'instructions': 'مراجعة عيادة بيطرية خلال 3 أيام مع هذا السجل.',
              'created_at': '2026-12-02T16:22:00Z',
            }
          : null,
    };

RecordPdfAssets diskAssets() => RecordPdfAssets(
      regular: File('assets/fonts/IBMPlexSansArabic-Regular.ttf').readAsBytesSync(),
      medium: File('assets/fonts/IBMPlexSansArabic-Medium.ttf').readAsBytesSync(),
      bold: File('assets/fonts/IBMPlexSansArabic-Bold.ttf').readAsBytesSync(),
      logo: File('assets/logo/baytar-mark.png').readAsBytesSync(),
    );

// US-44 Share a Consultation Record as PDF.
void main() {
  setUpAll(() => initializeDateFormatting('ar'));

  test('the record reads every part of the server document', () {
    final d = RecordDocument.fromMap(sampleRow());
    expect(d.animal.name, 'لونا');
    expect(d.licenseNumber, 'L-100');
    expect(d.durationMinutes, 18);
    expect(d.currentNotes.map((n) => n.id), ['n2']);
    expect(d.correctedNotes.map((n) => n.id), ['n1']);
    expect(d.referral?.reason, contains('المنظار'));
    expect(d.fileName, 'Baytar-Record-BYT-26-00412.pdf');
  });

  test('only a real allergy is a warning', () {
    expect(hasAllergy('البنسلين'), isTrue);
    for (final none in [null, '', ' ', 'لا يوجد', 'لا توجد.', 'لا', 'None', '-']) {
      expect(hasAllergy(none), isFalse, reason: '$none');
    }
  });

  test('every word of a paragraph is set apart, one line per paragraph (QA: «غيرطبيعية»)', () {
    final lines = rtlWords('رائحة غير طبيعية  وإفرازات\nالمتابعة بعد أسبوع.');
    expect(lines.map((l) => l.length), [4, 3]);
    expect(lines.first.every((w) => w.trim() == w && w.isNotEmpty), isTrue);
    expect(rtlWords('Otomax').single, ['Otomax']);
  });

  test('Arabic counts read naturally', () {
    expect(minutesLabel(1), 'دقيقة واحدة');
    expect(minutesLabel(2), 'دقيقتان');
    expect(minutesLabel(18), '18 دقيقة');
    expect(minutesLabel(7), '7 دقائق');
    const cat = RecordAnimal(name: 'x', species: 'cat', sex: 'female', ageYears: 2);
    expect(ageLabel(cat), 'سنتان');
    final kitten = RecordAnimal(name: 'x', species: 'cat', sex: 'female', birthDate: DateTime(2026, 9, 1));
    expect(ageLabel(kitten, today: DateTime(2026, 12, 5)), '3 أشهر');
    expect(weightLabel(3.8), '3.8 كغ');
  });

  test('builds a PDF with and without a referral or a correction', () async {
    for (final row in [sampleRow(), sampleRow(referral: false, correction: false)]) {
      final bytes = await buildRecordPdf(RecordDocument.fromMap(row), diskAssets(),
          verifyUrl: 'https://baytar.example/#/verify/BTR-7KQ4-M9XD', today: DateTime(2026, 12, 5));
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
      expect(bytes.length, greaterThan(20000));
    }
    // BAYTAR_PDF_OUT=<file> keeps a sample to look at.
    final out = Platform.environment['BAYTAR_PDF_OUT'];
    if (out != null) {
      File(out).writeAsBytesSync(await buildRecordPdf(RecordDocument.fromMap(sampleRow()), diskAssets(),
          verifyUrl: 'http://127.0.0.1:8090/baytar/#/verify/BTR-7KQ4-M9XD', today: DateTime(2026, 12, 5)));
    }
  });

  group('the download on the record page', () {
    Widget host(Widget child) => MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(body: SingleChildScrollView(child: child)),
          ),
        );

    testWidgets('nothing before the outcome is approved', (tester) async {
      await tester.pumpWidget(host(RecordPdfSection(appointmentId: 'a1', approved: () async => false)));
      await tester.pumpAndSettle();
      expect(find.text('تنزيل السجل PDF'), findsNothing);
    });

    testWidgets('builds the PDF, hands it over with its name, and shows the code', (tester) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final shared = <(int, String, String)>[];
      await tester.pumpWidget(host(RecordPdfSection(
        appointmentId: 'a1',
        approved: () async => true,
        load: () async => RecordDocument.fromMap(sampleRow()),
        share: (bytes, name) async => shared.add((bytes.length, String.fromCharCodes(bytes.take(4)), name)),
      )));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.text('تنزيل السجل PDF'));
        for (var i = 0; i < 100 && shared.isEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
      });
      await tester.pumpAndSettle();
      expect(shared, hasLength(1));
      final (size, magic, name) = shared.single;
      expect(magic, '%PDF');
      expect(size, greaterThan(10000));
      expect(name, 'Baytar-Record-BYT-26-00412.pdf');
      expect(find.text('BTR-7KQ4-M9XD'), findsOneWidget);
    });
  });

  group('checking a code', () {
    final verified = VerifiedRecord.fromMap({
      'case_number': 'BYT-26-00412',
      'consultation_date': '2026-12-02',
      'vet_name': 'سارة القحطاني',
      'license_number': 'L-100',
      'approved_at': '2026-12-02T16:24:00Z',
      'species': 'cat',
    });

    testWidgets('a code from the QR link is checked straight away', (tester) async {
      final asked = <String>[];
      await tester.pumpWidget(MaterialApp(
        home: VerifyRecordScreen(code: 'btr-7kq4-m9xd', verify: (c) async {
          asked.add(c);
          return verified;
        }),
      ));
      await tester.pumpAndSettle();
      expect(asked, ['BTR-7KQ4-M9XD']);
      expect(find.text('سجل موثّق صادر من بيطار'), findsOneWidget);
      expect(find.text('L-100'), findsOneWidget);
      expect(find.text('2 ديسمبر 2026'), findsOneWidget, reason: 'the date reads as on the paper record');
    });

    testWidgets('an unknown code is not confirmed', (tester) async {
      await tester.pumpWidget(MaterialApp(home: VerifyRecordScreen(code: 'BTR-AAAA-BBBB', verify: (_) async => null)));
      await tester.pumpAndSettle();
      expect(find.textContaining('لا يوجد سجل بهذا الرمز'), findsOneWidget);
      expect(find.text('سجل موثّق صادر من بيطار'), findsNothing);
    });

    testWidgets('a malformed code is not sent', (tester) async {
      final asked = <String>[];
      await tester.pumpWidget(MaterialApp(home: VerifyRecordScreen(verify: (c) async {
        asked.add(c);
        return null;
      })));
      await tester.enterText(find.byType(TextField), '12');
      await tester.tap(find.text('تحقّق'));
      await tester.pumpAndSettle();
      expect(asked, isEmpty);
      expect(find.textContaining('أدخل الرمز كما في السجل'), findsOneWidget);
    });
  });
}
