import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';
import 'model/case_summary.dart';

/// The one-value rows of a summary, in reading order. Fields the owner's description does not mention are left out.
List<(String, SummaryItem)> summaryFields(SummaryContent c) => [
      if (c.chiefComplaint != null) (l10n.summary.chiefComplaint, c.chiefComplaint!),
      if (c.duration != null) (l10n.summary.duration, c.duration!),
      if (c.onset != null) (l10n.summary.onset, c.onset!),
      if (c.affectedArea != null) (l10n.summary.affectedArea, c.affectedArea!),
    ];

/// What the card says instead of a summary; null when there is a summary to show.
String? summaryStateMessage(SummaryStatus status, SummaryContent? content) {
  if (status.hasContent) {
    return content == null || content.isEmpty ? l10n.summary.contentUnreadable : null;
  }
  return switch (status) {
    SummaryStatus.pending => l10n.summary.generating,
    SummaryStatus.notGenerated => l10n.summary.notGenerated,
    SummaryStatus.failed => l10n.summary.failed,
    SummaryStatus.disregarded => l10n.summary.disregardedHidden,
    _ => l10n.summary.noSummary,
  };
}

/// The review pill: waiting, edited (US-26), accepted or disregarded. A disregarded summary is never shown as
/// accepted.
(String, Tone, IconData)? summaryReviewPill(SummaryStatus status) => switch (status) {
      SummaryStatus.generated => (l10n.summary.awaitingYourReview, Tone.accent, Icons.schedule_rounded),
      SummaryStatus.edited => (l10n.summary.editedAwaitingDecision, Tone.brand, Icons.edit_rounded),
      SummaryStatus.accepted => (l10n.summary.accepted, Tone.success, Icons.check_circle_rounded),
      SummaryStatus.disregarded => (l10n.summary.disregarded, Tone.neutral, Icons.visibility_off_outlined),
      _ => null,
    };

/// US-24: the AI-structured summary of a sent case, for the veterinarian. Always labelled advisory and not a
/// diagnosis; every item shows the owner's own words it came from. Pure display: the caller loads the data.
class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key, required this.content, required this.status});

  final SummaryContent? content;
  final SummaryStatus status;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final message = summaryStateMessage(status, content);
    final pill = summaryReviewPill(status);
    final rows = <Widget>[];
    if (message == null) {
      final c = content!;
      for (final (label, item) in summaryFields(c)) {
        rows.add(_FieldRow(label: label, item: item));
      }
      if (c.symptoms.isNotEmpty) {
        rows.add(Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 6),
          child: Text(l10n.summary.symptoms, style: text.bodyMedium!.copyWith(color: Palette.muted)),
        ));
        rows.addAll(c.symptoms.map((s) => _SymptomRow(item: s)));
      }
    }
    return AppCard(
      borderColor: Palette.accent.withValues(alpha: 0.28),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const IconTile(Icons.auto_awesome_rounded, tone: Tone.accent, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l10n.summary.cardTitle, style: text.titleMedium!.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(l10n.summary.cardSubtitle, style: text.bodySmall),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        Wrap(spacing: 6, runSpacing: 6, children: [
          StatusPill(l10n.summary.notADiagnosis, icon: Icons.info_outline_rounded),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 320),
            switchInCurve: Curves.easeOutBack,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(scale: animation, child: child),
            ),
            child: pill == null
                ? const SizedBox.shrink()
                : StatusPill(pill.$1, key: ValueKey(status), tone: pill.$2, icon: pill.$3),
          ),
        ]),
        if (message != null) ...[
          const SizedBox(height: 14),
          _StateMessage(message: message, busy: status == SummaryStatus.pending),
          const SizedBox(height: 4),
        ] else ...[
          const SizedBox(height: 6),
          for (var i = 0; i < rows.length; i++) _Reveal(index: i, child: rows[i]),
        ],
      ]),
    );
  }
}

class _FieldRow extends StatelessWidget {
  const _FieldRow({required this.label, required this.item});

  final String label;
  final SummaryItem item;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Palette.line))),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // English labels run longer, so their column is wider and keeps a gap before the value.
        SizedBox(
          width: l10n.isEnglish ? 132 : 108,
          child: Padding(
            padding: EdgeInsetsDirectional.only(end: l10n.isEnglish ? 12 : 0),
            child: Text(label, style: text.bodyMedium!.copyWith(color: Palette.muted)),
          ),
        ),
        Expanded(child: _ValueWithQuote(item: item)),
      ]),
    );
  }
}

class _SymptomRow extends StatelessWidget {
  const _SymptomRow({required this.item});

  final SummaryItem item;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            margin: const EdgeInsets.only(top: 9),
            width: 7,
            height: 7,
            decoration: const BoxDecoration(color: Palette.accent, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(child: _ValueWithQuote(item: item)),
        ]),
      );
}

/// The AI's phrase, with the owner's own words under it so the veterinarian can trust where it came from.
class _ValueWithQuote extends StatelessWidget {
  const _ValueWithQuote({required this.item});

  final SummaryItem item;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(item.value, style: text.bodyMedium!.copyWith(color: Palette.ink, fontWeight: FontWeight.w600)),
      if (item.quote != null) ...[
        const SizedBox(height: 2),
        Text(l10n.summary.quoted(item.quote!), style: text.bodySmall),
      ],
    ]);
  }
}

class _StateMessage extends StatelessWidget {
  const _StateMessage({required this.message, required this.busy});

  final String message;
  final bool busy;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Palette.surfaceMuted, borderRadius: BorderRadius.circular(Radii.tile)),
        child: Row(children: [
          if (busy)
            const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.4))
          else
            const Icon(Icons.info_outline_rounded, size: 20, color: Palette.muted),
          const SizedBox(width: 12),
          Expanded(child: Text(message, style: Theme.of(context).textTheme.bodyMedium)),
        ]),
      );
}

/// Fades and slides a row in, a little after the one before it. Plays once; skipped when animations are off.
class _Reveal extends StatelessWidget {
  const _Reveal({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return child;
    final delay = 70 * index.clamp(0, 8);
    final total = delay + 380;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delay / total, 1, curve: Curves.easeOutCubic),
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, 12 * (1 - t)), child: child),
      ),
    );
  }
}
