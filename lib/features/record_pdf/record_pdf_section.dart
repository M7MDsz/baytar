import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../app/theme.dart';
import '../../core/errors.dart';
import '../../core/widgets.dart';
import 'record_document.dart';
import 'record_pdf.dart';
import 'record_pdf_assets.dart';
import 'record_pdf_repository.dart';

/// The page the QR code on a PDF opens: on the web, this app's own address; elsewhere null (the QR code then holds
/// the code, which «التحقق من سجل» accepts).
String? recordVerifyUrl(String code) => kIsWeb ? Uri.base.replace(fragment: '/verify/$code').toString() : null;

/// US-44 on the owner's outcome (US-16) and consultation record (US-23): download the consultation as a PDF to show
/// an in-person clinic. Only once the outcome is approved; the server refuses otherwise and the section stays hidden.
class RecordPdfSection extends StatefulWidget {
  const RecordPdfSection({super.key, required this.appointmentId, this.approved, this.load, this.share});

  final String appointmentId;

  /// For tests; the repository and the system share sheet (a download on the web) by default. The section shows
  /// nothing until [approved] says the outcome is approved.
  final Future<bool> Function()? approved;
  final Future<RecordDocument> Function()? load;
  final Future<void> Function(Uint8List bytes, String fileName)? share;

  @override
  State<RecordPdfSection> createState() => _RecordPdfSectionState();
}

class _RecordPdfSectionState extends State<RecordPdfSection> {
  late final Future<bool> _approved = widget.approved?.call() ?? RecordPdfRepository().approved(widget.appointmentId);
  bool _busy = false;
  String? _code;

  Future<void> _download() async {
    setState(() => _busy = true);
    try {
      final d = await (widget.load?.call() ?? RecordPdfRepository().document(widget.appointmentId));
      final bytes = await buildRecordPdf(d, await loadRecordPdfAssets(), verifyUrl: recordVerifyUrl(d.recordCode));
      final share = widget.share ?? (b, name) => Printing.sharePdf(bytes: b, filename: name);
      await share(bytes, d.fileName);
      if (!mounted) return;
      setState(() => _code = d.recordCode);
      showSnack(context, 'جُهّز السجل: ${d.fileName}');
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e, recordPdfErrors), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<bool>(
        future: _approved,
        builder: (context, snap) => snap.data == true ? _card(context) : const SizedBox.shrink(),
      );

  Widget _card(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SectionCard(
      title: 'سجل الاستشارة PDF',
      icon: Icons.picture_as_pdf_outlined,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const _PaperThumb(),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              'نسخة رسمية من هذه الاستشارة لعرضها على عيادة بيطرية: بيانات الحيوان، التشخيص، الوصفة، الإحالة، واعتماد الطبيب '
              'برقم ترخيصه، مع رمز تتحقق به العيادة من صحة السجل.',
              style: text.bodyMedium!.copyWith(color: Palette.muted, height: 1.5),
            ),
          ),
        ]),
        const SizedBox(height: 14),
        BusyButton(busy: _busy, onPressed: _download, icon: Icons.download_rounded, label: 'تنزيل السجل PDF'),
        if (_code != null) ...[
          const SizedBox(height: 10),
          // Selectable text is not read out by screen readers, so the row carries the code as its label.
          Semantics(
            container: true,
            label: 'رمز التحقق: $_code',
            child: ExcludeSemantics(
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('رمز التحقق: ', style: text.bodySmall),
                SelectableText(_code!, style: text.labelLarge!.copyWith(color: Palette.accent, letterSpacing: 0.6)),
              ]),
            ),
          ),
        ],
      ]),
    );
  }
}

/// A small drawing of the record's first page, so the owner knows what the button gives.
class _PaperThumb extends StatelessWidget {
  const _PaperThumb();

  @override
  Widget build(BuildContext context) {
    Widget bar(double w, {Color color = Palette.line, double h = 4}) => Container(
          width: w,
          height: h,
          margin: const EdgeInsets.only(top: 4),
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
        );
    return Container(
      width: 58,
      height: 76,
      padding: const EdgeInsets.fromLTRB(7, 0, 7, 6),
      decoration: BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Palette.line),
        boxShadow: softShadow,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(height: 4, color: Palette.accent),
        const SizedBox(height: 5),
        Row(children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: Palette.juniperSoft, borderRadius: BorderRadius.circular(3)),
            child: const Icon(Icons.pets, size: 8, color: Palette.juniper),
          ),
          const Spacer(),
          bar(18, color: Palette.juniper, h: 3),
        ]),
        bar(44, color: Palette.sand, h: 7),
        bar(40),
        bar(30),
        bar(36),
        const Spacer(),
        Container(
          height: 10,
          decoration: BoxDecoration(color: Palette.juniperSoft, borderRadius: BorderRadius.circular(2)),
        ),
      ]),
    );
  }
}
