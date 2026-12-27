import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ob_park/Screens/homescreen/parking/BookingDurationScreen.dart';
import 'package:ob_park/Screens/homescreen/parking/ParkingLotScreen.dart';
import 'package:ob_park/Screens/homescreen/parking/TrackTimeScreen.dart';

void main() {
  testWidgets(
    'ParkingLotScreen renders 3D cars, opens Liquid Glass floor menu, and selects a bay',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ParkingLotScreen(
            parkingName: 'Phoenix Marketcity',
            ratePerHour: 60,
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(Image), findsWidgets);
      expect(find.text('Select an Available Spot'), findsOneWidget);

      await tester.tap(find.text('G1'));
      await tester.pump();
      expect(find.text('Selected Spot G1'), findsOneWidget);
      expect(find.text('₹60'), findsOneWidget);

      await tester.tap(find.text('Ground'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Select Floor'), findsOneWidget);
      expect(find.text('1st Floor'), findsOneWidget);
    },
  );

  testWidgets(
    'BookingDurationScreen renders 3D dial, updates total on drag, and opens car selector',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: BookingDurationScreen(
            selectedSpot: 'G23',
            floorLocation: 'Ground',
            startTime: '10:00 - 14:00',
            currentDate: '26, Dec 2026',
            ratePerHour: 50,
          ),
        ),
      );
      await tester.pump();

      expect(find.text('How Long Do you Stay?'), findsOneWidget);
      expect(find.text('₹150'), findsOneWidget);
      expect(find.text('BMW X3'), findsOneWidget);

      // Drag the right-side 3D dial vertically (centered >58% of 800px width) to change hours
      await tester.dragFrom(
        const Offset(620, 320),
        const Offset(0, -140),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('₹150'), findsNothing);

      // Open Liquid Glass vehicle selector menu
      await tester.tap(find.text('BMW X3'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Select Vehicle'), findsOneWidget);
      expect(find.text('Honda City'), findsOneWidget);
    },
  );

  testWidgets(
    'TrackTimeScreen renders 3D car countdown and Find My Vehicle glass popup',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: TrackTimeScreen(
              totalAmount: 150,
              selectedSpot: 'G23',
              floorLocation: 'Ground',
              startTime: '10:00',
              currentDate: '26, Dec 2026',
              selectedHours: 3,
              parkingName: 'Phoenix Marketcity',
              vehicleNumber: 'KA 05 AB 1234',
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(Image), findsOneWidget);
      expect(find.text('Remaining Parking Time'), findsOneWidget);
      expect(find.text('Phoenix Marketcity'), findsOneWidget);
      expect(find.text('₹150'), findsOneWidget);

      await tester.tap(find.text('Find My Vehicle'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Locate Your Vehicle'), findsOneWidget);
    },
  );
}
