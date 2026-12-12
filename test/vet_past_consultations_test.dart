import 'package:baytar/core/widgets.dart';
import 'package:baytar/features/vet_appointments/vet_appointment.dart';
import 'package:baytar/features/vet_appointments/vet_appointments_screen.dart';
import 'package:flutter_test/flutter_test.dart';

// The veterinarian's Past tab: finished consultations stay listed and say how they finished.
void main() {
  VetAppointment row({String status = 'booked', String? noShowBy, String? endedAt, String startsAt = '2026-12-12T10:00:00Z'}) =>
      VetAppointment.fromMap({
        'appointment_id': 'a1',
        'case_id': 'c1',
        'starts_at': startsAt,
        'animal_name': 'Luna',
        'species': 'cat',
        'owner_first_name': 'Sara',
        'status': status,
        'no_show_by': noShowBy,
        'ended_at': endedAt,
      });

  test('a past row keeps its case and says how it finished', () {
    final done = row(status: 'completed', endedAt: '2026-12-12T10:20:00Z');
    expect(done.caseId, 'c1');
    expect(done.pastStatusLabel, 'مكتملة');
    expect(pastTone(done), Tone.brand);

    expect(row(status: 'missed', noShowBy: 'owner').pastStatusLabel, 'لم يحضر المالك');
    expect(row(status: 'missed', noShowBy: 'vet').pastStatusLabel, 'لم تنضم');
    expect(pastTone(row(status: 'missed', noShowBy: 'vet')), Tone.danger);
    expect(row().pastStatusLabel, 'انتهت');
  });

  test('upcoming means booked, not ended and inside its 30 minutes', () {
    final start = DateTime.parse('2026-12-12T10:00:00Z').toLocal();
    expect(row().isUpcomingAt(start.add(const Duration(minutes: 29))), isTrue);
    expect(row().isUpcomingAt(start.add(const Duration(minutes: 30))), isFalse);
    expect(row(endedAt: '2026-12-12T10:10:00Z').isUpcomingAt(start.add(const Duration(minutes: 11))), isFalse);
    expect(row(status: 'completed').isUpcomingAt(start), isFalse);
  });

  test('upcoming rows without a status still read as booked', () {
    final a = VetAppointment.fromMap({
      'appointment_id': 'a2',
      'case_id': 'c2',
      'starts_at': '2026-12-12T10:00:00Z',
      'animal_name': 'Rex',
      'species': 'dog',
      'owner_first_name': 'Ali',
    });
    expect(a.status, 'booked');
    expect(a.endedAt, isNull);
  });
}
