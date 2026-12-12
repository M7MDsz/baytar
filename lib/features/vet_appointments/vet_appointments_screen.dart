import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/formatting.dart';
import '../../core/session.dart';
import '../../core/supabase.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';
import '../consultation/join_window.dart';
import '../notifications/notification_bell.dart';
import 'vet_appointment.dart';

/// Paths owned by other stories: the veterinarian's case page (US-17) and video room (US-19).
String vetCasePath(String caseId) => '/vet/cases/$caseId';
String vetConsultationPath(String appointmentId) => '/vet/consultation/$appointmentId';

Future<List<VetAppointment>> loadVetAppointments() async {
  final rows = await db.rpc('vet_upcoming_appointments') as List;
  return rows.map((r) => VetAppointment.fromMap(r as Map<String, dynamic>)).toList();
}

/// Consultations that are over (ended, missed or past their slot), newest first.
Future<List<VetAppointment>> loadVetPastAppointments() async {
  final rows = await db.rpc('vet_past_appointments') as List;
  return rows.map((r) => VetAppointment.fromMap(r as Map<String, dynamic>)).toList();
}

/// Pill colour for a past consultation: completed juniper, missed red, otherwise grey.
Tone pastTone(VetAppointment a) => switch (a.status) {
      'completed' => Tone.brand,
      'missed' => Tone.danger,
      _ => Tone.neutral,
    };

/// US-34: veterinarian start page. Upcoming appointments, and a Past tab so a finished case stays one tap away.
class VetAppointmentsScreen extends StatefulWidget {
  const VetAppointmentsScreen({super.key});

  @override
  State<VetAppointmentsScreen> createState() => _VetAppointmentsScreenState();
}

class _VetAppointmentsScreenState extends State<VetAppointmentsScreen> {
  Key _key = UniqueKey();
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    // Refresh every minute so new bookings, cancellations and the Join button appear on time.
    _tick = Timer.periodic(const Duration(minutes: 1), (_) => setState(() => _key = UniqueKey()));
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<(List<VetAppointment>, List<VetAppointment>)> _load() async =>
      (await loadVetAppointments(), await loadVetPastAppointments());

  Widget _upcoming(List<VetAppointment> items) {
    if (items.isEmpty) {
      return ListView(children: [
        const SizedBox(height: 120),
        EmptyState(icon: Icons.event_available, message: l10n.vetAppointments.noUpcoming),
      ]);
    }
    final now = DateTime.now();
    final today = items.where((a) => isSameDay(a.startsAt, now)).toList();
    final later = items.where((a) => !isSameDay(a.startsAt, now)).toList();
    return ListView(padding: pagePadding(context, top: 0), children: [
      if (today.isNotEmpty) ...[
        SectionTitle(l10n.vetAppointments.today),
        for (final a in today) _AppointmentTile(a, showDay: false),
      ],
      if (later.isNotEmpty) ...[
        SectionTitle(l10n.vetAppointments.later),
        for (final a in later) _AppointmentTile(a, showDay: true),
      ],
    ]);
  }

  Widget _past(List<VetAppointment> items) => items.isEmpty
      ? ListView(children: [
          const SizedBox(height: 120),
          EmptyState(icon: Icons.history_rounded, message: l10n.vetAppointments.noPast),
        ])
      : ListView(padding: pagePadding(context), children: [
          for (final a in items)
            ListCard(
              onTap: () => context.push(vetCasePath(a.caseId)),
              leading: SpeciesAvatar(a.species, radius: 26),
              title: '${a.animalName} · ${a.speciesLabel}',
              subtitle: '${formatDayTime(a.startsAt)}\n${l10n.vetAppointments.owner(a.ownerFirstName)}',
              trailing: StatusPill(a.pastStatusLabel, tone: pastTone(a)),
            ),
        ]);

  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: Text(l10n.vetAppointments.title),
            actions: const [NotificationBell()],
            bottom: PillTabBar(tabs: [Tab(text: l10n.vetAppointments.upcomingTab), Tab(text: l10n.vetAppointments.pastTab)]),
          ),
          body: AsyncView<(List<VetAppointment>, List<VetAppointment>)>(
            key: _key,
            load: _load,
            builder: (context, data, _) => TabBarView(children: [_upcoming(data.$1), _past(data.$2)]),
          ),
        ),
      );
}

class _AppointmentTile extends StatelessWidget {
  const _AppointmentTile(this.a, {required this.showDay});

  final VetAppointment a;
  final bool showDay;

  @override
  Widget build(BuildContext context) {
    final canJoin = canJoinNow(a.startsAt, UserRole.vet);
    return ListCard(
      onTap: () => context.push(vetCasePath(a.caseId)),
      color: canJoin ? Palette.accentSoft.withValues(alpha: 0.45) : Palette.surface,
      borderColor: canJoin ? Palette.accent.withValues(alpha: 0.5) : Palette.line,
      leading: SpeciesAvatar(a.species, radius: 26),
      title: '${a.animalName} · ${a.speciesLabel}',
      subtitle: '${showDay ? formatDayTime(a.startsAt) : formatTime(a.startsAt)}\n${l10n.vetAppointments.owner(a.ownerFirstName)}',
      trailing: canJoin
          ? FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 40), padding: const EdgeInsets.symmetric(horizontal: 16)),
              onPressed: () => context.push(vetConsultationPath(a.id)),
              child: Text(l10n.vetAppointments.join),
            )
          : null,
    );
  }
}
