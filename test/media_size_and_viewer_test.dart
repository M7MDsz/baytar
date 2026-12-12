import 'package:baytar/features/cases/media_rules.dart';
import 'package:baytar/features/cases/media_viewer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Attachment sizes read sensibly, and the full-size viewer has a close button screen readers can name.
void main() {
  test('under 1 MB the size is in kilobytes, from 1 MB in megabytes', () {
    expect(mediaSizeLabel(8704), '9 ك.ب'); // 8.5 KB, which used to read «0.0 م.ب»
    expect(mediaSizeLabel(200), '1 ك.ب');
    expect(mediaSizeLabel(1024 * 1024 - 1), '1023 ك.ب');
    expect(mediaSizeLabel(1024 * 1024), '1.0 م.ب');
    expect(mediaSizeLabel(5 * 1024 * 1024 + 300 * 1024), '5.3 م.ب');
  });

  testWidgets('the viewer names the photo and its close button, and the button closes it', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showMediaDialog(context, isVideo: false, child: const SizedBox(key: Key('photo'), width: 100, height: 80)),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('صورة'), findsOneWidget);
    // A small photo still fills the dialog's width (280 at least), with no empty band beside it.
    expect(tester.getSize(find.byKey(const Key('photo'))).width, greaterThanOrEqualTo(280));
    expect(find.byTooltip('إغلاق'), findsOneWidget);
    // Screen readers read the tooltip as the button's name.
    expect(tester.getSemantics(find.byType(IconButton)), isSemantics(tooltip: 'إغلاق', isButton: true));

    await tester.tap(find.byTooltip('إغلاق'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('إغلاق'), findsNothing);
    semantics.dispose();
  });
}
