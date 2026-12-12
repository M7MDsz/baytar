import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/formatting.dart';
import '../../core/supabase.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';
import '../notifications/notification_bell.dart';

/// The veterinarian's verification status (US-31/US-32), or a prompt to finish registration.
class VetStatusScreen extends StatelessWidget {
  const VetStatusScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(l10n.vetRegistration.profileTitle), actions: const [NotificationBell()]),
        body: AsyncView<Map<String, dynamic>?>(
          load: () => db.from('vet_profiles').select().eq('id', currentUserId!).maybeSingle(),
          builder: (context, v, _) {
            if (v == null) {
              return ListView(children: [
                const SizedBox(height: 100),
                EmptyState(
                  icon: Icons.badge_outlined,
                  message: l10n.vetRegistration.licenseNotSent,
                  action: FilledButton(
                    onPressed: () => context.push('/vet/profile/complete'),
                    child: Text(l10n.vetRegistration.completeRegistration),
                  ),
                ),
              ]);
            }
            final status = v['status'] as String;
            final (icon, tone, text) = switch (status) {
              'verified' => (Icons.verified, Tone.success, l10n.vetRegistration.statusVerified),
              'rejected' => (Icons.cancel_outlined, Tone.danger, l10n.vetRegistration.statusRejected),
              'license_expired' => (Icons.event_busy, Tone.danger, l10n.vetRegistration.statusLicenseExpired),
              _ => (Icons.hourglass_top, Tone.neutral, l10n.vetRegistration.statusPending),
            };
            final (soft, strong) = toneColors(tone);
            final textTheme = Theme.of(context).textTheme;
            return ListView(padding: pagePadding(context), children: [
              AppCard(
                color: soft,
                borderColor: soft,
                shadow: false,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                child: Column(children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: Icon(icon, color: strong, size: 36),
                  ),
                  const SizedBox(height: 14),
                  Text(text, textAlign: TextAlign.center, style: textTheme.titleLarge!.copyWith(color: strong)),
                ]),
              ),
              if (status == 'rejected' && v['rejection_reason'] != null)
                AppCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l10n.vetRegistration.rejectionReason, style: textTheme.titleSmall),
                    const SizedBox(height: 4),
                    Text(v['rejection_reason'] as String, style: textTheme.bodyMedium),
                  ]),
                ),
              InfoCard(children: [
                InfoRow(l10n.vetRegistration.licenseNumber, v['license_number'] as String),
                InfoRow(l10n.vetRegistration.validUntil, formatDate(DateTime.parse(v['license_expiry'] as String))),
              ]),
            ]);
          },
        ),
      );
}
