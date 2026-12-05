import 'package:baytar/features/booking/owner_appointment.dart';
import 'package:baytar/features/reschedule/appointment_change.dart';
import 'package:baytar/features/vet_registration/vet_application.dart';
import 'package:flutter_test/flutter_test.dart';

OwnerAppointment _appointment(DateTime startsAt, {String status = 'booked'}) => OwnerAppointment(
      id: 'a',
      caseId: 'c',
      animalName: 'Luna',
      vetId: 'v',
      vetName: 'Dr',
      startsAt: startsAt,
      status: status,
      hasOutcome: false,
    );

// US-12 / US-13: reschedule and cancel only more than 12 hours before the start. US-31 license file rules.
void main() {
  final now = DateTime(2026, 10, 15, 9);

  test('changes allowed more than 12 hours before the start', () {
    expect(canChangeAppointment(_appointment(now.add(const Duration(hours: 13))), now: now), isTrue);
    expect(canChangeAppointment(_appointment(now.add(const Duration(hours: 12))), now: now), isFalse);
    expect(canChangeAppointment(_appointment(now.add(const Duration(hours: 2))), now: now), isFalse);
  });

  test('a new time for a rescheduled appointment must also be more than 12 hours away (QA M-1)', () {
    const cutoff = Duration(hours: 12);
    expect(isBeyondChangeCutoff(now.add(const Duration(minutes: 30)), cutoff, now: now), isFalse);
    expect(isBeyondChangeCutoff(now.add(const Duration(hours: 12)), cutoff, now: now), isFalse);
    expect(isBeyondChangeCutoff(now.add(const Duration(hours: 12, minutes: 1)), cutoff, now: now), isTrue);
    expect(isBeyondChangeCutoff(now.add(const Duration(days: 2)), cutoff, now: now), isTrue);
  });

  test('the cutoff comes from the server row; 12 hours when the row has none (QA L-9)', () {
    Map<String, dynamic> row([int? minutes]) => {
          'id': 'a',
          'case_id': 'c',
          'animal_name': 'Luna',
          'vet_id': 'v',
          'vet_name': 'Dr',
          'starts_at': '2026-10-16T03:00:00Z',
          'status': 'booked',
          'ended_at': null,
          'has_outcome': false,
          'change_cutoff_minutes': ?minutes,
        };
    expect(OwnerAppointment.fromMap(row()).changeCutoff, const Duration(hours: 12));
    expect(OwnerAppointment.fromMap(row(720)).changeCutoff, const Duration(hours: 12));
    final wider = OwnerAppointment.fromMap(row(1440));
    expect(wider.changeCutoff, const Duration(hours: 24));
    // 18 hours ahead: inside a 24-hour cutoff, so no change, although it is beyond 12 hours.
    expect(canChangeAppointment(wider, now: wider.startsAt.subtract(const Duration(hours: 18))), isFalse);
    expect(canChangeAppointment(OwnerAppointment.fromMap(row(720)), now: wider.startsAt.subtract(const Duration(hours: 18))), isTrue);
  });

  test('owner_joined_at is read from the row (QA L-1)', () {
    final a = OwnerAppointment.fromMap({
      'id': 'a',
      'case_id': 'c',
      'animal_name': 'Luna',
      'vet_id': 'v',
      'vet_name': 'Dr',
      'starts_at': '2026-10-16T03:00:00Z',
      'status': 'booked',
      'ended_at': null,
      'owner_joined_at': '2026-10-16T03:02:00Z',
      'has_outcome': false,
    });
    expect(a.ownerJoinedAt, isNotNull);
  });

  test('cancelled appointments cannot be changed', () {
    expect(canChangeAppointment(_appointment(now.add(const Duration(days: 3)), status: 'cancelled'), now: now), isFalse);
  });

  test('license file must be PDF, JPG or PNG up to 10 MB', () {
    expect(licenseFileRejection('pdf', 1000), isNull);
    expect(licenseFileRejection('png', maxLicenseBytes), isNull);
    expect(licenseFileRejection('docx', 1000), isNotNull);
    expect(licenseFileRejection('jpg', maxLicenseBytes + 1), isNotNull);
  });
}
