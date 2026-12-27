import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ob_park/Screens/homescreen/car_services/CarServicesFilterScreen.dart';
import 'package:ob_park/Screens/homescreen/car_services/FilteredCarServicesScreen.dart';
import 'package:ob_park/Screens/homescreen/insurance/InsuranceAllPlansScreen.dart';
import 'package:ob_park/Screens/homescreen/insurance/InsurancePolicyTypeScreen.dart';
import 'package:ob_park/Screens/homescreen/insurance/InsuranceQuotesScreen.dart';
import 'package:ob_park/Screens/homescreen/insurance/InsuranceVehicleDetailsScreen.dart';
import 'package:ob_park/Screens/homescreen/pucc/PuccBookingScreen.dart';
import 'package:ob_park/Screens/homescreen/pucc/PuccHistoryScreen.dart';
import 'package:ob_park/Screens/homescreen/vehicle_details/PlanSelectionScreen.dart';
import 'package:ob_park/Screens/homescreen/vehicle_details/PolicyHistoryScreen.dart';
import 'package:ob_park/data/models/rc_details_dto.dart';
import 'package:ob_park/providers/challan_provider.dart';
import 'package:ob_park/providers/pucc_provider.dart';
import 'package:ob_park/providers/vehicle_provider.dart';

class _StubVehicleNotifier extends VehicleNotifier {
  final RcDetailsDto _dto;
  _StubVehicleNotifier(this._dto);

  @override
  VehicleState build() => VehicleState(rcDetails: _dto);

  @override
  void reset() {}

  @override
  Future<bool> fetchRcDetails(String vehicleNumber) async {
    state = state.copyWith(rcDetails: _dto, isRcLoading: false);
    return true;
  }
}

RcDetailsDto _sampleRcDto() => RcDetailsDto(
      clientId: 'c1',
      rcNumber: 'TS09EQ1234',
      ownerName: 'Aarav Rao',
      ownerNumber: '1',
      registrationDate: '2022-04-10',
      registeredAt: 'Hyderabad Central RTA',
      vehicleCategory: 'LMV',
      vehicleCategoryDescription: 'Motor Car',
      chassisNumber: 'MAT123456789',
      engineNumber: 'ENG987654321',
      maker: 'TATA',
      model: 'NEXON',
      bodyType: 'SUV',
      fuelType: 'PETROL',
      color: 'White',
      cubicCapacity: '1199',
      insuranceCompany: 'Tata AIG',
      insurancePolicyNumber: 'POL-LIVE-9988',
      insuranceValidTill: '2028-04-09',
      manufacturingDate: '03/2022',
      normsType: 'BS6',
      rcStatus: 'ACTIVE',
      puccNumber: 'PUCC-TS-5566',
      puccValidTill: '2027-04-09',
      taxValidTill: '2037-04-09',
      fitnessValidTill: '2037-04-09',
      seatCapacity: '5',
    );

void main() {
  test('PuccHistoryNotifier and ChallanHistoryNotifier initialize empty', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(puccHistoryProvider), isEmpty);
    expect(container.read(challanHistoryProvider), isEmpty);
  });

  testWidgets(
    'Unbacked utility screens render honest empty states without fake records',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: InsuranceQuotesScreen(carNumber: 'TS09EQ1234')),
        ),
      );
      expect(find.text('No Live Insurer Quotes Available'), findsOneWidget);
      expect(find.text('Bajaj Allianz'), findsNothing);
      expect(find.text('HDFC ERGO'), findsNothing);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: InsuranceAllPlansScreen()),
        ),
      );
      expect(find.text('No Insurance Plans Available'), findsOneWidget);
      expect(find.text('ICICI Lombard'), findsNothing);

      await tester.pumpWidget(
        const MaterialApp(home: PuccBookingScreen(vehicleNumber: 'TS09EQ1234')),
      );
      expect(find.text('No Online PUC Centers Linked'), findsOneWidget);
      expect(find.text('Green Drive PUC Center'), findsNothing);

      await tester.pumpWidget(
        const MaterialApp(home: FilteredCarServicesScreen()),
      );
      expect(find.text('No Matching Workshops'), findsOneWidget);
      expect(find.text('QuickFix Auto Care'), findsNothing);

      await tester.pumpWidget(
        const MaterialApp(home: PlanSelectionScreen(carNumber: 'TS09EQ1234')),
      );
      expect(find.text('No Live Plans Available'), findsOneWidget);
      expect(find.text('Comprehensive Plan'), findsNothing);

      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: PuccHistoryScreen())),
      );
      expect(find.text('No PUC Records Yet'), findsOneWidget);
      expect(find.text('UP14G0987654321'), findsNothing);
    },
  );

  testWidgets(
    'InsuranceVehicleDetailsScreen and PolicyHistoryScreen display live RC data',
    (WidgetTester tester) async {
      final dto = _sampleRcDto();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            vehicleProvider.overrideWith(() => _StubVehicleNotifier(dto)),
          ],
          child: const MaterialApp(
            home: InsuranceVehicleDetailsScreen(carNumber: 'TS09EQ1234'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('TATA NEXON'), findsNWidgets(2));
      expect(find.text('Tata AIG'), findsOneWidget);
      expect(find.text('POL-LIVE-9988'), findsOneWidget);
      expect(find.text('Hyundai'), findsNothing);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            vehicleProvider.overrideWith(() => _StubVehicleNotifier(dto)),
          ],
          child: const MaterialApp(
            home: PolicyHistoryScreen(carNumber: 'TS09EQ1234'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tata AIG'), findsOneWidget);
      expect(find.text('Policy No.: POL-LIVE-9988'), findsOneWidget);
      expect(find.text('OBP/2024/567890'), findsNothing);
    },
  );

  testWidgets(
    'Anchored Liquid Glass menus open on filter and comparison controls',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: InsurancePolicyTypeScreen(carNumber: 'TS09EQ1234')),
      );
      await tester.tap(find.text('Compare Cover'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Policy Coverage Guide'), findsOneWidget);

      await tester.tap(find.text('Policy Coverage Guide'));
      await tester.pump();
      // Dismiss popup before mounting next screen
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          home: const CarServicesFilterScreen(),
        ),
      );
      final distFinder = find.text('Within 5 km');
      await tester.ensureVisible(distFinder);
      await tester.pumpAndSettle();
      await tester.tap(distFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Within 10 km'), findsOneWidget);
    },
  );
}
