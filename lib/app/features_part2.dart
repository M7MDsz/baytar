import '../features/admin_dashboard/admin_dashboard_feature.dart';
import '../features/auth/auth_feature.dart';
import '../features/booking/booking_feature.dart';
import '../features/medication_reminders/medication_reminders_feature.dart';
import '../features/notifications/notifications_feature.dart';
import '../features/slots/slots_feature.dart';
import '../features/vet_consultation/vet_consultation_feature.dart';
import 'feature.dart';

/// Part 2 (Abdulrhman Alarjani): the features this part adds to the app.
final part2Features = <Feature>[
  authFeature,
  notificationsFeature,
  slotsFeature,
  bookingFeature,
  vetConsultationFeature,
  adminDashboardFeature,
  medicationRemindersFeature,
];
