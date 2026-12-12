import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors.dart';
import '../../core/formatting.dart';
import '../../core/session.dart';
import '../../core/supabase.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';
import '../animals/animal.dart';
import '../case_review/info_request.dart';
import '../case_review/info_request_card.dart';
import '../case_review/media_gallery.dart';
import '../case_summary/summary_card.dart';
import '../case_summary/summary_review_panel.dart';
import '../cases/case_record.dart';
import '../consultation/join_window.dart';
import '../no_show/no_show_widgets.dart';
import '../outcomes/outcome.dart';
import '../outcomes/referral_card.dart';
import '../treatment_notes/treatment_notes_section.dart';
import '../vet_appointments/vet_appointments_screen.dart';
import '../vet_consultation/vet_consultation_screen.dart';

class _VetCase {
  _VetCase(this.record, this.animal, this.requests, this.referrals, this.appointment);

  final CaseRecord record;
  final Animal animal;
  final List<InfoRequest> requests;
  final List<Referral> referrals;
  final Map<String, dynamic>? appointment;
}

/// US-17: an assigned case with the animal, the owner's text or voice description and every attachment, and
/// (US-25, US-27, US-28) the AI summary of that description (US-24) to compare, accept or disregard.
/// From here the veterinarian can request information (US-18) or refer the case (US-21), and after the consultation
/// issue treatment notes (US-37).
class VetCaseScreen extends StatefulWidget {
  const VetCaseScreen({super.key, required this.caseId});

  final String caseId;

  @override
  State<VetCaseScreen> createState() => _VetCaseScreenState();
}

class _VetCaseScreenState extends State<VetCaseScreen> {
  Key _key = UniqueKey();

  void _refresh() => setState(() => _key = UniqueKey());

  /// Null when the case is not assigned to this veterinarian (row level security returns nothing).
  Future<_VetCase?> _load() async {
    final row = await db.from('cases').select('*, case_media(*)').eq('id', widget.caseId).maybeSingle();
    if (row == null) return null;
    final record = CaseRecord.fromMap(row);
    final animal = Animal.fromMap(await db.from('animals').select().eq('id', record.animalId).single());
    final requests = await db.from('info_requests').select().eq('case_id', widget.caseId).order('created_at');
    final referrals = await db.from('referrals').select().eq('case_id', widget.caseId).order('created_at');
    final appointment = await db
        .from('appointments')
        .select('id, starts_at, status, started_at, vet_joined_at, owner_joined_at, ended_at, no_show_by, follow_up_of')
        .eq('case_id', widget.caseId)
        .eq('vet_id', currentUserId!)
        .neq('status', 'cancelled')
        .order('starts_at', ascending: false)
        .limit(1)
        .maybeSingle();
    return _VetCase(
      record,
      animal,
      requests.map(InfoRequest.fromMap).toList(),
      referrals.map(Referral.fromMap).toList(),
      appointment,
    );
  }

