import 'package:flutter/material.dart';

import '../../core/errors.dart';
import '../../core/formatting.dart';
import '../../core/navigation.dart';
import '../../core/supabase.dart';
import '../../core/widgets.dart';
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
      showSnack(context, 'تم تغيير الموعد إلى ${formatDayTime(_slot!.startsAt)}');
      context.leave('/appointments', true);
    } catch (e) {
      if (!mounted) return;
      showSnack(context, '${friendlyError(e, changeErrors)}\nموعدك الأصلي لم يتغير.', error: true);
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
        appBar: AppBar(title: const Text('تغيير الموعد')),
        body: AsyncView<OwnerAppointment>(
          load: () => BookingRepository().byId(widget.appointmentId),
          builder: (context, a, _) => Column(children: [
            Expanded(
              child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
                ListCard(
                  leading: DoctorAvatar(a.vetGender, radius: 26),
                  title: 'الموعد الحالي',
                  subtitle: '${formatDayTime(a.startsAt)} · ${a.vetName}',
                ),
                SectionCard(
                  title: 'المواعيد المتاحة',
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
              BusyButton(busy: _busy, onPressed: _slot == null ? null : () => _confirm(a), label: 'تأكيد الموعد الجديد'),
            ]),
          ]),
        ),
      );
}
