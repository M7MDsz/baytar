import 'package:flutter/material.dart';

import '../../core/errors.dart';
import '../../core/navigation.dart';
import '../../core/supabase.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';

/// US-21: refer the case for in-person care with a reason and instructions for the owner.
class ReferralScreen extends StatefulWidget {
  const ReferralScreen({super.key, required this.caseId});

  final String caseId;

  @override
  State<ReferralScreen> createState() => _ReferralScreenState();
}

class _ReferralScreenState extends State<ReferralScreen> {
  final _form = GlobalKey<FormState>();
  final _reason = TextEditingController();
  final _instructions = TextEditingController();
  bool _busy = false;

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await db.rpc('create_referral', params: {
        'p_case': widget.caseId,
        'p_reason': _reason.text,
        'p_instructions': _instructions.text,
      });
      if (!mounted) return;
      showSnack(context, l10n.vetCases.referralSaved);
      context.leave('/vet/schedule', true);
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _reason.dispose();
    _instructions.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(l10n.vetCases.referralTitle)),
        body: Form(
          key: _form,
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
            AppCard(
              padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: IconTile(Icons.local_hospital_outlined, tone: Tone.accent, size: 48),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _reason,
                  minLines: 2,
                  maxLines: 5,
                  decoration: InputDecoration(labelText: requiredLabel(l10n.vetCases.referralReason)),
                  validator: (v) => (v ?? '').trim().isEmpty ? l10n.vetCases.enterReferralReason : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _instructions,
                  minLines: 3,
                  maxLines: 8,
                  decoration: InputDecoration(labelText: requiredLabel(l10n.vetCases.ownerInstructions)),
                  validator: (v) => (v ?? '').trim().isEmpty ? l10n.vetCases.enterInstructions : null,
                ),
              ]),
            ),
            const SizedBox(height: 20),
            BusyButton(busy: _busy, onPressed: _save, label: l10n.vetCases.saveReferral),
          ]),
        ),
      );
}
