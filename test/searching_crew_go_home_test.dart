import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ob_park/widgets/searching_crew_view.dart';

void main() {
  testWidgets(
    'SearchingCrewView renders Cancel Request and Go Home, and Go Home does not trigger Cancel',
    (WidgetTester tester) async {
      int cancelCalls = 0;
      int goHomeCalls = 0;
      int backCalls = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: SearchingCrewView(
            title: 'Finding Your Driver',
            statusText: 'Finding your driver nearby...',
            subtitle: 'Usually takes 15-45 seconds',
            icon: Icons.directions_car_rounded,
            locationLabel: 'Koramangala',
            dropoffLabel: 'MG Road',
            onBack: () => backCalls++,
            onCancel: () => cancelCalls++,
            onGoHome: () => goHomeCalls++,
          ),
        ),
      );

      await tester.pump();

      expect(find.text('Cancel Request'), findsOneWidget);
      expect(find.text('Go Home'), findsOneWidget);

      await tester.tap(find.text('Go Home'));
      await tester.pump();

      expect(goHomeCalls, 1);
      expect(cancelCalls, 0);

      await tester.tap(find.text('Cancel Request'));
      await tester.pump();

      expect(cancelCalls, 1);

      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pump();

      expect(backCalls, 1);
    },
  );
}
