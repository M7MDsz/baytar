import 'package:flutter/material.dart';

import '../../app/consultation_sections.dart';
import '../../core/formatting.dart';
import '../../core/supabase.dart';
import '../../core/widgets.dart';
import 'outcome.dart';
import 'outcomes_repository.dart';
import 'referral_card.dart';

/// US-16: read-only consultation outcome for the owner, followed by the sections other parts add (treatment
/// notes, rating; see ConsultationSection).
class OutcomeViewScreen extends StatelessWidget {
  const OutcomeViewScreen({super.key, required this.appointmentId});

  final String appointmentId;

  /// The outcome and the case's referrals; without an outcome, who missed the consultation if one side did (US-43).
  Future<(Outcome?, List<Referral>, String?)> _load() async {
    final repo = OutcomesRepository();
    final outcome = await repo.forAppointment(appointmentId);
    if (outcome == null) {
      final a = await db.from('appointments').select('status, no_show_by').eq('id', appointmentId).maybeSingle();
      return (null, <Referral>[], a?['status'] == 'missed' ? (a?['no_show_by'] as String? ?? 'owner') : null);
    }
    return (outcome, await repo.referralsForCase(outcome.caseId), null);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('نتيجة الاستشارة')),
        body: AsyncView<(Outcome?, List<Referral>, String?)>(
          load: _load,
          builder: (context, data, _) {
            final (o, referrals, missedBy) = data;
            if (o == null && missedBy != null) {
              return EmptyState(
                icon: Icons.event_busy_outlined,
                message: missedBy == 'vet'
                    ? 'لم ينضم الطبيب إلى هذه الاستشارة، فلا نتيجة لها.\nيمكنك حجز موعد جديد من «مواعيدي».'
                    : 'أُغلقت هذه الاستشارة لأنك لم تنضم إليها، فلا نتيجة لها.\nيمكنك حجز موعد جديد من «مواعيدي».',
              );
            }
            if (o == null) {
              // A section (a treatment note) can arrive before the outcome is approved: show it under the message.
              return ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
                const SizedBox(height: 80),
                const EmptyState(
                  icon: Icons.hourglass_empty,
                  message: 'لم يحفظ الطبيب نتيجة هذه الاستشارة بعد.\nستصلك النتيجة هنا عند اعتمادها.',
                ),
                ...consultationSectionWidgets(context, appointmentId),
              ]);
            }
            final text = Theme.of(context).textTheme;
            return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
              InfoCard(children: [
                InfoRow('الحيوان', o.animalName),
                InfoRow('رقم الحالة', o.caseNumber),
                InfoRow('تاريخ الاستشارة', formatDay(o.consultationDate)),
                InfoRow('الطبيب', o.vetName),
              ]),
              SectionCard(
                title: 'التشخيص والملاحظات',
                icon: Icons.medical_information_outlined,
                child: SelectableText(o.findings, style: text.bodyLarge),
              ),
              SectionCard(
                title: 'توجيهات الطبيب',
                icon: Icons.checklist_rounded,
                child: SelectableText(o.guidance, style: text.bodyLarge),
              ),
              if ((o.ownerNotes ?? '').isNotEmpty)
                SectionCard(
                  title: 'ملاحظات لك',
                  icon: Icons.sticky_note_2_outlined,
                  child: SelectableText(o.ownerNotes!, style: text.bodyLarge),
                ),
              for (final r in referrals) ReferralCard(referral: r),
              ...consultationSectionWidgets(context, appointmentId),
            ]);
          },
        ),
      );
}
