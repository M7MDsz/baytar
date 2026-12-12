import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors.dart';
import '../../core/supabase.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';
import '../vet_appointments/vet_appointments_screen.dart';

Map<String, String> get _outcomeErrors => {
      'not_responsible_vet': l10n.outcomes.errorNotResponsibleVet,
      'consultation_not_started': l10n.outcomes.errorNotStarted,
      'consultation_not_ended': l10n.outcomes.errorNotEnded,
      'findings_and_guidance_required': l10n.outcomes.errorFindingsAndGuidance,
      'already_approved': l10n.outcomes.errorAlreadyApproved,
    };

/// US-20: the veterinarian writes findings and guidance, saves a draft, then approves the final outcome.
class OutcomeFormScreen extends StatefulWidget {
  const OutcomeFormScreen({super.key, required this.appointmentId});

  final String appointmentId;

  @override
  State<OutcomeFormScreen> createState() => _OutcomeFormScreenState();
}

class _OutcomeFormScreenState extends State<OutcomeFormScreen> {
  final _form = GlobalKey<FormState>();
  final _findings = TextEditingController();
  final _guidance = TextEditingController();
  final _notes = TextEditingController();
  bool _loading = true;
  bool _approved = false;
  bool _busy = false;
  bool _final = false;
  String? _caseId;
  Object? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Reads the saved outcome. If the read fails the form stays hidden behind an error with retry, so an
  /// empty form can never be saved over an existing draft or shown as editable over an approved outcome.
  Future<void> _load() async {
    try {
      final row = await db.from('consultation_outcomes').select().eq('appointment_id', widget.appointmentId).maybeSingle();
      final appointment = await db.from('appointments').select('case_id').eq('id', widget.appointmentId).maybeSingle();
      _caseId = appointment?['case_id'] as String?;
      if (row != null) {
        _findings.text = row['findings'] as String;
        _guidance.text = row['guidance'] as String;
        _notes.text = (row['owner_notes'] as String?) ?? '';
        _approved = row['status'] == 'approved';
      }
    } catch (e) {
      _loadError = e;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _retry() {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    _load();
  }

  Future<void> _save({required bool approve}) async {
    _final = approve;
    if (!_form.currentState!.validate()) return;
    if (approve) {
      final ok = await confirmDialog(
        context,
        title: l10n.outcomes.approveOutcome,
        message: l10n.outcomes.approveMessage,
        confirmLabel: l10n.outcomes.approve,
      );
      if (!ok) return;
    }
    setState(() => _busy = true);
    try {
      await db.rpc('save_outcome', params: {
        'p_appointment': widget.appointmentId,
        'p_findings': _findings.text,
        'p_guidance': _guidance.text,
        'p_owner_notes': _notes.text,
        'p_approve': approve,
      });
      if (!mounted) return;
      showSnack(context, approve ? l10n.outcomes.approved : l10n.outcomes.draftSaved);
      // The approved outcome belongs to the case: open its page, freshly loaded. Its back button leads to the
      // appointments, where the Past tab keeps the case one tap away.
      if (approve) context.go(_caseId == null ? '/vet/appointments' : vetCasePath(_caseId!));
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e, _outcomeErrors), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _requiredOnFinal(String? v, String field) =>
      _final && (v ?? '').trim().isEmpty ? l10n.common.enterField(field) : null;

  @override
  void dispose() {
    for (final c in [_findings, _guidance, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    if (_loadError != null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.outcomes.formTitle)),
        body: EmptyState(
          icon: Icons.cloud_off_rounded,
          message: friendlyError(_loadError!),
          action: OutlinedButton(onPressed: _retry, child: Text(l10n.common.retry)),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.outcomes.formTitle)),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
          if (_approved)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: NoticeBanner(l10n.outcomes.approvedNotice, icon: Icons.lock_outline_rounded, tone: Tone.success),
            ),
          AppCard(
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              TextFormField(
                controller: _findings,
                readOnly: _approved,
                minLines: 4,
                maxLines: 12,
                decoration: InputDecoration(labelText: requiredLabel(l10n.outcomes.findingsField)),
                validator: (v) => _requiredOnFinal(v, l10n.outcomes.findingsShort),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _guidance,
                readOnly: _approved,
                minLines: 3,
                maxLines: 10,
                decoration: InputDecoration(labelText: requiredLabel(l10n.outcomes.guidanceField)),
                validator: (v) => _requiredOnFinal(v, l10n.outcomes.guidanceShort),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _notes,
                readOnly: _approved,
                minLines: 2,
                maxLines: 6,
                decoration: InputDecoration(labelText: l10n.outcomes.extraNotesField),
              ),
            ]),
          ),
          const SizedBox(height: 20),
          if (!_approved) ...[
            BusyButton(
              busy: _busy,
              onPressed: () => _save(approve: true),
              label: l10n.outcomes.approveOutcome,
              icon: Icons.verified_rounded,
            ),
            const SizedBox(height: 8),
            FilledButton.tonal(
              style: tonalButton,
              onPressed: _busy ? null : () => _save(approve: false),
              child: Text(l10n.outcomes.saveDraft),
            ),
          ],
        ]),
      ),
    );
  }
}
