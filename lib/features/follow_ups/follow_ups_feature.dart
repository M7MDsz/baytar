import 'package:go_router/go_router.dart';

import '../../app/feature.dart';
import '../../core/session.dart';
import 'follow_up_booking_screen.dart';
import 'follow_up_section.dart';

/// US-41 Book a Follow-up Consultation. The section sits on the owner's outcome (US-16) and record (US-23), under
/// the treatment notes and above the rating.
final followUpsFeature = Feature(
  routes: [
    GoRoute(
      path: '/follow-up/:appointmentId',
      builder: (_, s) => FollowUpBookingScreen(appointmentId: s.pathParameters['appointmentId']!),
    ),
  ],
  roleGuards: {'/follow-up': {UserRole.owner}},
  consultationSections: [
    ConsultationSection(order: 15, builder: (_, appointmentId) => FollowUpSection(appointmentId: appointmentId)),
  ],
);
