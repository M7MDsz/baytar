import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../../app/feature.dart';
import 'record_pdf_section.dart';
import 'verify_record_screen.dart';

/// US-44 Share a Consultation Record as PDF: a download on the owner's outcome and record pages, and a page where
/// anyone checks a record's code (an open path: signed in or not).
final recordPdfFeature = Feature(
  openPaths: ['/verify'],
  routes: [
    GoRoute(path: '/verify', builder: (_, _) => const VerifyRecordScreen()),
    // Keyed by the code: opening another record's link in the same tab checks that code, not the last one.
    GoRoute(
      path: '/verify/:code',
      builder: (_, s) => VerifyRecordScreen(key: ValueKey(s.pathParameters['code']), code: s.pathParameters['code']),
    ),
  ],
  consultationSections: [
    ConsultationSection(order: 30, builder: (_, appointmentId) => RecordPdfSection(appointmentId: appointmentId)),
  ],
);
