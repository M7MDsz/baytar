import 'package:flutter/material.dart';

import '../../core/errors.dart';
import '../../core/formatting.dart';
import '../../core/navigation.dart';
import '../../core/supabase.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';
import '../booking/booking_repository.dart';
import '../booking/owner_appointment.dart';
import '../booking/slot_picker.dart';
import 'appointment_change.dart';

/// US-12: choose another free slot of the same veterinarian. Nothing changes until Confirm succeeds.
class RescheduleScreen extends StatefulWidget {
  const RescheduleScreen({super.key, required this.appointmentId});

  final String appointmentId;

  @override
  State<RescheduleScreen> createState() => _RescheduleScreenState();
}

class _RescheduleScreenState extends State<RescheduleScreen> {
  FreeSlot? _slot;
  bool _busy = false;
  Key _pickerKey = UniqueKey();

  Future<void> _confirm(OwnerAppointment a) async {
    if (_slot == null) return;
    setState(() => _busy = true);
    try {
      await db.rpc('reschedule_appointment', params: {'p_appointment': a.id, 'p_new_slot': _slot!.id});
      if (!mounted) return;
      showSnack(context, l10n.reschedule.rescheduledTo(formatDayTime(_slot!.startsAt)));
      context.leave('/appointments', true);
    } catch (e) {
      if (!mounted) return;
      showSnack(context, l10n.reschedule.originalUnchanged(friendlyError(e, changeErrors)), error: true);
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
        appBar: AppBar(title: Text(l10n.reschedule.title)),
        body: AsyncView<OwnerAppointment>(
          load: () => BookingRepository().byId(widget.appointmentId),
          builder: (context, a, _) => Column(children: [
            Expanded(
              child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
                ListCard(
                  leading: DoctorAvatar(a.vetGender, radius: 26),
                  title: l10n.reschedule.currentAppointment,
                  subtitle: '${formatDayTime(a.startsAt)} · ${a.vetName}',
                ),
                SectionCard(
                  title: l10n.reschedule.availableTimes,
                  icon: Icons.schedule,
                  child: SlotPicker(
                    key: _pickerKey,
                    vetId: a.vetId,
                    selected: _slot?.id,
                    onSelected: (s) => setState(() => _slot = s),
                    // The new time must also be beyond the cutoff (QA M-1); the server refuses it otherwise.
                    where: (s) => isBeyondChangeCutoff(s.startsAt, a.changeCutoff),
                  ),
                ),
              ]),
            ),
            BottomActionBar(children: [
              BusyButton(busy: _busy, onPressed: _slot == null ? null : () => _confirm(a), label: l10n.reschedule.confirmNewTime),
            ]),
          ]),
        ),
      );
}
