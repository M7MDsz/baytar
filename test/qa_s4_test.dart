import 'package:baytar/features/booking/booking_screen.dart';
import 'package:baytar/features/booking/owner_appointment.dart';
import 'package:flutter_test/flutter_test.dart';

OwnerAppointment _at(DateTime startsAt) => OwnerAppointment(
      id: 'a',
      caseId: 'c',
      animalName: 'Luna',
      vetId: 'v',
      vetName: 'Dr',
      startsAt: startsAt,
      status: 'booked',
      hasOutcome: false,
    );

// Fixes from the Sprint 4 QA pass (5 Dec) in screens from before Sprint 4.
void main() {
  test('an appointment whose time has come reads «جارية الآن», not «قادم»', () {
    final now = DateTime.now();
    expect(_at(now.add(const Duration(hours: 2))).statusLabel, 'قادم');
    expect(_at(now.subtract(const Duration(minutes: 18))).statusLabel, 'جارية الآن');
    expect(_at(now.subtract(const Duration(hours: 2))).statusLabel, 'انتهى');
  });

  test('booking again after a missed consultation carries its case', () {
    final path = Uri.parse(bookingPath('v1', vetName: 'سارة', caseId: 'c9'));
    expect(path.path, '/book/v1');
    expect(path.queryParameters, {'name': 'سارة', 'case': 'c9'});
    expect(bookingPath('v1'), '/book/v1');
  });
}
