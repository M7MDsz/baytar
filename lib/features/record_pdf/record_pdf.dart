import 'dart:typed_data';

import 'package:bidi/bidi.dart' as bidi;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/catalog.dart';
import 'record_document.dart';

/// The bytes the PDF needs, loaded by the app from its assets (record_pdf_assets.dart) or by a test from disk.
class RecordPdfAssets {
  const RecordPdfAssets({required this.regular, required this.medium, required this.bold, required this.logo});

  final Uint8List regular;
  final Uint8List medium;
  final Uint8List bold;
  final Uint8List logo;
}

// The app's palette (lib/app/theme.dart), as PDF colours.
const _juniper = PdfColor.fromInt(0xFF0E2A25);
const _juniperMid = PdfColor.fromInt(0xFF1C463E);
const _juniperSoft = PdfColor.fromInt(0xFFE2F3E8);
const _accent = PdfColor.fromInt(0xFF15803D);
const _sand = PdfColor.fromInt(0xFFF4EEE2);
const _canvas = PdfColor.fromInt(0xFFF8F6F1);
const _body = PdfColor.fromInt(0xFF243531);
const _muted = PdfColor.fromInt(0xFF5B6A66);
const _line = PdfColor.fromInt(0xFFE8E3D9);
const _danger = PdfColor.fromInt(0xFFB3261E);
const _amberSoft = PdfColor.fromInt(0xFFFFF4E0);
const _amber = PdfColor.fromInt(0xFFB45309);

/// The space between words: the space of IBM Plex Sans Arabic, 0.236 em.
const _space = 0.236;

/// [text]'s lines (one per paragraph), each a list of words in the order a right-to-left line sets them, every
/// word already shaped (joined Arabic letters) and in drawing order.
///
/// The pdf package sets right-to-left text by placing each word by its ink box instead of its advance, so a word
/// ending in a letter whose tail reaches left (ر، ز، و) or in a tanween runs into the next word («غيرطبيعية»).
/// So the record shapes the words here with the same bidi algorithm the package uses, sets each word left to right on
/// its own, and lets a right-to-left Wrap space them by their advance.
List<List<String>> rtlWords(String text) => [
      for (final p in bidi.BidiString.fromLogical(text.trim()).paragraphs)
        String.fromCharCodes(p.bidiText).split(RegExp(r'\s+')).reversed.where((w) => w.isNotEmpty).toList(),
    ];

/// US-44: the consultation record as an A4 PDF, Arabic, right to left. [verifyUrl] is what the QR code opens
/// (the app's verification page); without it the QR code holds the verification code itself.
Future<Uint8List> buildRecordPdf(RecordDocument d, RecordPdfAssets assets, {String? verifyUrl, DateTime? today}) async {
  final regular = pw.Font.ttf(ByteData.sublistView(assets.regular));
  final medium = pw.Font.ttf(ByteData.sublistView(assets.medium));
  final bold = pw.Font.ttf(ByteData.sublistView(assets.bold));
  final logo = pw.MemoryImage(assets.logo);
  final r = _RecordPdf(d, regular: regular, medium: medium, bold: bold, logo: logo, verifyUrl: verifyUrl, today: today);

  final doc = pw.Document(
    title: 'سجل استشارة بيطرية ${d.caseNumber ?? ''}'.trim(),
    author: 'Baytar',
    creator: 'Baytar',
    producer: 'Baytar',
    subject: 'Veterinary consultation record ${d.recordCode}',
    theme: pw.ThemeData.withFont(base: regular, bold: bold),
  );
  doc.addPage(
    pw.MultiPage(
      pageTheme: pw.PageTheme(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(36, 30, 36, 26),
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(base: regular, bold: bold),
        buildBackground: r.background,
      ),
      header: r.header,
      footer: r.footer,
      maxPages: 8,
      build: r.body,
    ),
  );
  return doc.save();
}

class _RecordPdf {
  _RecordPdf(this.d,
      {required this.regular, required this.medium, required this.bold, required this.logo, this.verifyUrl, this.today});

  final RecordDocument d;
  final pw.Font regular;
  final pw.Font medium;
  final pw.Font bold;
  final pw.MemoryImage logo;
  final String? verifyUrl;
  final DateTime? today;

  // Western digits throughout, like the case number, the license and the weights on the same page: the Arabic
  // locale would otherwise print «٣ ديسمبر» next to «2026» and «18 دقيقة».
  final _dayMonth = DateFormat('d MMMM', 'ar')..useNativeDigits = false;
  final _time = DateFormat('h:mm a', 'ar')..useNativeDigits = false;
  final _weekday = DateFormat('EEEE', 'ar')..useNativeDigits = false;

