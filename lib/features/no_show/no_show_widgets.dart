import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/errors.dart';
import '../../core/formatting.dart';
import '../../core/session.dart';
import '../../core/widgets.dart';
import '../booking/booking_screen.dart';
import 'no_show.dart';
import 'no_show_repository.dart';

/// US-43: «الطبيب لم ينضم» for the owner, «المالك لم ينضم» for the veterinarian. Shown 15 minutes after the start
/// to someone who joined while the other side did not; before that, a note says when it will appear.
class NoShowButton extends StatefulWidget {
  const NoShowButton({
    super.key,
    required this.appointmentId,
    required this.role,
    required this.startsAt,
    required this.status,
    required this.onReported,
    this.endedAt,
    this.myJoinedAt,
    this.otherJoinedAt,
    this.report,
  });

  final String appointmentId;
  final UserRole role;
  final DateTime startsAt;
  final String status;
  final DateTime? endedAt;
  final DateTime? myJoinedAt;
  final DateTime? otherJoinedAt;

  /// Called after the consultation was closed as missed, to reload the page.
  final VoidCallback onReported;

  /// For tests; [NoShowRepository.report] by default.
  final Future<String> Function(String appointmentId)? report;

  @override
  State<NoShowButton> createState() => _NoShowButtonState();
}

class _NoShowButtonState extends State<NoShowButton> {
  bool _busy = false;

  bool get _owner => widget.role == UserRole.owner;

  Future<void> _report() async {
    final ok = await confirmDialog(
      context,
      title: _owner ? 'الطبيب لم ينضم؟' : 'المالك لم ينضم؟',
      message: _owner
          ? 'ستُغلق الاستشارة كاستشارة فائتة ويصل للطبيب إشعار. يمكنك بعدها حجز موعد جديد للحالة نفسها.'
          : 'ستُغلق الاستشارة كاستشارة فائتة ويصل للمالك إشعار بأنه يستطيع حجز موعد جديد.',
      confirmLabel: 'إغلاق الاستشارة',
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      await (widget.report ?? NoShowRepository().report)(widget.appointmentId);
      if (!mounted) return;
      showSnack(context, _owner ? 'أُغلقت الاستشارة. يمكنك حجز موعد جديد.' : 'أُغلقت الاستشارة ووصل للمالك إشعار.');
      widget.onReported();
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e, noShowErrors), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final can = canReportNoShow(
      startsAt: widget.startsAt,
      status: widget.status,
      endedAt: widget.endedAt,
      myJoinedAt: widget.myJoinedAt,
      otherJoinedAt: widget.otherJoinedAt,
    );
    if (can) {
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: OutlinedButton.icon(
          onPressed: _busy ? null : _report,
          style: OutlinedButton.styleFrom(foregroundColor: Palette.danger),
          icon: const Icon(Icons.person_off_outlined),
          label: Text(_owner ? 'الطبيب لم ينضم' : 'المالك لم ينضم'),
        ),
      );
    }
    final opens = noShowOpensAt(
      startsAt: widget.startsAt,
      status: widget.status,
      endedAt: widget.endedAt,
      myJoinedAt: widget.myJoinedAt,
      otherJoinedAt: widget.otherJoinedAt,
    );
    if (opens == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: NoticeBanner(
        _owner
            ? 'إذا لم ينضم الطبيب، يمكنك إغلاق الاستشارة كفائتة من ${formatTime(opens)}.'
            : 'إذا لم ينضم المالك، يمكنك إغلاق الاستشارة كفائتة من ${formatTime(opens)}.',
        icon: Icons.timer_outlined,
        tone: Tone.neutral,
      ),
    );
  }
}

/// US-43 on the owner's appointment page once a consultation was closed as missed: who did not join, and a way to
/// book again for the same case straight away.
class OwnerMissedBanner extends StatelessWidget {
  const OwnerMissedBanner({super.key, required this.noShowBy, required this.vetId, required this.vetName, this.caseId});

  /// 'owner' or 'vet'.
  final String? noShowBy;
  final String vetId;
  final String vetName;

  /// The missed consultation's case, chosen already when booking again.
  final String? caseId;

  @override
  Widget build(BuildContext context) {
    final vetMissed = noShowBy == 'vet';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      NoticeBanner(
        vetMissed
            ? 'لم ينضم الطبيب إلى الاستشارة في موعدها، فأُغلقت. نعتذر لك. حالتك ما زالت مفتوحة ويمكنك حجز موعد جديد الآن.'
            : 'لم تنضم إلى الاستشارة في موعدها، فأغلقها الطبيب. حالتك ما زالت مفتوحة ويمكنك حجز موعد جديد الآن.',
        icon: Icons.person_off_outlined,
        tone: Tone.danger,
      ),
      const SizedBox(height: 12),
      FilledButton.icon(
        onPressed: () => context.push(bookingPath(vetId, vetName: vetName, caseId: caseId)),
        icon: const Icon(Icons.event_available_rounded),
        label: Text(vetMissed ? 'موعد جديد مع الطبيب نفسه' : 'حجز موعد جديد'),
      ),
      if (vetMissed) ...[
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => context.go('/vets'),
          icon: const Icon(Icons.search_rounded),
          label: const Text('اختيار طبيب آخر'),
        ),
      ],
    ]);
  }
}

/// US-43 on the veterinarian's case page once a consultation was closed as missed.
class VetMissedBanner extends StatelessWidget {
  const VetMissedBanner({super.key, required this.noShowBy});

  final String? noShowBy;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: NoticeBanner(
          noShowBy == 'vet'
              ? 'أبلغ المالك أنك لم تنضم إلى هذه الاستشارة في موعدها، فأُغلقت كفائتة.'
              : 'أُغلقت هذه الاستشارة كفائتة لأن المالك لم ينضم. وصله إشعار ويمكنه حجز موعد جديد.',
          icon: Icons.person_off_outlined,
          tone: Tone.neutral,
        ),
      );
}
