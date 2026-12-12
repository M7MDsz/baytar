import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/catalog.dart';
import '../../core/errors.dart';
import '../../core/formatting.dart';
import '../../core/navigation.dart';
import '../../core/storage.dart';
import '../../core/supabase.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';
import 'pending_vet.dart';
import 'pending_vets_screen.dart';

Map<String, String> get _decisionErrors => {
      'reason_required': l10n.admin.errorReasonRequired,
      'not_pending': l10n.admin.errorNotPending,
      'forbidden': l10n.admin.errorForbidden,
    };

/// US-32: the entered details, the license file, and Approve / Reject (with a written reason).
class VetReviewScreen extends StatefulWidget {
  const VetReviewScreen({super.key, required this.vetId});

  final String vetId;

  @override
  State<VetReviewScreen> createState() => _VetReviewScreenState();
}

class _VetReviewScreenState extends State<VetReviewScreen> {
  bool _busy = false;

  Future<void> _decide({required bool approve}) async {
    String? reason;
    if (!approve) {
      reason = await showDialog<String>(context: context, builder: (_) => const _ReasonDialog());
      if (reason == null) return;
    } else {
      final ok = await confirmDialog(
        context,
        title: l10n.admin.approveTitle,
        message: l10n.admin.approveMessage,
        confirmLabel: l10n.admin.approve,
      );
      if (!ok) return;
    }
    setState(() => _busy = true);
    try {
      await db.rpc('decide_vet', params: {'p_vet': widget.vetId, 'p_approve': approve, 'p_reason': reason});
      if (!mounted) return;
      showSnack(context, approve ? l10n.admin.approved : l10n.admin.rejected);
      context.leave('/admin/vets');
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e, _decisionErrors), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openLicense(PendingVet v) async {
    final url = await signedUrl('licenses', v.licensePath);
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(l10n.admin.reviewTitle)),
        body: AsyncView<PendingVet?>(
          load: () async => (await loadPendingVets()).where((v) => v.id == widget.vetId).firstOrNull,
          builder: (context, v, _) {
            if (v == null) return EmptyState(icon: Icons.task_alt, message: l10n.admin.noLongerPending);
            final isImage = !v.licensePath.toLowerCase().endsWith('.pdf');
            final error = Theme.of(context).colorScheme.error;
            return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
              AppCard(
                padding: const EdgeInsets.all(18),
                child: Row(children: [
                  DoctorAvatar(v.gender, radius: 32),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(v.fullName, style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 6),
                      TagChip(v.licenseNumber, icon: Icons.badge_outlined),
                    ]),
                  ),
                ]),
              ),
              InfoCard(children: [
                InfoRow(l10n.admin.name, v.fullName),
                InfoRow(l10n.admin.email, wrappableEmail(v.email)),
                InfoRow(l10n.admin.mobile, v.mobile),
                InfoRow(l10n.admin.licenseNumber, v.licenseNumber),
                InfoRow(l10n.admin.expiresOn, formatDate(v.licenseExpiry)),
                InfoRow(l10n.admin.specialties, labelList(specialtyLabels, v.specialties)),
                InfoRow(l10n.admin.animals, labelList(speciesLabels, v.animalTypes)),
                InfoRow(l10n.admin.languages, labelList(languageLabels, v.languages)),
                InfoRow(l10n.admin.bio, v.bio),
              ]),
              SectionTitle(l10n.admin.licenseFile),
              if (isImage)
                AppCard(
                  padding: const EdgeInsets.all(8),
                  child: FutureBuilder<String>(
                    future: signedUrl('licenses', v.licensePath),
                    builder: (context, snap) => snap.hasData
                        ? ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.network(snap.data!))
                        : const LinearProgressIndicator(),
                  ),
                )
              else
                FilledButton.tonalIcon(
                  style: tonalButton,
                  onPressed: () => _openLicense(v),
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: Text(l10n.admin.openPdf),
                ),
              const SizedBox(height: 24),
              BusyButton(
                busy: _busy,
                onPressed: () => _decide(approve: true),
                label: l10n.admin.approveAndVerify,
                icon: Icons.verified_rounded,
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: _busy ? null : () => _decide(approve: false),
                style: OutlinedButton.styleFrom(
                  foregroundColor: error,
                  side: BorderSide(color: error.withValues(alpha: 0.4), width: 1.2),
                ),
                child: Text(l10n.admin.reject),
              ),
            ]);
          },
        ),
      );
}

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog();

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final _reason = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(l10n.admin.rejectionReason),
        content: TextField(
          controller: _reason,
          minLines: 2,
          maxLines: 5,
          decoration: InputDecoration(hintText: l10n.admin.rejectionHint, errorText: _error),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.common.undo)),
          FilledButton(
            onPressed: () {
              if (_reason.text.trim().isEmpty) {
                setState(() => _error = _decisionErrors['reason_required']);
                return;
              }
              Navigator.pop(context, _reason.text.trim());
            },
            child: Text(l10n.admin.reject),
          ),
        ],
      );
}
