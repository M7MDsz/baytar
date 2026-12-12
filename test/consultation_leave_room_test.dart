import 'package:baytar/features/consultation/consultation_api.dart';
import 'package:flutter_test/flutter_test.dart';

// Leaving the video room: a room that never connected (entry refused, too early) must not wait on LiveKit, and a
// failure while leaving must not escape as an uncaught error after the page is gone.
void main() {
  test('a room that never started is not disconnected', () async {
    var calls = 0;
    await leaveRoom(started: false, disconnect: () async => calls++);
    expect(calls, 0);
  });

  test('a started room is disconnected', () async {
    var calls = 0;
    await leaveRoom(started: true, disconnect: () async => calls++);
    expect(calls, 1);
  });

  test("LiveKit's timeout while leaving does not escape", () async {
    await expectLater(
      leaveRoom(started: true, disconnect: () => Future<void>.error(Exception('Timeout'))),
      completes,
    );
  });
}
