import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/errors.dart';
import '../../core/formatting.dart';
import '../../core/navigation.dart';
import '../../core/widgets.dart';
import '../booking/booking_repository.dart';
import '../booking/slot_picker.dart';
import 'follow_up.dart';
import 'follow_ups_repository.dart';

/// US-41: pick one of the same veterinarian's free times for a follow-up. The case is the consultation's own, so the
/// owner chooses only the time; nothing is booked until Confirm succeeds.
class FollowUpBookingScreen extends StatefulWidget {
  const FollowUpBookingScreen({super.key, required this.appointmentId, this.repository});

  final String appointmentId;

  /// For tests; a [FollowUpsRepository] by default.
  final FollowUpsRepository? repository;

  @override
  State<FollowUpBookingScreen> createState() => _FollowUpBookingScreenState();
}

class _FollowUpBookingScreenState extends State<FollowUpBookingScreen> {
  late final _repo = widget.repository ?? FollowUpsRepository();
  FreeSlot? _slot;
  bool _busy = false;
  Key _pickerKey = UniqueKey();

  Future<void> _confirm() async {
    final slot = _slot;
    if (slot == null) return;
    setState(() => _busy = true);
    try {
      await _repo.book(widget.appointmentId, slot.id);
      if (!mounted) return;
      showSnack(context, 'تم حجز موعد المتابعة ${formatDayTime(slot.startsAt)}');
      context.leave('/appointments', true);
    } catch (e) {
      if (!mounted) return;
      showSnack(context, friendlyError(e, followUpErrors), error: true);
      setState(() {
        _slot = null;
        _pickerKey = UniqueKey();
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('حجز موعد متابعة')),
        body: AsyncView<FollowUpStatus?>(
          load: () => _repo.status(widget.appointmentId),
          builder: (context, s, _) {
            if (s == null || s.state != FollowUpState.available || s.vetId == null) {
              return EmptyState(
                icon: Icons.event_busy_outlined,
                message: switch (s?.state) {
                  FollowUpState.booked => 'حجزت موعد متابعة لهذه الاستشارة من قبل.',
                  FollowUpState.closed => followUpErrors['follow_up_closed']!,
                  FollowUpState.busy => 'لهذه الحالة موعد قادم بالفعل.\nيمكنك حجز المتابعة بعد انتهائه أو إلغائه.',
                  _ => followUpErrors['follow_up_unavailable']!,
                },
              );
            }
            final text = Theme.of(context).textTheme;
            return Column(children: [
              Expanded(
                child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
                  ListCard(
                    leading: const IconTile(Icons.event_repeat_rounded, size: 44),
                    title: 'متابعة مع ${s.vetName ?? 'الطبيب'}',
                    subtitle: 'الحالة نفسها، لا حاجة لوصفها من جديد.',
                  ),
                  if (s.closesAt != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4, bottom: 4),
                      child: Text(
                        'يمكنك حجز المتابعة حتى ${formatDay(s.closesAt!)}.',
                        style: text.bodySmall!.copyWith(color: Palette.muted),
                      ),
                    ),
                  SectionCard(
                    title: 'المواعيد المتاحة',
                    icon: Icons.schedule,
                    child: SlotPicker(
                      key: _pickerKey,
                      vetId: s.vetId!,
                      selected: _slot?.id,
                      // Only times within the 14 days: the follow-up must take place before the window closes.
                      where: s.closesAt == null ? null : (slot) => !slot.startsAt.isAfter(s.closesAt!),
                      onSelected: (slot) => setState(() => _slot = slot),
                    ),
                  ),
                ]),
              ),
              BottomActionBar(children: [
                BusyButton(busy: _busy, onPressed: _slot == null ? null : _confirm, label: 'تأكيد موعد المتابعة'),
              ]),
            ]);
          },
        ),
      );
}
