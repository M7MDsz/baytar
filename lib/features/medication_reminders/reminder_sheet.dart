import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/formatting.dart';
import '../../core/widgets.dart';
import '../treatment_notes/treatment_note.dart';
import 'dose_schedule.dart';

/// What the owner chose in [showReminderSheet].
typedef ReminderChoice = ({List<String> times, int days});

/// A time of day as the app writes it, for example «٨:٠٠ م».
String doseTimeLabel(String time) {
  final (h, m) = parseHhmm(time);
  return formatTime(DateTime(2026, 1, 1, h, m));
}

/// US-42: the times of day and the number of days for one medicine's reminder. Starts from [current] when the
/// reminder is already on, otherwise from what the veterinarian wrote (for example «مرتين يومياً» for 5 days).
Future<ReminderChoice?> showReminderSheet(
  BuildContext context, {
  required Medicine medicine,
  List<String>? currentTimes,
  int? currentDays,
}) =>
    showModalBottomSheet<ReminderChoice>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ReminderSheet(
        medicine: medicine,
        times: currentTimes ?? defaultTimes(dosesPerDay(medicine.frequency) ?? 1),
        days: currentDays ?? courseDays(medicine.duration) ?? 5,
      ),
    );

class _ReminderSheet extends StatefulWidget {
  const _ReminderSheet({required this.medicine, required this.times, required this.days});

  final Medicine medicine;
  final List<String> times;
  final int days;

  @override
  State<_ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends State<_ReminderSheet> {
  late List<String> _times = sortedTimes(widget.times);
  late int _days = widget.days.clamp(1, maxCourseDays);

  Future<void> _pick({String? replacing}) async {
    final (h, m) = parseHhmm(replacing ?? (_times.isEmpty ? '08:00' : _times.last));
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: replacing == null ? (h + 4) % 24 : h, minute: m),
      helpText: 'وقت الجرعة',
      cancelText: 'تراجع',
      confirmText: 'تم',
    );
    if (picked == null || !mounted) return;
    final t = hhmm(picked.hour, picked.minute);
    setState(() => _times = sortedTimes([for (final x in _times) if (x != replacing) x, t]));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final m = widget.medicine;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            const IconTile(Icons.alarm_rounded, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('تذكير ${m.name}', style: text.titleMedium!.copyWith(fontWeight: FontWeight.w700)),
                Text(dotted([m.dose, m.frequency, m.duration]), style: text.bodySmall),
              ]),
            ),
          ]),
          const SizedBox(height: 18),
          Text('أوقات الجرعات', style: text.titleSmall),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final t in _times)
              InputChip(
                label: Text(doseTimeLabel(t)),
                avatar: const Icon(Icons.schedule_rounded, size: 18),
                onPressed: () => _pick(replacing: t),
                onDeleted: _times.length > 1 ? () => setState(() => _times = [..._times]..remove(t)) : null,
                deleteButtonTooltipMessage: 'حذف الوقت',
              ),
            if (_times.length < maxDoseTimes)
              ActionChip(
                avatar: const Icon(Icons.add_rounded, size: 18),
                label: const Text('وقت آخر'),
                onPressed: () => _pick(),
              ),
          ]),
          const SizedBox(height: 6),
          Text('اضغط على الوقت لتغييره. بتوقيت السعودية.', style: text.bodySmall!.copyWith(color: Palette.muted)),
          const SizedBox(height: 18),
          Text('المدة', style: text.titleSmall),
          const SizedBox(height: 6),
          Row(children: [
            IconButton.outlined(
              tooltip: 'يوم أقل',
              onPressed: _days > 1 ? () => setState(() => _days--) : null,
              icon: const Icon(Icons.remove_rounded),
            ),
            Expanded(
              child: Text(daysLabel(_days, arabicDigits), textAlign: TextAlign.center, style: text.titleMedium),
            ),
            IconButton.outlined(
              tooltip: 'يوم أكثر',
              onPressed: _days < maxCourseDays ? () => setState(() => _days++) : null,
              icon: const Icon(Icons.add_rounded),
            ),
          ]),
          const SizedBox(height: 6),
          Text('تبدأ اليوم وتنتهي بعد ${daysLabel(_days, arabicDigits)}.', textAlign: TextAlign.center, style: text.bodySmall),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: () => Navigator.pop<ReminderChoice>(context, (times: _times, days: _days)),
            icon: const Icon(Icons.notifications_active_outlined),
            label: const Text('تشغيل التذكير'),
          ),
          const SizedBox(height: 4),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('تراجع')),
        ]),
      ),
    );
  }
}
