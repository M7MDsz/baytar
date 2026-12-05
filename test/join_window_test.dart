import 'package:baytar/core/session.dart';
import 'package:baytar/features/consultation/join_window.dart';
import 'package:flutter_test/flutter_test.dart';

// US-14 (owner: 10 min before to 15 after) and US-19 (veterinarian: 15 before to 15 after).
void main() {
  final start = DateTime(2026, 10, 15, 18);

  test('owner can join from 10 minutes before until 15 minutes after the start', () {
    expect(canJoinNow(start, UserRole.owner, now: start.subtract(const Duration(minutes: 11))), isFalse);
    expect(canJoinNow(start, UserRole.owner, now: start.subtract(const Duration(minutes: 10))), isTrue);
    expect(canJoinNow(start, UserRole.owner, now: start.add(const Duration(minutes: 15))), isTrue);
    expect(canJoinNow(start, UserRole.owner, now: start.add(const Duration(minutes: 16))), isFalse);
  });

  test('veterinarian can join 15 minutes before the start', () {
    expect(canJoinNow(start, UserRole.vet, now: start.subtract(const Duration(minutes: 15))), isTrue);
    expect(canJoinNow(start, UserRole.vet, now: start.subtract(const Duration(minutes: 16))), isFalse);
  });

  test('someone who already joined can reconnect until the 30-minute slot ends (QA L-1)', () {
    final joined = start.add(const Duration(minutes: 2));
    for (final role in UserRole.values.where((r) => r != UserRole.admin)) {
      expect(canJoinNow(start, role, now: start.add(const Duration(minutes: 20)), joinedAt: joined), isTrue);
      expect(canJoinNow(start, role, now: start.add(const Duration(minutes: 29)), joinedAt: joined), isTrue);
      expect(canJoinNow(start, role, now: start.add(const Duration(minutes: 30)), joinedAt: joined), isFalse);
      // Not after the consultation was ended.
      expect(
        canJoinNow(start, role, now: start.add(const Duration(minutes: 20)), joinedAt: joined, endedAt: start.add(const Duration(minutes: 18))),
        isFalse,
      );
      // Never joined: the normal window applies.
      expect(canJoinNow(start, role, now: start.add(const Duration(minutes: 20))), isFalse);
    }
    expect(joinBlockedReason(start, UserRole.owner, now: start.add(const Duration(minutes: 20)), joinedAt: joined), isNull);
  });

  test('the blocked reason says whether it is too early or too late', () {
    expect(joinBlockedReason(start, UserRole.owner, now: start.subtract(const Duration(hours: 1))), 'too_early');
    expect(joinBlockedReason(start, UserRole.owner, now: start.add(const Duration(minutes: 20))), 'too_late');
    expect(joinBlockedReason(start, UserRole.owner, now: start), isNull);
  });
}
