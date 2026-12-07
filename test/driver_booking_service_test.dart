import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ob_park/data/services/api_client.dart';
import 'package:ob_park/data/services/driver_booking_service.dart';

class _TestApiClient extends ApiClient {
  final http.Client mockHttp;
  _TestApiClient(this.mockHttp) : super(client: mockHttp);

  @override
  Future<String?> getAccessToken() async => 'test-customer-token';
}

void main() {
  group('DriverBookingService Unit Tests', () {
    test('estimateFare posts DRIVER serviceType & coordinates and parses response', () async {
      late Map<String, dynamic> sentBody;
      final client = MockClient((req) async {
        expect(req.url.path, '/bookings/estimate');
        sentBody = jsonDecode(req.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'serviceType': 'DRIVER',
            'distanceKm': 12.4,
            'durationMinutes': 28,
            'standardFare': 286.0,
            'surgeMultiplier': 1.0,
            'estimatedFare': 286.0,
          }),
          200,
        );
      });

      final service = DriverBookingService(apiClient: _TestApiClient(client));
      final result = await service.estimateFare(
        pickupLat: 19.0596,
        pickupLng: 72.8295,
        dropoffLat: 19.0896,
        dropoffLng: 72.8656,
      );

      expect(sentBody['serviceType'], 'DRIVER');
      expect(sentBody['pickupLat'], 19.0596);
      expect(sentBody['dropoffLat'], 19.0896);
      expect(result.distanceKm, 12.4);
      expect(result.durationMinutes, 28);
      expect(result.estimatedFare, 286.0);
    });

    test('createBooking sends pickup & dropoff coordinates and parses startOtp', () async {
      late Map<String, dynamic> sentBody;
      final client = MockClient((req) async {
        expect(req.url.path, '/bookings/create');
        sentBody = jsonDecode(req.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'id': 'b-uuid-1',
              'bookingCode': 'OB-123456',
              'status': 'PENDING',
              'pickupAddress': 'Bandra West, Mumbai',
              'pickupLat': 19.0596,
              'pickupLng': 72.8295,
              'dropoffAddress': 'Airport T2, Mumbai',
              'dropoffLat': 19.0896,
              'dropoffLng': 72.8656,
              'estimatedFare': 286.0,
              'startOtp': '4821',
            },
          }),
          201,
        );
      });

      final service = DriverBookingService(apiClient: _TestApiClient(client));
      final created = await service.createBooking(
        pickupAddress: 'Bandra West, Mumbai',
        pickupLat: 19.0596,
        pickupLng: 72.8295,
        dropoffAddress: 'Airport T2, Mumbai',
        dropoffLat: 19.0896,
        dropoffLng: 72.8656,
      );

      expect(sentBody['serviceType'], 'DRIVER');
      expect(sentBody['pickupLat'], 19.0596);
      expect(sentBody['dropoffLng'], 72.8656);
      expect(created.id, 'b-uuid-1');
      expect(created.bookingCode, 'OB-123456');
      expect(created.startOtp, '4821');
    });

    test('getBookingById parses ACCEPTED booking with assigned OBCrew driver info', () async {
      final client = MockClient((req) async {
        expect(req.url.path, '/bookings/b-uuid-1');
        return http.Response(
          jsonEncode({
            'data': {
              'id': 'b-uuid-1',
              'bookingCode': 'OB-123456',
              'status': 'ACCEPTED',
              'pickupAddress': 'Bandra West, Mumbai',
              'estimatedFare': '286',
              'crewProfile': {
                'avgRating': 4.9,
                'user': {
                  'firstName': 'Rajesh',
                  'lastName': 'Sharma',
                  'phoneNumber': '+918753000825',
                },
              },
            },
          }),
          200,
        );
      });

      final service = DriverBookingService(apiClient: _TestApiClient(client));
      final booking = await service.getBookingById('b-uuid-1');

      expect(booking.status, 'ACCEPTED');
      expect(booking.crewName, 'Rajesh Sharma');
      expect(booking.crewPhone, '+918753000825');
      expect(booking.crewRating, 4.9);
      expect(booking.estimatedFare, 286.0);
    });

    test('rateBooking posts ratingStars and feedbackComment to /bookings/:id/rate', () async {
      late Map<String, dynamic> sentBody;
      final client = MockClient((req) async {
        expect(req.url.path, '/bookings/b-uuid-1/rate');
        sentBody = jsonDecode(req.body) as Map<String, dynamic>;
        return http.Response(jsonEncode({'success': true}), 200);
      });

      final service = DriverBookingService(apiClient: _TestApiClient(client));
      await service.rateBooking(
        bookingId: 'b-uuid-1',
        ratingStars: 5,
        feedbackComment: 'Smooth and punctual ride!',
      );

      expect(sentBody['ratingStars'], 5);
      expect(sentBody['feedbackComment'], 'Smooth and punctual ride!');
    });

    test('rateBooking rejects out-of-range stars before calling API', () async {
      var called = false;
      final client = MockClient((_) async {
        called = true;
        return http.Response('{}', 200);
      });

      final service = DriverBookingService(apiClient: _TestApiClient(client));
      await expectLater(
        () => service.rateBooking(bookingId: 'b-uuid-1', ratingStars: 6),
        throwsA(isA<DriverBookingException>()),
      );
      expect(called, isFalse);
    });

    test('fileIncident posts IncidentType apiValue and description to /bookings/:id/incident', () async {
      late Map<String, dynamic> sentBody;
      final client = MockClient((req) async {
        expect(req.url.path, '/bookings/b-uuid-1/incident');
        sentBody = jsonDecode(req.body) as Map<String, dynamic>;
        return http.Response(jsonEncode({'success': true}), 201);
      });

      final service = DriverBookingService(apiClient: _TestApiClient(client));
      await service.fileIncident(
        bookingId: 'b-uuid-1',
        type: IncidentType.safetyConcern,
        description: 'Driver took an unexpected detour.',
      );

      expect(sentBody['type'], 'SAFETY_CONCERN');
      expect(sentBody['description'], 'Driver took an unexpected detour.');
    });

    test('getBookingById resolves relative and absolute driver profileImage URLs', () async {
      final client = MockClient((req) async {
        return http.Response(
          jsonEncode({
            'data': {
              'id': 'b-uuid-2',
              'bookingCode': 'OB-654321',
              'status': 'ACCEPTED',
              'pickupAddress': 'Dibrugarh',
              'estimatedFare': 200,
              'crewProfile': {
                'avgRating': 4.8,
                'user': {
                  'firstName': 'Amit',
                  'lastName': 'Das',
                  'phoneNumber': '+918753000825',
                  'profileImage': '/uploads/profiles/driver-1.jpg',
                },
              },
            },
          }),
          200,
        );
      });

      final service = DriverBookingService(apiClient: _TestApiClient(client));
      final booking = await service.getBookingById('b-uuid-2');
      expect(
        booking.crewPhotoUrl,
        '${ApiClient.baseUrl}/uploads/profiles/driver-1.jpg',
      );
    });

    test('getActiveDriverBooking returns newest active DRIVER booking from /bookings/my', () async {
      final client = MockClient((req) async {
        expect(req.url.path, '/bookings/my');
        return http.Response(
          jsonEncode({
            'success': true,
            'data': [
              {
                'id': 'b-done',
                'bookingCode': 'OB-000001',
                'serviceType': 'DRIVER',
                'status': 'COMPLETED',
                'pickupAddress': 'Old Trip',
                'estimatedFare': 150,
              },
              {
                'id': 'b-active',
                'bookingCode': 'OB-000002',
                'serviceType': 'DRIVER',
                'status': 'IN_PROGRESS',
                'pickupAddress': 'Dibrugarh',
                'estimatedFare': 220,
              },
            ],
          }),
          200,
        );
      });

      final service = DriverBookingService(apiClient: _TestApiClient(client));
      final active = await service.getActiveDriverBooking();
      expect(active, isNotNull);
      expect(active!.id, 'b-active');
      expect(active.status, 'IN_PROGRESS');
    });

    test('initiateBookingPayment and verifyBookingPayment hit Razorpay booking endpoints', () async {
      final client = MockClient((req) async {
        if (req.url.path == '/bookings/b-1/payment/initiate') {
          return http.Response(
            jsonEncode({
              'orderId': 'order_RZP456',
              'amount': 28600,
              'currency': 'INR',
              'keyId': 'rzp_test_123',
            }),
            200,
          );
        }
        if (req.url.path == '/bookings/b-1/payment/verify') {
          final body = jsonDecode(req.body) as Map<String, dynamic>;
          expect(body['razorpayOrderId'], 'order_RZP456');
          expect(body['razorpayPaymentId'], 'pay_RZP123');
          expect(body['razorpaySignature'], 'sig_abc');
          return http.Response(jsonEncode({'status': 'PAID'}), 200);
        }
        return http.Response('{}', 404);
      });

      final service = DriverBookingService(apiClient: _TestApiClient(client));
      final init = await service.initiateBookingPayment('b-1');
      expect(init.orderId, 'order_RZP456');
      expect(init.amount, 28600);
      expect(init.keyId, 'rzp_test_123');

      await service.verifyBookingPayment(
        bookingId: 'b-1',
        razorpayOrderId: 'order_RZP456',
        razorpayPaymentId: 'pay_RZP123',
        razorpaySignature: 'sig_abc',
      );
    });
  });
}