  /// «2 ديسمبر 2026».
  String date(DateTime t) => '${_dayMonth.format(t.toLocal())} ${t.toLocal().year}';

  /// The veterinarian's name with the «د.» title a medical record uses.
  String get doctor => d.vetName.trim().startsWith('د.') ? d.vetName.trim() : 'د. ${d.vetName.trim()}';
  String time(DateTime t) => _time.format(t.toLocal());

  pw.TextStyle style(double size, {pw.Font? font, PdfColor color = _body, double? spacing, double? height}) =>
      pw.TextStyle(font: font ?? regular, fontSize: size, color: color, letterSpacing: spacing, lineSpacing: height);

  pw.Widget ltr(String text, pw.TextStyle style) =>
      pw.Text(text, style: style, textDirection: pw.TextDirection.ltr);

  /// Arabic (right-to-left) text. See [rtlWords] for why the words are set one by one.
  pw.Widget ar(String text, pw.TextStyle style) => arSpans([(text, style)]);

  /// Right-to-left text in parts with their own styles, such as a bold label followed by its value.
  pw.Widget arSpans(List<(String, pw.TextStyle)> parts) {
    final lines = <List<pw.Widget>>[[]];
    for (final (text, st) in parts) {
      for (final (i, words) in rtlWords(text).indexed) {
        if (i > 0) lines.add([]);
        lines.last.addAll([for (final w in words) pw.Text(w, style: st, textDirection: pw.TextDirection.ltr)]);
      }
    }
    final first = parts.first.$2;
    pw.Widget wrap(List<pw.Widget> words) => pw.Wrap(
          spacing: (first.fontSize ?? 9) * _space,
          runSpacing: first.lineSpacing ?? 0,
          children: words,
        );
    return pw.Directionality(
      textDirection: pw.TextDirection.rtl,
      child: lines.length == 1
          ? wrap(lines.single)
          : pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [for (final l in lines) wrap(l)]),
    );
  }

  // ------------------------------------------------------------------ page furniture

  /// A thin emerald band across the top, a juniper rule at the foot and the logo mark faintly in the middle.
  pw.Widget background(pw.Context context) => pw.FullPage(
        ignoreMargins: true,
        child: pw.Stack(children: [
          pw.Positioned(left: 0, right: 0, top: 0, child: pw.Container(height: 6, color: _accent)),
          pw.Positioned(left: 0, right: 0, top: 6, child: pw.Container(height: 2, color: _juniper)),
          pw.Center(
            child: pw.Opacity(opacity: 0.03, child: pw.Image(logo, width: 330, height: 330)),
          ),
        ]),
      );

  pw.Widget header(pw.Context context) {
    if (context.pageNumber > 1) {
      // Later pages: a slim reminder of whose record this is.
      return pw.Container(
        margin: const pw.EdgeInsets.only(bottom: 12),
        padding: const pw.EdgeInsets.only(bottom: 6),
        decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: _line))),
        child: pw.Row(children: [
          pw.Image(logo, width: 16, height: 16),
          pw.SizedBox(width: 6),
          ar('سجل استشارة بيطرية · ${d.animal.name}', style(9, font: medium, color: _juniper)),
          pw.Spacer(),
          ltr(d.caseNumber ?? d.recordCode, style(8.5, font: medium, color: _muted)),
        ]),
      );
    }
    return pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
      pw.SizedBox(height: 6),
      pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.center, children: [
        pw.Container(
          width: 46,
          height: 46,
          padding: const pw.EdgeInsets.all(5),
          decoration: pw.BoxDecoration(color: _juniperSoft, borderRadius: pw.BorderRadius.circular(12)),
          child: pw.Image(logo),
        ),
        pw.SizedBox(width: 10),
        pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          ar('بيطار', style(22, font: bold, color: _juniper)),
          ar('منصة الاستشارات البيطرية عن بُعد', style(8.5, color: _muted)),
        ]),
        pw.Spacer(),
        pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
          ar('سجل استشارة بيطرية', style(16, font: bold, color: _juniper)),
          pw.SizedBox(height: 2),
          ltr('VETERINARY CONSULTATION RECORD', style(6.5, font: medium, color: _accent, spacing: 1.6)),
        ]),
      ]),
      pw.SizedBox(height: 10),
      _metaBand(),
      pw.SizedBox(height: 10),
    ]);
  }

  pw.Widget footer(pw.Context context) => pw.Container(
        margin: const pw.EdgeInsets.only(top: 10),
        padding: const pw.EdgeInsets.only(top: 6),
        decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: _line))),
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
          pw.Row(children: [
            ar('صفحة ${context.pageNumber} من ${context.pagesCount}', style(7.5, font: medium, color: _juniper)),
            pw.SizedBox(width: 10),
            pw.Expanded(
              child: ar('أُنشئ من تطبيق بيطار يوم ${date(d.generatedAt)} · سري: يحتوي على معلومات صحية لحيوان المالك', style(7, color: _muted)),
            ),
            ltr(d.recordCode, style(7.5, font: medium, color: _muted, spacing: 0.6)),
          ]),
          pw.SizedBox(height: 2),
          ar('هذا السجل ملخّص لاستشارة عن بُعد اعتمدها الطبيب المذكور، ولا يغني عن الفحص السريري عند الحاجة.', style(6.5, color: _muted)),
        ]),
      );

  // ------------------------------------------------------------------ building blocks

  pw.Widget _metaBand() {
    final minutes = d.durationMinutes;
    final cells = <(String, String, bool)>[
      ('رقم الحالة', d.caseNumber ?? '—', true),
      ('تاريخ الاستشارة', '${_weekday.format(d.startsAt.toLocal())} ${date(d.startsAt)}', false),
      ('الوقت', minutes == null ? time(d.startsAt) : '${time(d.startsAt)} · ${minutesLabel(minutes)}', false),
      ('نوع الاستشارة', 'عن بُعد عبر بيطار', false),
      ('رمز التحقق', d.recordCode, true),
    ];
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 7, horizontal: 4),
      decoration: pw.BoxDecoration(color: _sand, borderRadius: pw.BorderRadius.circular(10)),
      child: pw.Row(children: [
        for (final (i, (label, value, latin)) in cells.indexed) ...[
          if (i > 0) pw.Container(width: 0.8, height: 26, color: _line),
          pw.Expanded(
            flex: switch (i) { 1 => 13, 4 => 12, _ => 10 },
            child: pw.Padding(
              padding: const pw.EdgeInsets.symmetric(horizontal: 8),
              child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                ar(label, style(7, color: _muted)),
                pw.SizedBox(height: 2),
                latin
                    ? ltr(value, style(9.5, font: bold, color: _juniper))
                    : ar(value, style(9, font: bold, color: _juniper)),
              ]),
            ),
          ),
        ],
      ]),
    );
  }

  pw.Widget sectionTitle(String title, {String? note, PdfColor color = _accent}) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 8, bottom: 4),
        child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.center, children: [
          pw.Container(width: 4, height: 13, decoration: pw.BoxDecoration(color: color, borderRadius: pw.BorderRadius.circular(2))),
          pw.SizedBox(width: 7),
          ar(title, style(11, font: bold, color: _juniper)),
          if (note != null) ...[
            pw.SizedBox(width: 6),
            ar(note, style(7.5, color: _muted)),
          ],
          pw.SizedBox(width: 8),
          pw.Expanded(child: pw.Container(height: 0.6, color: _line)),
        ]),
      );

  pw.Widget paragraph(String text) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 2),
        child: ar(text.trim(), style(9.8, height: 2)),
      );

  /// A labelled value inside a card: muted label above, value below.
  pw.Widget field(String label, String? value, {PdfColor color = _body, bool latin = false}) {
    if (value == null || value.trim().isEmpty) return pw.SizedBox();
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 5),
      child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.SizedBox(width: 50, child: ar(label, style(7.5, color: _muted))),
        pw.Expanded(
          child: latin
              ? ltr(value, style(9, font: medium, color: color))
              : ar(value, style(9, font: medium, color: color)),
        ),
      ]),
    );
  }

  pw.Widget card(String title, List<pw.Widget> children, {PdfColor tint = _canvas}) => pw.Container(
        padding: const pw.EdgeInsets.fromLTRB(10, 9, 10, 5),
        decoration: pw.BoxDecoration(
          color: tint,
          borderRadius: pw.BorderRadius.circular(10),
          border: pw.Border.all(color: _line, width: 0.8),
        ),
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
          ar(title, style(8, font: bold, color: _accent, spacing: 0.2)),
          pw.SizedBox(height: 6),
          ...children,
        ]),
      );

  // ------------------------------------------------------------------ the record

  List<pw.Widget> body(pw.Context context) {
    final a = d.animal;
    final description = (d.description ?? '').trim();
    final current = d.currentNotes;
    final corrected = d.correctedNotes;
    return [
      // Patient, owner and veterinarian side by side.
      pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Expanded(
          flex: 11,
          child: card('المريض', [
            ar(a.name, style(13, font: bold, color: _juniper)),
            pw.SizedBox(height: 4),
            field('النوع', [label(speciesLabels, a.species), if ((a.breed ?? '').trim().isNotEmpty) a.breed!.trim()].join(' · ')),
            field('الجنس', label(sexLabels, a.sex)),
            field('العمر', ageLabel(a, today: today)),
            field('الوزن', a.weightKg == null ? null : weightLabel(a.weightKg!)),
            // Red only for a real allergy; «لا يوجد» typed by the owner is not a warning.
            field('حساسية', a.allergies, color: hasAllergy(a.allergies) ? _danger : _body),
            field('حالات مزمنة', a.conditions),
          ]),
        ),
        pw.SizedBox(width: 8),
        pw.Expanded(
          flex: 8,
          child: card('المالك', [
            ar(d.ownerName, style(11, font: bold, color: _juniper)),
            pw.SizedBox(height: 4),
            field('الجوال', d.ownerMobile, latin: true),
          ]),
        ),
        pw.SizedBox(width: 8),
        pw.Expanded(
          flex: 10,
          child: card('الطبيب المعالج', [
            ar(doctor, style(11, font: bold, color: _juniper)),
            pw.SizedBox(height: 4),
            field('الترخيص', d.licenseNumber, latin: true),
            field('التخصص', d.specialties.isEmpty ? null : labelList(specialtyLabels, d.specialties)),
            field('الحالة', 'ترخيص موثّق في بيطار', color: _accent),
          ]),
        ),
      ]),

      if (d.referral != null) _referral(d.referral!),

      sectionTitle('سبب الاستشارة', note: 'كما وصفه المالك'),
      paragraph(description.isEmpty ? 'وصف صوتي أرفقه المالك مع الحالة.' : description),

      sectionTitle('التشخيص والملاحظات'),
      paragraph(d.findings),

      sectionTitle('خطة العلاج والتوجيهات'),
      paragraph(d.guidance),

      if ((d.ownerNotes ?? '').trim().isNotEmpty) ...[
        sectionTitle('ملاحظات الطبيب للمالك'),
        paragraph(d.ownerNotes!),
      ],

      for (final n in current) ..._prescription(n, corrects: n.correctsNoteId == null ? null : d.notes.where((x) => x.id == n.correctsNoteId).firstOrNull),
      if (corrected.isNotEmpty)
        pw.Padding(
          padding: const pw.EdgeInsets.only(top: 4),
          child: ar('وصفات سابقة صحّحها الطبيب ولم تعد سارية: ${corrected.map((n) => date(n.issuedAt)).join('، ')}.', style(7.5, color: _muted)),
        ),

      pw.SizedBox(height: 9),
      _approval(),
    ];
  }

  pw.Widget _referral(RecordReferral r) => pw.Container(
        margin: const pw.EdgeInsets.only(top: 10),
        padding: const pw.EdgeInsets.fromLTRB(12, 9, 12, 9),
        decoration: pw.BoxDecoration(
          color: _amberSoft,
          borderRadius: pw.BorderRadius.circular(10),
          border: pw.Border.all(color: _amber, width: 0.8),
        ),
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
          pw.Row(children: [
            ar('إحالة إلى عيادة بيطرية للفحص الحضوري', style(10.5, font: bold, color: _amber)),
            pw.Spacer(),
            ar('بتاريخ ${date(r.createdAt)}', style(7.5, color: _amber)),
          ]),
          pw.SizedBox(height: 5),
          arSpans([('السبب: ', style(9.5, font: bold, color: _body)), (r.reason.trim(), style(9.5))]),
          pw.SizedBox(height: 3),
          arSpans([('تعليمات للعيادة والمالك: ', style(9.5, font: bold, color: _body)), (r.instructions.trim(), style(9.5))]),
        ]),
      );

  List<pw.Widget> _prescription(RecordNote n, {RecordNote? corrects}) {
    const flex = [2, 9, 6, 7, 5];
    pw.Widget cell(int i, String text, {bool head = false, bool latin = false}) => pw.Expanded(
          flex: flex[i],
          child: pw.Padding(
            padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 5),
            child: latin
                ? ltr(text, style(head ? 8 : 9, font: head ? bold : medium, color: head ? PdfColors.white : _body))
                : ar(text, style(head ? 8 : 9, font: head ? bold : medium, color: head ? PdfColors.white : _body)),
          ),
        );
    return [
      sectionTitle('الوصفة العلاجية', note: 'صدرت ${date(n.issuedAt)}${corrects == null ? '' : ' · تصحيح لوصفة ${date(corrects.issuedAt)}'}'),
      if (n.medicines.isNotEmpty)
        pw.Container(
          decoration: pw.BoxDecoration(
            borderRadius: pw.BorderRadius.circular(8),
            border: pw.Border.all(color: _line, width: 0.8),
          ),
          child: pw.Column(children: [
            pw.Container(
              decoration: const pw.BoxDecoration(
                color: _juniperMid,
                borderRadius: pw.BorderRadius.vertical(top: pw.Radius.circular(7)),
              ),
              child: pw.Row(children: [
                cell(0, '#', head: true),
                cell(1, 'الدواء', head: true),
                cell(2, 'الجرعة', head: true),
                cell(3, 'عدد المرات', head: true),
                cell(4, 'المدة', head: true),
              ]),
            ),
            for (final (i, m) in n.medicines.indexed)
              pw.Container(
                color: i.isOdd ? _canvas : PdfColors.white,
                child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                  cell(0, '${i + 1}', latin: true),
                  cell(1, m.name),
                  cell(2, m.dose),
                  cell(3, m.frequency),
                  cell(4, m.duration),
                ]),
              ),
          ]),
        ),
      if ((n.careInstructions ?? '').trim().isNotEmpty)
        pw.Padding(
          padding: const pw.EdgeInsets.only(top: 6),
          child: arSpans([('تعليمات العناية: ', style(9.5, font: bold)), (n.careInstructions!.trim(), style(9.5))]),
        ),
    ];
  }

  /// The veterinarian's electronic approval with a round stamp, and the verification QR code.
  pw.Widget _approval() {
    final qrData = verifyUrl ?? d.recordCode;
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: pw.BoxDecoration(
        color: _juniperSoft,
        borderRadius: pw.BorderRadius.circular(12),
        border: pw.Border.all(color: _accent, width: 0.8),
      ),
      child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.center, children: [
        pw.Expanded(
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            ar('اعتماد الطبيب', style(8, font: bold, color: _accent)),
            pw.SizedBox(height: 4),
            ar(doctor, style(13, font: bold, color: _juniper)),
            pw.Row(children: [
              ar('ترخيص مزاولة رقم', style(8.5, color: _muted)),
              pw.SizedBox(width: 8.5 * _space),
              ltr(d.licenseNumber, style(8.5, font: medium, color: _juniper)),
            ]),
            pw.SizedBox(height: 4),
            ar('اعتُمد إلكترونياً يوم ${date(d.approvedAt)}، ${time(d.approvedAt)}', style(8.5)),
          ]),
        ),
        pw.SizedBox(width: 10),
        _stamp(),
        pw.SizedBox(width: 14),
        pw.Container(width: 0.8, height: 62, color: _accent),
        pw.SizedBox(width: 14),
        pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.center, children: [
          pw.Container(
            padding: const pw.EdgeInsets.all(4),
            decoration: pw.BoxDecoration(color: PdfColors.white, borderRadius: pw.BorderRadius.circular(6)),
            child: pw.BarcodeWidget(barcode: pw.Barcode.qrCode(), data: qrData, width: 58, height: 58, color: _juniper),
          ),
        ]),
        pw.SizedBox(width: 8),
        pw.SizedBox(
          width: 92,
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            ar('تحقّق من صحة السجل', style(8.5, font: bold, color: _juniper)),
            pw.SizedBox(height: 3),
            ltr(d.recordCode, style(10, font: bold, color: _accent, spacing: 0.8)),
            pw.SizedBox(height: 3),
            ar('امسح الرمز، أو أدخله في بيطار من «التحقق من سجل».', style(7, color: _muted)),
          ]),
        ),
      ]),
    );
  }

  /// A round "approved" stamp, slightly turned, as on a paper record.
  pw.Widget _stamp() => pw.Transform.rotate(
        angle: 0.16,
        child: pw.Container(
          width: 62,
          height: 62,
          decoration: pw.BoxDecoration(
            shape: pw.BoxShape.circle,
            border: pw.Border.all(color: _accent, width: 1.6),
          ),
          child: pw.Container(
            margin: const pw.EdgeInsets.all(3),
            decoration: pw.BoxDecoration(
              shape: pw.BoxShape.circle,
              border: pw.Border.all(color: _accent, width: 0.6),
            ),
            child: pw.Column(mainAxisAlignment: pw.MainAxisAlignment.center, children: [
              ar('بيطار', style(10, font: bold, color: _accent)),
              ar('معتمد', style(8, font: medium, color: _accent)),
              ltr(DateFormat('yyyy/MM/dd').format(d.approvedAt.toLocal()), style(6, font: medium, color: _accent)),
            ]),
          ),
        ),
      );
}
