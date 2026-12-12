import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/formatting.dart';
import '../../core/supabase.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';
import '../cases/case_record.dart';
import '../cases/cases_repository.dart';
import '../outcomes/outcome.dart';
import '../outcomes/outcomes_repository.dart';
import '../outcomes/referral_card.dart';
import '../voice/voice_note.dart';
import '../voice/voice_player.dart';
import 'info_request.dart';
import 'info_request_card.dart';
import 'media_gallery.dart';

/// Owner's view of a sent case (US-07), with the veterinarian's information requests (US-18)
/// and in-person referral instructions (US-21).
class OwnerCaseScreen extends StatefulWidget {
  const OwnerCaseScreen({super.key, required this.caseId});

  final String caseId;

  @override
  State<OwnerCaseScreen> createState() => _OwnerCaseScreenState();
}

class _OwnerCaseScreenState extends State<OwnerCaseScreen> {
  Key _key = UniqueKey();

  Future<(CaseRecord, List<InfoRequest>, List<Referral>)> _load() async {
    final c = await CasesRepository().byId(widget.caseId);
    final requests = await db.from('info_requests').select().eq('case_id', widget.caseId).order('created_at');
    final referrals = await OutcomesRepository().referralsForCase(widget.caseId);
    return (c, requests.map(InfoRequest.fromMap).toList(), referrals);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(l10n.caseReview.caseDetails)),
        body: AsyncView<(CaseRecord, List<InfoRequest>, List<Referral>)>(
          key: _key,
          load: _load,
          builder: (context, data, _) {
            final (c, requests, referrals) = data;
            return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
              AppCard(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Align(alignment: AlignmentDirectional.centerStart, child: SpeciesAvatar(c.animalSpecies, radius: 30)),
                  const SizedBox(height: 4),
                  InfoRow(l10n.caseReview.caseNumber, c.caseNumber),
                  InfoRow(l10n.caseReview.animal, c.animalName),
                  InfoRow(l10n.caseReview.sentAt, c.submittedAt == null ? null : formatDayTime(c.submittedAt!)),
                ]),
              ),
              for (final r in referrals) ReferralCard(referral: r),
              for (final r in requests)
                InfoRequestCard(
                  request: r,
                  action: r.isOpen
                      ? Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                            onPressed: () async {
                              await context.push('/requests/${r.id}');
                              setState(() => _key = UniqueKey());
                            },
                            icon: const Icon(Icons.reply_rounded),
                            label: Text(l10n.caseReview.reply),
                          ),
                        )
                      : null,
                ),
              SectionTitle(l10n.caseReview.description),
              AppCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(
                    (c.description ?? '').isEmpty ? l10n.caseReview.noWrittenDescription : c.description!,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  if (c.voicePath != null) ...[const SizedBox(height: 12), VoicePlayer(note: VoiceNote.remote(c.voicePath!))],
                ]),
              ),
              SectionTitle(l10n.caseReview.attachments),
              AppCard(child: MediaGallery(items: c.media)),
            ]);
          },
        ),
      );
}
