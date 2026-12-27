import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ob_park/Screens/homescreen/ev_station/EvBookingScreen.dart';
import 'package:ob_park/Screens/homescreen/ev_station/EvChargingProgressScreen.dart';
import 'package:ob_park/Screens/homescreen/ev_station/EvFiltersScreen.dart';
import 'package:ob_park/Screens/homescreen/ev_station/EvHistoryScreen.dart';
import 'package:ob_park/Screens/homescreen/ev_station/EvStationDetailsScreen.dart';
import 'package:ob_park/models/EvStationModel.dart';
import 'package:ob_park/providers/ev_provider.dart';
import 'package:ob_park/services/google_maps_service.dart';

EvStationModel _sampleLiveStation() {
  final place = NearbyPlace.fromNewApi({
    'id': 'ChIJ_live_ev_01',
    'displayName': {'text': 'Zeon Fast Charger - HSR'},
    'formattedAddress': '27th Main Rd, HSR Layout, Bengaluru',
    'location': {'latitude': 12.9121, 'longitude': 77.6446},
    'rating': 4.6,
    'regularOpeningHours': {'openNow': true},
    'types': ['electric_vehicle_charging_station'],
    'evChargeOptions': {
      'connectorCount': 4,
      'connectorAggregation': [
        {
          'type': 'EV_CONNECTOR_TYPE_CCS_COMBO_2',
          'maxChargeRateKw': 60,
          'count': 2,
          'availableCount': 2,
        },
        {
          'type': 'EV_CONNECTOR_TYPE_TYPE_2',
          'maxChargeRateKw': 22,
          'count': 2,
          'availableCount': 1,
        },
      ],
    },
  });
  return EvStationModel.fromNearbyPlace(
    place,
    userLat: 12.9200,
    userLng: 77.6400,
  );
}

void main() {
  test('NearbyPlace & EvStationModel parse live Places API evChargeOptions', () {
    final station = _sampleLiveStation();

    expect(station.placeId, 'ChIJ_live_ev_01');
    expect(station.name, 'Zeon Fast Charger - HSR');
    expect(station.rating, 4.6);
    expect(station.isOpen, isTrue);
    expect(station.connectorTypes, containsAll(['CCS 2', 'Type 2']));
    expect(station.maxPowerKw, 60.0);
    expect(station.totalSlots, 4);
    expect(station.availableSlots, 3);
    expect(station.tariffLabel, 'Per station tariff');
    expect(station.toNearbyPlace().placeId, 'ChIJ_live_ev_01');
  });

  test('EvHistoryNotifier initializes empty without fake rows', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(evHistoryProvider), isEmpty);
    container.read(evHistoryProvider.notifier).addSession(
          const EvSessionRecord(
            sessionId: 'EV-101',
            stationName: 'Zeon Fast Charger - HSR',
            dateTime: '27 Dec 2026, 12:00 PM',
            durationText: '00:15:00',
            energyKwh: 12.5,
            cost: 0,
            status: 'Completed',
          ),
        );
    expect(container.read(evHistoryProvider).length, 1);
  });

  testWidgets(
    'EvStationDetailsScreen shows live connectors and Liquid Glass station popup',
    (WidgetTester tester) async {
      final station = _sampleLiveStation();
      await tester.pumpWidget(
        MaterialApp(home: EvStationDetailsScreen(station: station)),
      );
      await tester.pump();

      expect(find.text('Zeon Fast Charger - HSR'), findsOneWidget);
      expect(find.text('CCS 2'), findsOneWidget);
      expect(find.text('Type 2'), findsOneWidget);
      expect(find.text('2/2 Free'), findsOneWidget);
      expect(find.text('Directions'), findsOneWidget);

      await tester.tap(find.text('Station & Tariff Details'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.textContaining('Coordinates:'), findsOneWidget);
    },
  );

  testWidgets(
    'EvBookingScreen renders today date, Per station tariff, and More Slots popup',
    (WidgetTester tester) async {
      final station = _sampleLiveStation();
      await tester.pumpWidget(
        MaterialApp(home: EvBookingScreen(station: station)),
      );
      await tester.pump();

      expect(find.text('12 May 2025'), findsNothing);
      expect(find.text('Per station tariff'), findsOneWidget);
      expect(find.text('CCS 2 (60 kW)'), findsOneWidget);

      await tester.tap(find.text('More Slots'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('All Upcoming Slots'), findsOneWidget);
    },
  );

  testWidgets(
    'EvChargingProgressScreen ticks elapsed timer and EvHistoryScreen shows empty state',
    (WidgetTester tester) async {
      final station = _sampleLiveStation();
      await tester.pumpWidget(
        MaterialApp(
          home: EvChargingProgressScreen(
            station: station,
            amount: 0,
            powerKw: 60,
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('00:02'), findsOneWidget);
      expect(find.text('60 kW'), findsOneWidget);

      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: EvHistoryScreen())),
      );
      expect(find.text('No All Sessions'), findsOneWidget);
      expect(find.text('Phoenix Marketcity'), findsNothing);

      await tester.pumpWidget(
        const MaterialApp(home: EvFiltersScreen()),
      );
      final connFinder = find.text('Connector Type');
      await tester.ensureVisible(connFinder);
      await tester.pumpAndSettle();
      await tester.tap(connFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('CHAdeMO'), findsOneWidget);
    },
  );
}
