import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ob_park/widgets/mechanic_torque_loader.dart';

void main() {
  testWidgets('TorqueWrenchPainter renders key animation stills without error',
      (WidgetTester tester) async {
    const states = <TorqueWrenchState>[
      TorqueWrenchState(phase: TorqueWrenchPhase.idle, p: 0.0, r: 0.0),
      TorqueWrenchState(phase: TorqueWrenchPhase.pull, p: 0.5, r: 0.0),
      TorqueWrenchState(phase: TorqueWrenchPhase.pull, p: 1.1, r: 0.0),
      TorqueWrenchState(phase: TorqueWrenchPhase.refresh, p: 1.0, r: 0.1),
      TorqueWrenchState(phase: TorqueWrenchPhase.refresh, p: 1.0, r: 0.3),
      TorqueWrenchState(phase: TorqueWrenchPhase.refresh, p: 1.0, r: 0.5),
      TorqueWrenchState(phase: TorqueWrenchPhase.refresh, p: 1.0, r: 0.76),
      TorqueWrenchState(phase: TorqueWrenchPhase.refresh, p: 1.0, r: 0.9),
      TorqueWrenchState(phase: TorqueWrenchPhase.settle, p: 0.0, r: 1.0, settle: 0.4),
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
                  painter: TorqueWrenchPainter(state: state),
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('MechanicTorqueHeader transitions to locked message at 75%+',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MechanicTorqueHeader(
            title: 'Torque locked, repair started',
            subtitle: 'Amit Kumar • OB-4321',
            playOnMount: true,
            autoDismiss: false,
          ),
        ),
      ),
    );

    expect(find.text('Setting up your mechanic...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1600));
    expect(find.text('Torque locked, repair started'), findsOneWidget);
    expect(find.text('Amit Kumar • OB-4321'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('MechanicTorqueHeader autoDismiss hides after locking and marks onceKey played',
      (WidgetTester tester) async {
    MechanicTorqueHeader.resetPlayed();
    const key = 'test_mech_once_1';
    var dismissed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MechanicTorqueHeader(
            onceKey: key,
            title: 'Torque locked, repair started',
            playOnMount: true,
            autoDismiss: true,
            dismissDelay: const Duration(milliseconds: 500),
            onDismissed: () => dismissed = true,
          ),
        ),
      ),
    );

    expect(MechanicTorqueHeader.hasPlayed(key), isFalse);
    await tester.pump(const Duration(milliseconds: 1950));
    expect(find.text('Torque locked, repair started'), findsOneWidget);
    expect(dismissed, isFalse);

    await tester.pump(const Duration(milliseconds: 550));
    await tester.pumpAndSettle();

    expect(dismissed, isTrue);
    expect(MechanicTorqueHeader.hasPlayed(key), isTrue);
    expect(find.text('Torque locked, repair started'), findsNothing);
  });
}