  Future<void> _requestInfo() async {
    final sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _RequestInfoSheet(caseId: widget.caseId),
    );
    if (sent == true) _refresh();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(l10n.vetCases.title),
          // Opened as the first page (after approving an outcome, or from a link) there is nothing to pop.
          leading: context.canPop() ? null : BackButton(onPressed: () => context.go('/vet/appointments')),
        ),
        body: AsyncView<_VetCase?>(
          key: _key,
          load: _load,
          builder: (context, data, _) {
            if (data == null) {
              return ListView(children: [
                const SizedBox(height: 100),
                EmptyState(icon: Icons.lock_outline, message: l10n.vetCases.notAssigned),
              ]);
            }
            final c = data.record, a = data.animal, appt = data.appointment;
            final startsAt = appt == null ? null : parseTs(appt['starts_at']);
            final text = Theme.of(context).textTheme;
            return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
              AppCard(
                padding: const EdgeInsets.all(18),
                child: Row(children: [
                  SpeciesAvatar(a.species, radius: 32),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${a.name} · ${a.speciesLabel}', style: text.titleLarge),
                      if (c.caseNumber != null) ...[const SizedBox(height: 6), TagChip(c.caseNumber!, icon: Icons.tag_rounded)],
                    ]),
                  ),
                ]),
              ),
              InfoCard(children: [
                InfoRow(l10n.vetCases.breed, a.breed),
                InfoRow(l10n.vetCases.sex, a.sexLabel),
                InfoRow(l10n.vetCases.age, a.ageLabel),
                InfoRow(l10n.vetCases.weight, a.weightKg == null ? null : l10n.vetCases.weightKg(a.weightKg!)),
                InfoRow(l10n.vetCases.knownConditions, a.conditions),
                InfoRow(l10n.vetCases.allergies, a.allergies),
                if (startsAt != null) InfoRow(l10n.vetCases.appointment, formatDayTime(startsAt)),
              ]),
              SummaryReviewPanel(
                caseId: c.id,
                description: c.description,
                voicePath: c.voicePath,
                summaryBuilder: (content, status) => SummaryCard(content: content, status: status),
              ),
              SectionTitle(l10n.vetCases.attachments),
              AppCard(child: MediaGallery(items: c.media)),
              for (final r in data.referrals) ReferralCard(referral: r),
              if (data.requests.isNotEmpty) SectionTitle(l10n.vetCases.infoRequests),
              for (final r in data.requests) InfoRequestCard(request: r),
              const SizedBox(height: 20),
              if (appt != null && startsAt != null && appt['status'] == 'booked' && canJoinNow(
                      startsAt,
                      UserRole.vet,
                      joinedAt: parseTsOrNull(appt['vet_joined_at']),
                      endedAt: parseTsOrNull(appt['ended_at']),
                    )) ...[
                FilledButton.icon(
                  onPressed: () => context.push(vetConsultationPath(appt['id'] as String)),
                  icon: const Icon(Icons.video_call_rounded),
                  label: Text(l10n.vetCases.joinConsultation),
                ),
                const SizedBox(height: 8),
              ],
              if (appt != null && appt['follow_up_of'] != null)
                NoticeBanner(l10n.vetCases.followUpNotice, icon: Icons.event_repeat_rounded),
              if (appt != null && startsAt != null)
                NoShowButton(
                  appointmentId: appt['id'] as String,
                  role: UserRole.vet,
                  startsAt: startsAt,
                  status: appt['status'] as String,
                  endedAt: parseTsOrNull(appt['ended_at']),
                  myJoinedAt: parseTsOrNull(appt['vet_joined_at']),
                  otherJoinedAt: parseTsOrNull(appt['owner_joined_at']),
                  onReported: _refresh,
                ),
              if (appt != null && appt['status'] == 'missed') VetMissedBanner(noShowBy: appt['no_show_by'] as String?),
              if (appt != null && appt['started_at'] != null && appt['status'] != 'missed')
                FilledButton.tonalIcon(
                  style: tonalButton,
                  onPressed: () => context.push(outcomeFormPath(appt['id'] as String)),
                  icon: const Icon(Icons.edit_note_rounded),
                  label: Text(l10n.vetCases.documentOutcome),
                ),
              if (appt != null && appt['started_at'] != null && appt['status'] != 'missed') ...[
                TreatmentNotesSection(appointmentId: appt['id'] as String, caseId: c.id),
                const SizedBox(height: 16),
              ],
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _requestInfo,
                icon: const Icon(Icons.help_outline),
                label: Text(l10n.vetCases.requestMoreInfo),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  final saved = await context.push<bool>('/vet/cases/${widget.caseId}/referral');
                  if (saved == true) _refresh();
                },
                icon: const Icon(Icons.local_hospital_outlined),
                label: Text(l10n.vetCases.needsClinicVisit),
              ),
            ]);
          },
        ),
      );
}

class _RequestInfoSheet extends StatefulWidget {
  const _RequestInfoSheet({required this.caseId});

  final String caseId;

  @override
  State<_RequestInfoSheet> createState() => _RequestInfoSheetState();
}

class _RequestInfoSheetState extends State<_RequestInfoSheet> {
  final _message = TextEditingController();
  bool _busy = false;

  Future<void> _send() async {
    if (_message.text.trim().isEmpty) {
      showSnack(context, l10n.vetCases.requestInfoEmpty, error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      await db.rpc('request_info', params: {'p_case': widget.caseId, 'p_message': _message.text});
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            const IconTile(Icons.help_outline_rounded, tone: Tone.accent, size: 40),
            const SizedBox(width: 12),
            Expanded(child: Text(l10n.vetCases.requestInfoTitle, style: Theme.of(context).textTheme.titleLarge)),
          ]),
          const SizedBox(height: 16),
          TextField(
            controller: _message,
            minLines: 3,
            maxLines: 6,
            decoration: InputDecoration(hintText: l10n.vetCases.requestInfoHint),
          ),
          const SizedBox(height: 16),
          BusyButton(busy: _busy, onPressed: _send, label: l10n.vetCases.sendRequest, icon: Icons.send_rounded),
        ]),
      );
}
