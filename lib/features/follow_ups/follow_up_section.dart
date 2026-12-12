import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/formatting.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';
import 'follow_up.dart';
import 'follow_ups_repository.dart';

/// US-41 on the owner's outcome (US-16) and consultation record (US-23): book a follow-up with the same
/// veterinarian for the same case within 14 days, see the follow-up once booked, and, on a follow-up, a link back to
/// the consultation it follows. Shows nothing for a consultation that cannot have one.
class FollowUpSection extends StatefulWidget {
  const FollowUpSection({super.key, required this.appointmentId, this.load});

  final String appointmentId;

  /// For tests; the follow-ups repository by default.
  final Future<FollowUpStatus?> Function()? load;

  @override
  State<FollowUpSection> createState() => _FollowUpSectionState();
}

class _FollowUpSectionState extends State<FollowUpSection> {
  late Future<FollowUpStatus?> _status = _fetch();

  Future<FollowUpStatus?> _fetch() async {
    try {
      return await (widget.load?.call() ?? FollowUpsRepository().status(widget.appointmentId));
    } catch (_) {
      // Not the caller's consultation, or the server is older than Sprint 4: the section stays out of the way.
      return null;
    }
  }

  Future<void> _book() async {
    final booked = await context.push<bool>(followUpPath(widget.appointmentId));
    if (booked == true && mounted) setState(() => _status = _fetch());
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<FollowUpStatus?>(
        future: _status,
        builder: (context, snap) {
          final s = snap.data;
          if (s == null) return const SizedBox.shrink();
          final text = Theme.of(context).textTheme;
          final follows = s.isFollowUp
              ? Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: ListCard(
                    leading: const IconTile(Icons.link_rounded, size: 40),
                    title: l10n.followUps.followUpConsultation,
                    subtitle: s.followsStartsAt == null
                        ? l10n.followUps.followsEarlier
                        : l10n.followUps.followsOn(formatDay(s.followsStartsAt!)),
                    onTap: () => context.push('/outcomes/${s.followsId}'),
                  ),
                )
              : null;
          final body = switch (s.state) {
            FollowUpState.available => SectionCard(
                title: l10n.followUps.followUpAppointment,
                icon: Icons.event_repeat_rounded,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(
                    l10n.followUps.bookWithVetHint(s.vetName),
                    style: text.bodyMedium!.copyWith(color: Palette.muted),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _book,
                    icon: const Icon(Icons.event_available_rounded),
                    label: Text(l10n.followUps.bookFollowUp),
                  ),
                  if (s.closesAt != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      l10n.followUps.availableUntil(formatDay(s.closesAt!)),
                      textAlign: TextAlign.center,
                      style: text.bodySmall,
                    ),
                  ],
                ]),
              ),
            FollowUpState.booked => Padding(
                padding: const EdgeInsets.only(top: 12),
                child: ListCard(
                  leading: const IconTile(Icons.event_repeat_rounded, size: 40, tone: Tone.success),
                  title: l10n.followUps.yourFollowUp,
                  subtitle: [
                    if (s.followUpStartsAt != null) formatDayTime(s.followUpStartsAt!),
                    if (s.vetName != null) s.vetName!,
                  ].join(' · '),
                  onTap: () => context.push('/appointments/${s.followUpId}'),
                ),
              ),
            FollowUpState.busy => Padding(
                padding: const EdgeInsets.only(top: 12),
                child: NoticeBanner(
                  l10n.followUps.busyOneLine,
                  icon: Icons.event_busy_outlined,
                  tone: Tone.neutral,
                ),
              ),
            FollowUpState.closed => Padding(
                padding: const EdgeInsets.only(top: 12),
                child: NoticeBanner(
                  l10n.followUps.closedNewCase,
                  icon: Icons.event_repeat_outlined,
                  tone: Tone.neutral,
                ),
              ),
            FollowUpState.unavailable => null,
          };
          if (body == null && follows == null) return const SizedBox.shrink();
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [?follows, ?body]);
        },
      );
}

/// On a follow-up's appointment page: the consultation it follows, one tap away (QA of 5 Dec).
class FollowsLink extends StatelessWidget {
  const FollowsLink(this.appointmentId, {super.key});

  final String appointmentId;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: ListCard(
          leading: const IconTile(Icons.link_rounded, size: 40),
          title: l10n.followUps.followUpToEarlier,
          subtitle: l10n.followUps.viewEarlierOutcome,
          onTap: () => context.push('/outcomes/$appointmentId'),
        ),
      );
}
