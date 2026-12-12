import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/errors.dart';
import '../../core/formatting.dart';
import '../../core/session.dart';
import '../../core/supabase.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';
import '../consultation/consultation_feature.dart';
import '../consultation/consultation_room_screen.dart';
import '../consultation/join_window.dart';
import '../follow_ups/follow_up_section.dart';
import '../no_show/no_show_widgets.dart';
import '../reschedule/appointment_change.dart';
import 'booking_repository.dart';
import 'my_appointments_screen.dart';
import 'owner_appointment.dart';

/// Owner's appointment page: details, Join (US-14), Reschedule (US-12), Cancel (US-13)
/// and the outcome once approved (US-16).
class AppointmentDetailScreen extends StatefulWidget {
  const AppointmentDetailScreen({super.key, required this.appointmentId});

  final String appointmentId;

  @override
  State<AppointmentDetailScreen> createState() => _AppointmentDetailScreenState();
}

class _AppointmentDetailScreenState extends State<AppointmentDetailScreen> {
  Key _key = UniqueKey();

  Future<void> _cancel() async {
    final ok = await confirmDialog(
      context,
      title: l10n.booking.cancelAppointment,
      message: l10n.booking.cancelQuestion,
      confirmLabel: l10n.booking.confirmCancel,
      destructive: true,
    );
    if (!ok) return;
    try {
      await db.rpc('cancel_appointment', params: {'p_appointment': widget.appointmentId});
      if (!mounted) return;
      showSnack(context, l10n.booking.appointmentCanceled);
      setState(() => _key = UniqueKey());
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e, changeErrors), error: true);
    }
  }

  /// After the call the page reloads, so a finished consultation no longer shows Join or «قادم». When the
  /// veterinarian ended it, the outcome opens.
  Future<void> _join(String appointmentId) async {
    final result = await context.push<String>(consultationPath(appointmentId));
    if (!mounted) return;
    setState(() => _key = UniqueKey());
    if (result == consultationEndedResult) context.push(ownerOutcomePath(appointmentId));
  }

  Future<void> _reschedule() async {
    final changed = await context.push<bool>('/appointments/${widget.appointmentId}/reschedule');
    if (changed == true) setState(() => _key = UniqueKey());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(l10n.booking.appointmentDetails)),
        body: AsyncView<OwnerAppointment>(
          key: _key,
          load: () => BookingRepository().byId(widget.appointmentId),
          builder: (context, a, reload) {
            final changeable = canChangeAppointment(a);
            final text = Theme.of(context).textTheme;
            return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
              AppCard(
                padding: const EdgeInsets.all(18),
                child: Row(children: [
                  VetWithAnimal(vetGender: a.vetGender, species: a.animalSpecies, radius: 32),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(a.vetName, style: text.titleMedium!.copyWith(fontWeight: FontWeight.w700)),
                      Text(formatDayTime(a.startsAt), style: text.bodyMedium!.copyWith(color: Palette.muted)),
                      const SizedBox(height: 8),
                      StatusPill(a.statusLabel, tone: appointmentTone(a)),
                    ]),
                  ),
                ]),
              ),
              InfoCard(children: [
                InfoRow(l10n.booking.timeLabel, formatDayTime(a.startsAt)),
                InfoRow(l10n.booking.vetLabel, a.vetName),
                InfoRow(l10n.booking.animalLabel, a.animalName),
                InfoRow(l10n.booking.caseNumberLabel, a.caseNumber),
                InfoRow(l10n.booking.statusLabel, a.statusLabel),
              ]),
              if (a.isFollowUp) FollowsLink(a.followUpOf!),
              const SizedBox(height: 16),
              if (a.status == 'booked' && a.isUpcoming)
                FilledButton.icon(
                  onPressed: () {
                    final blocked = joinBlockedReason(a.startsAt, UserRole.owner, joinedAt: a.ownerJoinedAt, endedAt: a.endedAt);
                    blocked == null ? _join(a.id) : showSnack(context, joinRefusedText[blocked]!);
                  },
                  icon: const Icon(Icons.video_call),
                  label: Text(l10n.booking.joinConsultation),
                ),
              NoShowButton(
                appointmentId: a.id,
                role: UserRole.owner,
                startsAt: a.startsAt,
                status: a.status,
                endedAt: a.endedAt,
                myJoinedAt: a.ownerJoinedAt,
                otherJoinedAt: a.vetJoinedAt,
                onReported: () => setState(() => _key = UniqueKey()),
              ),
              if (a.status == 'missed') OwnerMissedBanner(noShowBy: a.noShowBy, vetId: a.vetId, vetName: a.vetName, caseId: a.caseId),
              if (changeable) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(onPressed: _reschedule, icon: const Icon(Icons.edit_calendar), label: Text(l10n.booking.reschedule)),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _cancel,
                  style: OutlinedButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
                  icon: const Icon(Icons.event_busy),
                  label: Text(l10n.booking.cancelAppointment),
                ),
              ] else if (a.status == 'booked' && a.isUpcoming)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: NoticeBanner(
                    l10n.reschedule.tooLateToChange,
                    icon: Icons.lock_clock_outlined,
                    tone: Tone.neutral,
                  ),
                ),
              if (a.hasOutcome) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => context.push(ownerOutcomePath(a.id)),
                  icon: const Icon(Icons.assignment_outlined),
                  label: Text(l10n.booking.viewOutcome),
                ),
              ],
            ]);
          },
        ),
      );
}
