import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../app/theme.dart';
import '../../core/catalog.dart';
import '../../core/errors.dart';
import '../../core/widgets.dart';
import 'record_pdf_repository.dart';

// As on the record itself: «2 ديسمبر 2026» and «5:42 م», not «٢ ديسمبر ٢٠٢٦».
final _date = DateFormat('d MMMM y', 'ar')..useNativeDigits = false;
final _time = DateFormat('h:mm a', 'ar')..useNativeDigits = false;

/// US-44: anyone holding a Baytar consultation record (a clinic, say) checks its code here, signed in or not. The
/// answer confirms the record and who approved it when; it shows no medical details and no names of owner or animal.
class VerifyRecordScreen extends StatefulWidget {
  const VerifyRecordScreen({super.key, this.code, this.verify});

  /// From the QR code's link.
  final String? code;

  /// For tests; the repository by default.
  final Future<VerifiedRecord?> Function(String code)? verify;

  @override
  State<VerifyRecordScreen> createState() => _VerifyRecordScreenState();
}

class _VerifyRecordScreenState extends State<VerifyRecordScreen> {
  late final _code = TextEditingController(text: widget.code == null ? '' : normalizeRecordCode(widget.code!));
  bool _busy = false;
  bool _checked = false;
  VerifiedRecord? _record;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.code != null) WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  Future<void> _check() async {
    final code = normalizeRecordCode(_code.text);
    if (!looksLikeRecordCode(code)) {
      setState(() => _error = 'أدخل الرمز كما في السجل، مثل BTR-7KQ4-M9XD.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _code.text = code;
    });
    try {
      final record = await (widget.verify ?? RecordPdfRepository().verify)(code);
      if (mounted) {
        setState(() {
          _record = record;
          _checked = true;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final r = _record;
    return Scaffold(
      appBar: AppBar(title: const Text('التحقق من سجل')),
      body: ListView(padding: pagePadding(context), children: [
        AppCard(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('أدخل رمز التحقق المطبوع أسفل سجل الاستشارة.', style: text.bodyMedium!.copyWith(color: Palette.muted)),
            const SizedBox(height: 12),
            TextField(
              controller: _code,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.center,
              textCapitalization: TextCapitalization.characters,
              style: text.titleMedium!.copyWith(letterSpacing: 2),
              decoration: const InputDecoration(labelText: 'رمز التحقق', hintText: 'BTR-XXXX-XXXX'),
              onSubmitted: (_) => _check(),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              NoticeBanner(_error!, tone: Tone.danger, icon: Icons.error_outline),
            ],
            const SizedBox(height: 14),
            BusyButton(busy: _busy, onPressed: _check, icon: Icons.verified_outlined, label: 'تحقّق'),
          ]),
        ),
        if (_checked && r == null)
          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: NoticeBanner(
              'لا يوجد سجل بهذا الرمز في بيطار. تأكد من الرمز، أو اطلب من المالك سجلاً جديداً.',
              tone: Tone.danger,
              icon: Icons.gpp_bad_outlined,
            ),
          ),
        if (r != null) ...[
          const SizedBox(height: 12),
          AppCard(
            color: Palette.successSoft,
            padding: const EdgeInsets.all(18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                const Icon(Icons.verified_rounded, color: Palette.success, size: 30),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('سجل موثّق صادر من بيطار',
                      style: text.titleMedium!.copyWith(color: Palette.success, fontWeight: FontWeight.w700)),
                ),
              ]),
              const SizedBox(height: 12),
              InfoRow('رقم الحالة', r.caseNumber ?? '—'),
              InfoRow('تاريخ الاستشارة', _date.format(r.consultationDate.toLocal())),
              InfoRow('نوع الحيوان', label(speciesLabels, r.species)),
              InfoRow('الطبيب', r.vetName),
              InfoRow('رقم الترخيص', r.licenseNumber),
              InfoRow('اعتمده الطبيب', '${_date.format(r.approvedAt.toLocal())}، ${_time.format(r.approvedAt.toLocal())}'),
              const SizedBox(height: 8),
              Text('تأكد أن هذه البيانات تطابق السجل الذي بين يديك.', style: text.bodySmall),
            ]),
          ),
        ],
      ]),
    );
  }
}
