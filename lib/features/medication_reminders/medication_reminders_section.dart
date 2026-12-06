import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/errors.dart';
import '../../core/formatting.dart';
import '../../core/widgets.dart';
import '../treatment_notes/treatment_note.dart';
import 'dose_schedule.dart';
import 'medication_reminder.dart';
import 'medication_reminders_repository.dart';
import 'reminder_sheet.dart';

/// US-42 Get Medication Reminders, on the owner's outcome (US-16) and consultation record (US-23), under the
/// treatment notes: a "Remind me" switch for each medicine of the current note. Turning it on asks for the times and
/// the days (suggested from the note); a notification then arrives at each dose time until the course ends. Turning
/// it off stops it at once. Shows nothing when the consultation has no medicine.
class MedicationRemindersSection extends StatefulWidget {
  const MedicationRemindersSection({super.key, required this.appointmentId, this.repository, this.pickReminder});

  final String appointmentId;

  /// For tests; a [MedicationRemindersRepository] by default.
  final MedicationRemindersRepository? repository;

  /// For tests; [showReminderSheet] by default.
  final Future<ReminderChoice?> Function(BuildContext context, Medicine medicine, MedicationReminder? current)? pickReminder;

  @override
  State<MedicationRemindersSection> createState() => _MedicationRemindersSectionState();
}

typedef _Data = ({List<TreatmentNote> notes, List<MedicationReminder> reminders});

class _MedicationRemindersSectionState extends State<MedicationRemindersSection> {
  late final _repo = widget.repository ?? MedicationRemindersRepository();
  late Future<_Data?> _data = _fetch();
  final _busy = <String>{};

  Future<_Data?> _fetch() async {
    try {
      final notes = await _repo.notes(widget.appointmentId);
      if (!notes.any((n) => n.medicines.isNotEmpty)) return (notes: notes, reminders: const <MedicationReminder>[]);
      return (notes: notes, reminders: await _repo.reminders(widget.appointmentId));
    } catch (_) {
      // The notes section above already says when the notes cannot load; an older server has no reminders.
      return null;
    }
  }

  void _reload() => setState(() => _data = _fetch());

  Future<void> _turnOn(TreatmentNote note, int position, Medicine m, MedicationReminder? current) async {
    final choice = await (widget.pickReminder?.call(context, m, current) ??
        showReminderSheet(context, medicine: m, currentTimes: current?.doseTimes, currentDays: current?.days));
    if (choice == null || !mounted) return;
    final key = '${note.id}#$position';
    setState(() => _busy.add(key));
    try {
      final next = await _repo.set(note.id, position, choice.times, choice.days);
      if (!mounted) return;
      showSnack(context, next == null ? 'تم حفظ التذكير.' : 'سيصلك تذكير ${m.name} ${formatDayTime(next)}.');
      _reload();
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e, reminderErrors), error: true);
    } finally {
      if (mounted) setState(() => _busy.remove(key));
    }
  }

  Future<void> _turnOff(TreatmentNote note, int position, Medicine m) async {
    final key = '${note.id}#$position';
    setState(() => _busy.add(key));
    try {
      await _repo.stop(note.id, position);
      if (!mounted) return;
      showSnack(context, 'أُوقف تذكير ${m.name}.');
      _reload();
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e, reminderErrors), error: true);
    } finally {
      if (mounted) setState(() => _busy.remove(key));
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<_Data?>(
        future: _data,
        builder: (context, snap) {
          final data = snap.data;
          if (data == null) return const SizedBox.shrink();
          final replaced = correctedNoteIds(data.notes);
          final current = [for (final n in data.notes) if (!replaced.contains(n.id) && n.medicines.isNotEmpty) n];
          if (current.isEmpty) return const SizedBox.shrink();
          final staleReminder = data.reminders.any((r) => replaced.contains(r.noteId));
          final text = Theme.of(context).textTheme;
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const SectionTitle('تذكير الدواء'),
            AppCard(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(
                  'فعّل التذكير لأي دواء، ويصلك إشعار في كل موعد جرعة حتى نهاية المدة. يمكنك إيقافه متى شئت.',
                  style: text.bodyMedium!.copyWith(color: Palette.muted),
                ),
                const SizedBox(height: 6),
                for (final note in current)
                  for (final (i, m) in note.medicines.indexed) ...[
                    const Divider(height: 20),
                    _MedicineReminderTile(
                      medicine: m,
                      reminder: data.reminders.where((r) => r.noteId == note.id && r.position == i + 1).firstOrNull,
                      busy: _busy.contains('${note.id}#${i + 1}'),
                      onOn: (current) => _turnOn(note, i + 1, m, current),
                      onOff: () => _turnOff(note, i + 1, m),
                    ),
                  ],
              ]),
            ),
            if (staleReminder)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: NoticeBanner(
                  'صحح الطبيب ملاحظة العلاج، فتوقفت تذكيرات الملاحظة القديمة. فعّل التذكير من الأدوية الحالية.',
                  icon: Icons.history_rounded,
                  tone: Tone.neutral,
                ),
              ),
          ]);
        },
      );
}

class _MedicineReminderTile extends StatelessWidget {
  const _MedicineReminderTile({
    required this.medicine,
    required this.reminder,
    required this.busy,
    required this.onOn,
    required this.onOff,
  });

  final Medicine medicine;
  final MedicationReminder? reminder;
  final bool busy;
  final ValueChanged<MedicationReminder?> onOn;
  final VoidCallback onOff;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final r = reminder;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        IconTile(r == null ? Icons.medication_outlined : Icons.alarm_on_rounded, size: 40, tone: r == null ? Tone.neutral : Tone.success),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(dotted([medicine.name, medicine.dose]), style: text.titleSmall!.copyWith(fontWeight: FontWeight.w700)),
            Text(dotted([medicine.frequency, medicine.duration]), style: text.bodySmall),
          ]),
        ),
        if (busy)
          const SizedBox(width: 48, height: 32, child: Center(child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5))))
        else
          Semantics(
            label: 'ذكّرني بـ ${medicine.name}',
            child: Switch(value: r != null, onChanged: (on) => on ? onOn(null) : onOff()),
          ),
      ]),
      if (r != null) ...[
        const SizedBox(height: 10),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final t in r.doseTimes) StatusPill(doseTimeLabel(t), tone: Tone.success, icon: Icons.schedule_rounded),
        ]),
        const SizedBox(height: 8),
        Text(
          r.nextDueAt == null
              ? 'انتهت مدة التذكير يوم ${formatDay(r.endsOn)}.'
              : 'الجرعة القادمة: ${formatDayTime(r.nextDueAt!)} · حتى ${formatDay(r.endsOn)}',
          style: text.bodySmall!.copyWith(color: Palette.body),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: busy ? null : () => onOn(r),
            icon: const Icon(Icons.edit_calendar_outlined, size: 18),
            label: const Text('تعديل الأوقات'),
          ),
        ),
      ],
    ]);
  }
}
