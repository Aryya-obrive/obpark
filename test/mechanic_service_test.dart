import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ob_park/data/services/active_driver_trip_store.dart';
import 'package:ob_park/data/services/api_client.dart';
import 'package:ob_park/data/services/driver_booking_service.dart';
import 'package:ob_park/data/services/mechanic_service.dart';

class _TestApiClient extends ApiClient {
  _TestApiClient(http.Client mockHttp) : super(client: mockHttp);

  @override
  Future<String?> getAccessToken() async => 'test-customer-token';
}

void main() {
  group('MechanicService Unit Tests', () {
    test('findNearbyMechanics queries /mechanic/dispatch/candidates and parses list', () async {
      final client = MockClient((req) async {
        expect(req.url.path, '/mechanic/dispatch/candidates');
        expect(req.url.queryParameters['latitude'], '27.45');
        expect(req.url.queryParameters['longitude'], '94.89');
        expect(req.url.queryParameters['radiusKm'], '10.0');
        return http.Response(
          jsonEncode([
            {'crewId': 'mech-1', 'distanceKm': 1.8, 'name': 'Raju Mechanic'},
          ]),
          200,
        );
      });

      final service = MechanicService(apiClient: _TestApiClient(client));
      final list = await service.findNearbyMechanics(latitude: 27.45, longitude: 94.89);
      expect(list.length, 1);
      expect(list.first.crewId, 'mech-1');
      expect(list.first.distanceKm, 1.8);
    });

    test('createBreakdownRequest posts symptom enum and description to /mechanic/intake/request', () async {
      late Map<String, dynamic> sentBody;
      final client = MockClient((req) async {
        expect(req.url.path, '/mechanic/intake/request');
        sentBody = jsonDecode(req.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'data': {
              'id': 'mech-book-1',
              'bookingCode': 'OB-991122',
              'serviceType': 'MECHANIC',
              'status': 'PENDING',
              'pickupAddress': 'Sector 128',
              'estimatedFare': 250,
            },
          }),
          201,
        );
      });

      final service = MechanicService(apiClient: _TestApiClient(client));
      final created = await service.createBreakdownRequest(
        pickupAddress: 'Sector 128',
        pickupLat: 28.53,
        pickupLng: 77.39,
        issueSymptom: MechanicIssueSymptom.wontStart,
        customerProblemDesc: 'Clicking noise on ignition',
        vehicleModelInfo: 'Hyundai Creta',
      );
      expect(sentBody['issueSymptom'], 'WONT_START');
      expect(created.id, 'mech-book-1');
    });

    test('approveQuote, rejectQuote, getWarranty, and claimWarranty hit exact endpoints', () async {
      final client = MockClient((req) async {
        if (req.url.path == '/mechanic/quote/b-1/approve') {
          final body = jsonDecode(req.body) as Map<String, dynamic>;
          expect(body['approvalOtp'], '7219');
          return http.Response(jsonEncode({'success': true}), 200);
        }
        if (req.url.path == '/mechanic/quote/b-2/approve') {
          final body = jsonDecode(req.body) as Map<String, dynamic>;
          expect(body.containsKey('approvalOtp'), isFalse);
          return http.Response(jsonEncode({'success': true}), 200);
        }
        if (req.url.path == '/mechanic/quote/b-1/reject') {
          final body = jsonDecode(req.body) as Map<String, dynamic>;
          expect(body['rejectionReason'], 'Too expensive');
          return http.Response(jsonEncode({'success': true}), 200);
        }
        if (req.url.path == '/mechanic/warranty/b-1' && req.method == 'GET') {
          return http.Response(
            jsonEncode({'status': 'ACTIVE', 'expiresAt': '2026-12-09'}),
            200,
          );
        }
        if (req.url.path == '/mechanic/warranty/b-1/claim' && req.method == 'POST') {
          final body = jsonDecode(req.body) as Map<String, dynamic>;
          expect(body['claimReason'], 'Battery loose again');
          return http.Response(jsonEncode({'success': true}), 201);
        }
        return http.Response('{}', 404);
      });

      final service = MechanicService(apiClient: _TestApiClient(client));
      await service.approveQuote(bookingId: 'b-1', approvalOtp: '7219');
      await service.approveQuote(bookingId: 'b-2');
      await service.approveQuote(bookingId: 'b-2', approvalOtp: '  ');
      await service.rejectQuote(bookingId: 'b-1', rejectionReason: 'Too expensive');
      final warranty = await service.getWarranty('b-1');
      expect(warranty.status, 'ACTIVE');
      await service.claimWarranty(bookingId: 'b-1', claimReason: 'Battery loose again');
    });

    test('ActiveDriverTrip preserves serviceType MECHANIC across JSON round-trip', () {
      final booking = CustomerBookingResult.fromJson({
        'id': 'mech-job-99',
        'bookingCode': 'OBM-99',
        'serviceType': 'MECHANIC',
        'status': 'ACCEPTED',
        'pickupAddress': 'Dibrugarh Town',
        'pickupLat': 27.4728,
        'pickupLng': 94.9120,
        'startOtp': '3070',
        'estimatedFare': 499,
        'crewProfile': {
          'rating': 4.9,
          'user': {'firstName': 'Raju', 'lastName': 'Das', 'phone': '+919999988888'},
        },
      });

      final trip = ActiveDriverTrip.fromBooking(booking);
      expect(trip.serviceType, 'MECHANIC');
      expect(trip.driverName, 'Raju Das');
      expect(trip.pickupLat, 27.4728);
      expect(trip.pickupLng, 94.9120);

      final restored = ActiveDriverTrip.fromJson(trip.toJson());
      expect(restored.serviceType, 'MECHANIC');
      expect(restored.bookingId, 'mech-job-99');
      expect(restored.driverName, 'Raju Das');
      expect(restored.startOtp, '3070');
    });

    test('getActiveCrewBooking returns active MECHANIC booking from /bookings/my', () async {
      final client = MockClient((req) async {
        expect(req.url.path, '/bookings/my');
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id': 'mech-active-1',
                'bookingCode': 'OBM-01',
                'serviceType': 'MECHANIC',
                'status': 'ACCEPTED',
                'pickupAddress': 'Assam Medical College',
                'pickupLat': 27.48,
                'pickupLng': 94.91,
                'startOtp': '3070',
                'estimatedFare': 399,
                'crewProfile': {
                  'user': {'firstName': 'Vikram', 'lastName': 'Sharma'},
                },
              },
            ],
          }),
          200,
        );
      });

      final service = DriverBookingService(apiClient: _TestApiClient(client));
      final active = await service.getActiveCrewBooking();
      expect(active, isNotNull);
      expect(active!.id, 'mech-active-1');
      expect(active.serviceType, 'MECHANIC');
      expect(active.crewName, 'Vikram Sharma');
    });

    test('MechanicQuoteDto parses itemized parts/labor breakdown and approvalOtp', () {
      final quote = MechanicQuoteDto.fromJson({
        'data': {
          'status': 'PENDING_APPROVAL',
          'approvalOtp': '4821',
          'totalAmount': 1650,
          'parts': [
            {'name': 'Battery Terminal', 'quantity': 1, 'unitPrice': 850, 'totalPrice': 850},
          ],
          'labor': [
            {'name': 'Diagnostic & Replacement', 'quantity': 1, 'unitPrice': 800, 'totalPrice': 800},
          ],
        },
      });

      expect(quote.status, 'PENDING_APPROVAL');
      expect(quote.approvalOtp, '4821');
      expect(quote.totalAmount, 1650);
      expect(quote.items, hasLength(2));
      expect(quote.items.first.name, 'Battery Terminal');
      expect(quote.items.last.totalPrice, 800);
    });

    test('CustomerBookingResult parses crewLat, crewLng, and approvalOtp', () {
      final booking = CustomerBookingResult.fromJson({
        'id': 'mech-22',
        'bookingCode': 'OB-MECH-20261203-0022',
        'serviceType': 'MECHANIC',
        'status': 'IN_PROGRESS',
        'pickupAddress': 'Test Road',
        'approvalOtp': '9134',
        'crewProfile': {
          'currentLat': 27.4750,
          'currentLng': 94.9150,
          'user': {'firstName': 'Arjun', 'lastName': 'Patel'},
        },
      });

      expect(booking.crewLat, 27.4750);
      expect(booking.crewLng, 94.9150);
      expect(booking.approvalOtp, '9134');
      expect(booking.crewName, 'Arjun Patel');
    });

    test('getActiveCrewBooking recovers PENDING booking when no assigned booking exists and ignores CANCELLED', () async {
      final client = MockClient((req) async {
        expect(req.url.path, '/bookings/my');
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id': 'cancelled-1',
                'bookingCode': 'OB-MECH-0000',
                'serviceType': 'MECHANIC',
                'status': 'CANCELLED',
                'pickupAddress': 'Closed Test Road',
                'estimatedFare': 399,
              },
              {
                'id': 'pending-1',
                'bookingCode': 'OB-MECH-0001',
                'serviceType': 'MECHANIC',
                'status': 'PENDING',
                'pickupAddress': 'Pending Test Road',
                'estimatedFare': 399,
              },
            ],
          }),
          200,
        );
      });

      final service = DriverBookingService(apiClient: _TestApiClient(client));
      final active = await service.getActiveCrewBooking();
      expect(active, isNotNull);
      expect(active!.id, 'pending-1');
      expect(active.status, 'PENDING');
    });
  });
}
