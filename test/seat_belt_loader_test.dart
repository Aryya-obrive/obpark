import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ob_park/widgets/seat_belt_loader.dart';

void main() {
  testWidgets('SeatBeltPainter renders key animation stills without error',
      (WidgetTester tester) async {
    const states = <SeatBeltState>[
      SeatBeltState(phase: SeatBeltPhase.idle, p: 0.0, r: 0.0),
      SeatBeltState(phase: SeatBeltPhase.pull, p: 0.5, r: 0.0),
      SeatBeltState(phase: SeatBeltPhase.pull, p: 1.1, r: 0.0),
      SeatBeltState(phase: SeatBeltPhase.pull, p: 0.8, locked: true),
      SeatBeltState(phase: SeatBeltPhase.refresh, p: 1.0, r: 0.1),
      SeatBeltState(phase: SeatBeltPhase.refresh, p: 1.0, r: 0.3),
      SeatBeltState(phase: SeatBeltPhase.refresh, p: 1.0, r: 0.5),
      SeatBeltState(phase: SeatBeltPhase.refresh, p: 1.0, r: 0.76),
      SeatBeltState(phase: SeatBeltPhase.refresh, p: 1.0, r: 0.9),
      SeatBeltState(phase: SeatBeltPhase.settle, p: 0.0, r: 1.0, settle: 0.4),
    ];

    for (final state in states) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 393,
                height: 122,
                child: CustomPaint(
                  painter: SeatBeltPainter(state: state),
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('SeatBeltRideHeader transitions to latched message at 75%+',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SeatBeltRideHeader(
            title: 'Buckled in, ride started',
            subtitle: 'Aryya • OB-1234',
            playOnMount: true,
          ),
        ),
      ),
    );

    // At start, status text indicates securing/buckling.
    expect(find.text('Securing your ride...'), findsOneWidget);

    // Advance past 75% latch click (1900ms * 0.80 = 1520ms).
    await tester.pump(const Duration(milliseconds: 1600));
    expect(find.text('Buckled in, ride started'), findsOneWidget);
    expect(find.text('Aryya • OB-1234'), findsOneWidget);

    // Finish full animation cleanly.
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('SeatBeltRideHeader autoDismiss hides after latching and marks onceKey played',
      (WidgetTester tester) async {
    SeatBeltRideHeader.resetPlayed();
    const key = 'test_once_trip_1';
    var dismissed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SeatBeltRideHeader(
            onceKey: key,
            title: 'Buckled in, ride started',
            playOnMount: true,
            autoDismiss: true,
            dismissDelay: const Duration(milliseconds: 500),
            onDismissed: () => dismissed = true,
          ),
        ),
      ),
    );

    expect(SeatBeltRideHeader.hasPlayed(key), isFalse);
    // Complete 1900ms buckle animation.
    await tester.pump(const Duration(milliseconds: 1950));
    expect(find.text('Buckled in, ride started'), findsOneWidget);
    expect(dismissed, isFalse);

    // Wait through 500ms hold delay + 440ms dismiss animation.
    await tester.pump(const Duration(milliseconds: 550));
    await tester.pumpAndSettle();

    expect(dismissed, isTrue);
    expect(SeatBeltRideHeader.hasPlayed(key), isTrue);
    expect(find.text('Buckled in, ride started'), findsNothing);
  });
}
