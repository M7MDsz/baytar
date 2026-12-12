import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../app/theme.dart';
import '../../core/catalog.dart';
import '../../core/errors.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';
import 'record_pdf_repository.dart';

// As on the record itself: «2 ديسمبر 2026» and «5:42 م», not «٢ ديسمبر ٢٠٢٦». In English "December 2, 2026", "5:42 PM".
final _arDate = DateFormat('d MMMM y', 'ar')..useNativeDigits = false;
final _arTime = DateFormat('h:mm a', 'ar')..useNativeDigits = false;
final _enDate = DateFormat('MMMM d, y', 'en');
final _enTime = DateFormat('h:mm a', 'en');

DateFormat get _date => l10n.isEnglish ? _enDate : _arDate;
DateFormat get _time => l10n.isEnglish ? _enTime : _arTime;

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
      setState(() => _error = l10n.records.badCode);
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
      appBar: AppBar(title: Text(l10n.records.verifyTitle)),
      body: ListView(padding: pagePadding(context), children: [
        AppCard(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(l10n.records.verifyIntro, style: text.bodyMedium!.copyWith(color: Palette.muted)),
            const SizedBox(height: 12),
            TextField(
              controller: _code,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.center,
              textCapitalization: TextCapitalization.characters,
              style: text.titleMedium!.copyWith(letterSpacing: 2),
              decoration: InputDecoration(labelText: l10n.records.codeField, hintText: 'BTR-XXXX-XXXX'),
              onSubmitted: (_) => _check(),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              NoticeBanner(_error!, tone: Tone.danger, icon: Icons.error_outline),
            ],
            const SizedBox(height: 14),
            BusyButton(busy: _busy, onPressed: _check, icon: Icons.verified_outlined, label: l10n.records.verify),
          ]),
        ),
        if (_checked && r == null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: NoticeBanner(
              l10n.records.noRecord,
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
                  child: Text(l10n.records.verified,
                      style: text.titleMedium!.copyWith(color: Palette.success, fontWeight: FontWeight.w700)),
                ),
              ]),
              const SizedBox(height: 12),
              InfoRow(l10n.records.caseNumber, r.caseNumber ?? '—'),
              InfoRow(l10n.records.consultationDate, _date.format(r.consultationDate.toLocal())),
              InfoRow(l10n.records.species, label(speciesLabels, r.species)),
              InfoRow(l10n.records.vet, r.vetName),
              InfoRow(l10n.records.licenseNumber, r.licenseNumber),
              InfoRow(
                l10n.records.approvedBy,
                l10n.records.dateAndTime(_date.format(r.approvedAt.toLocal()), _time.format(r.approvedAt.toLocal())),
              ),
              const SizedBox(height: 8),
              Text(l10n.records.matchCheck, style: text.bodySmall),
            ]),
          ),
        ],
      ]),
    );
  }
}
