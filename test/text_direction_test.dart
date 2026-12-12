import 'package:baytar/core/text_direction.dart';
import 'package:baytar/features/consultation/consultation_chat.dart';
import 'package:baytar/features/consultation/consultation_mode.dart';
import 'package:baytar/features/treatment_notes/treatment_note.dart';
import 'package:baytar/features/treatment_notes/treatment_note_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

// Text people write keeps its own direction on a page in the other language: the first letter decides.
void main() {
  setUpAll(() => initializeDateFormatting('ar'));

  test('the first letter decides, digits and punctuation are skipped', () {
    expect(textDirectionOf('Ear infection, mild.'), TextDirection.ltr);
    expect(textDirectionOf('التهاب في الأذن.'), TextDirection.rtl);
    expect(textDirectionOf('4 drops twice a day'), TextDirection.ltr);
    expect(textDirectionOf('٤ قطرات'), TextDirection.rtl);
    expect(textDirectionOf('(Otomax) قطرة'), TextDirection.ltr);
    expect(textDirectionOf('«قطرة» Otomax'), TextDirection.rtl);
    expect(textDirectionOf('12:30 - 7'), isNull);
    expect(textDirectionOf(''), isNull);
    expect(textDirectionOf(null), isNull);
  });

  test('isolate wraps one value so it stays whole', () {
    expect(isolate(' 7 days '), '\u20687 days\u2069');
  });

  Widget arabicPage(Widget child) => MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      );

  TextDirection? directionOf(WidgetTester tester, String text) {
    final selectable = find.widgetWithText(SelectableText, text);
    if (selectable.evaluate().isNotEmpty) return tester.widget<SelectableText>(selectable).textDirection;
    return tester.widget<Text>(find.text(text)).textDirection;
  }

  testWidgets('an English treatment note on an Arabic page reads left to right', (tester) async {
    final note = TreatmentNote.fromMap({
      'id': 'n1',
      'appointment_id': 'a1',
      'vet_name': 'Sara',
      'license_number': 'L-100',
      'care_instructions': 'Keep the ear dry. Recheck in 7 days.',
      'corrects_note_id': null,
      'issued_at': '2026-12-12T10:00:00Z',
      'medicines': [
        {'name': 'Otomax', 'dose': '4 drops', 'frequency': 'twice a day', 'duration': '7 days'},
      ],
    });
    await tester.pumpWidget(arabicPage(TreatmentNoteCard(note: note)));

    expect(directionOf(tester, 'Keep the ear dry. Recheck in 7 days.'), TextDirection.ltr);
    expect(directionOf(tester, 'Otomax'), TextDirection.ltr);
    expect(find.text('\u20684 drops\u2069 · \u2068twice a day\u2069 · لمدة \u20687 days\u2069'), findsOneWidget);
  });

  testWidgets('chat messages take the direction of what was written', (tester) async {
    ConsultationMessage msg(String id, String body) => ConsultationMessage.fromMap({
          'id': id,
          'sender_id': 'owner',
          'body': body,
          'kind': 'text',
          'created_at': '2026-12-12T10:0$id:00Z',
        });
    await tester.pumpWidget(arabicPage(SizedBox(
      height: 500,
      child: ConsultationChat(
        messages: [msg('1', 'She is eating again.'), msg('2', 'الحمد لله')],
        myId: 'vet',
        otherLabel: 'المالك',
        onSend: (_) async => true,
      ),
    )));

    expect(directionOf(tester, 'She is eating again.'), TextDirection.ltr);
    expect(directionOf(tester, 'الحمد لله'), TextDirection.rtl);
  });
}
