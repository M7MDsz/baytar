import 'package:baytar/core/navigation.dart';
import 'package:baytar/features/consultation/consultation_room_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

// When the veterinarian ends the consultation, the owner is told so, the room closes, the appointment page
// reloads and the outcome opens.
void main() {
  testWidgets('the owner sees that the vet ended it, and only one way on: the outcome', (tester) async {
    var closed = false;
    await tester.pumpWidget(MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async {
                  await showVetEndedDialog(context);
                  closed = true;
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('أنهى الطبيب الاستشارة'), findsOneWidget);
    expect(find.textContaining('صفحة النتيجة'), findsOneWidget);

    // Tapping outside or going back does not hide it.
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    await navigator.maybePop();
    await tester.pumpAndSettle();
    expect(find.text('أنهى الطبيب الاستشارة'), findsOneWidget);
    expect(closed, isFalse);

    await tester.tap(find.text('عرض نتيجة الاستشارة'));
    await tester.pumpAndSettle();
    expect(find.text('أنهى الطبيب الاستشارة'), findsNothing);
    expect(closed, isTrue);
  });

  testWidgets('leaving the room with the ended result reloads the appointment page and opens the outcome', (tester) async {
    var loads = 0;
    final router = GoRouter(initialLocation: '/appointments/a1', routes: [
      GoRoute(
        path: '/appointments/:id',
        builder: (context, s) => _Appointment(onLoad: () => loads++),
      ),
      GoRoute(
        path: '/consultation/:id',
        builder: (context, s) => Scaffold(
          body: TextButton(
            onPressed: () => context.leave(ownerOutcomePath('a1'), consultationEndedResult),
            child: const Text('vet ended'),
          ),
        ),
      ),
      GoRoute(path: '/outcomes/:id', builder: (context, s) => Scaffold(body: Text('outcome ${s.pathParameters['id']}'))),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    expect(loads, 1);

    await tester.tap(find.text('join'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('vet ended'));
    await tester.pumpAndSettle();

    expect(find.text('outcome a1'), findsOneWidget);
    expect(loads, 2);
    // Back from the outcome lands on the reloaded appointment page.
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('join'), findsOneWidget);
  });
}

/// Stands in for the appointment page: Join awaits the room, then reloads and opens the outcome when it ended.
class _Appointment extends StatefulWidget {
  const _Appointment({required this.onLoad});

  final VoidCallback onLoad;

  @override
  State<_Appointment> createState() => _AppointmentState();
}

class _AppointmentState extends State<_Appointment> {
  @override
  void initState() {
    super.initState();
    widget.onLoad();
  }

  Future<void> _join() async {
    final result = await context.push<String>('/consultation/a1');
    if (!mounted) return;
    setState(widget.onLoad);
    if (result == consultationEndedResult) context.push(ownerOutcomePath('a1'));
  }

  @override
  Widget build(BuildContext context) => Scaffold(body: TextButton(onPressed: _join, child: const Text('join')));
}
