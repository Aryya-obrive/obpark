import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ob_park/data/services/api_client.dart';
import 'package:ob_park/data/services/customer_garage_service.dart';
import 'package:ob_park/data/services/media_upload_service.dart';
import 'package:ob_park/data/services/user_remote_service.dart';
import 'package:ob_park/providers/notification_provider.dart';
import 'package:ob_park/services/notification_service.dart';
import 'package:ob_park/services/notification_socket_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestApiClient extends ApiClient {
  _TestApiClient(http.Client mockHttp) : super(client: mockHttp);

  @override
  Future<String?> getAccessToken() async => 'test-customer-token';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Phase 6 Part 6A: Profile Phone & Email OTP APIs', () {
    test('sendPhoneOtp and verifyAndUpdatePhone support WHATSAPP and FIREBASE', () async {
      final calls = <String, Map<String, dynamic>>{};
      final client = MockClient((req) async {
        calls['${req.method} ${req.url.path}'] =
            jsonDecode(req.body) as Map<String, dynamic>;
        return http.Response(jsonEncode({'success': true}), 200);
      });

      final service = UserRemoteService(apiClient: _TestApiClient(client));
      final sendErr = await service.sendPhoneOtp(
        newPhoneNumber: '+919876543210',
        channel: 'WHATSAPP',
      );
      expect(sendErr, isNull);
      expect(calls['POST /profile/phone/send-otp']?['channel'], 'WHATSAPP');

      final waErr = await service.verifyAndUpdatePhone(
        newPhoneNumber: '+919876543210',
        channel: 'WHATSAPP',
        otp: '482910',
      );
      expect(waErr, isNull);
      expect(calls['PATCH /profile/phone']?['otp'], '482910');

      final fbErr = await service.verifyAndUpdatePhone(
        newPhoneNumber: '+919876543210',
        channel: 'FIREBASE',
        firebaseIdToken: 'firebase-id-token',
      );
      expect(fbErr, isNull);
      expect(
        calls['PATCH /profile/phone']?['firebaseIdToken'],
        'firebase-id-token',
      );
    });

    test('sendEmailOtp returns backend 409 message and verifyAndUpdateEmail succeeds', () async {
      final client = MockClient((req) async {
        if (req.url.path == '/profile/email/send-otp') {
          final body = jsonDecode(req.body) as Map<String, dynamic>;
          if (body['newEmail'] == 'taken@obpark.in') {
            return http.Response(
              jsonEncode({'message': 'Email already in use'}),
              409,
            );
          }
          return http.Response(jsonEncode({'success': true}), 201);
        }
        if (req.url.path == '/profile/email' && req.method == 'PATCH') {
          final body = jsonDecode(req.body) as Map<String, dynamic>;
          expect(body['newEmail'], 'user.new@obpark.in');
          expect(body['otp'], '482910');
          return http.Response(jsonEncode({'success': true}), 200);
        }
        return http.Response('{}', 404);
      });

      final service = UserRemoteService(apiClient: _TestApiClient(client));
      expect(
        await service.sendEmailOtp(newEmail: 'taken@obpark.in'),
        'Email already in use',
      );
      expect(await service.sendEmailOtp(newEmail: 'user.new@obpark.in'), isNull);
      expect(
        await service.verifyAndUpdateEmail(
          newEmail: 'user.new@obpark.in',
          otp: '482910',
        ),
        isNull,
      );
    });
  });

  group('Phase 6 Part 6B: Notification Inbox & Socket Alerts', () {
    test('NotificationService parses /notifications, unread-count, read, read-all', () async {
      final client = MockClient((req) async {
        if (req.url.path == '/notifications' && req.method == 'GET') {
          return http.Response(
            jsonEncode({
              'data': [
                {
                  'id': 'n-1',
                  'title': 'Repair Quote Sent',
                  'message': 'Approval OTP: 9134',
                  'isRead': false,
                  'type': 'booking',
                  'createdAt': '2026-12-03T12:00:00.000Z',
                },
              ],
            }),
            200,
          );
        }
        if (req.url.path == '/notifications/unread-count') {
          return http.Response(jsonEncode({'unreadCount': 3}), 200);
        }
        if (req.url.path == '/notifications/n-1/read' && req.method == 'PATCH') {
          return http.Response(jsonEncode({'success': true}), 200);
        }
        if (req.url.path == '/notifications/read-all' && req.method == 'PATCH') {
          return http.Response(jsonEncode({'success': true}), 200);
        }
        return http.Response('{}', 404);
      });

      final service = NotificationService.withClient(_TestApiClient(client));
      final items = await service.fetchServerNotifications();
      expect(items, isNotNull);
      expect(items!.first.id, 'n-1');
      expect(items.first.description, 'Approval OTP: 9134');

      expect(await service.fetchUnreadCount(), 3);
      expect(await service.markServerNotificationRead('n-1'), isTrue);
      expect(await service.markAllServerNotificationsRead(), isTrue);
    });

    test('NotificationSocketService persists notification:alert payloads', () async {
      SharedPreferences.setMockInitialValues({});
      await NotificationSocketService.instance.handleAlertPayload(
        {
          'type': 'BOOKING_ACCEPTED',
          'title': 'Mechanic Assigned!',
          'message': 'Ravi is on the way',
          'data': {'bookingId': 'book-99'},
          'timestamp': '2026-12-03T12:05:00.000Z',
        },
        showLocalPopup: false,
      );

      final saved = await NotificationStorage.loadAll();
      expect(saved, isNotEmpty);
      expect(saved.first.title, 'Mechanic Assigned!');
      expect(saved.first.type, 'booking');
    });
  });

  group('Phase 6 Part 6C: Media Upload & Vehicle Edit', () {
    test('MediaUploadService.extractPublicUrl handles publicUrl and relative paths', () {
      expect(
        MediaUploadService.extractPublicUrl(
          jsonEncode({
            'success': true,
            'url': '/uploads/general/photo.jpg',
            'publicUrl': 'https://ob-park-backend.onrender.com/uploads/general/photo.jpg',
          }),
        ),
        'https://ob-park-backend.onrender.com/uploads/general/photo.jpg',
      );
      expect(
        MediaUploadService.extractPublicUrl(
          jsonEncode({'url': '/uploads/general/a.png'}),
          baseUrl: 'https://ob-park-backend.onrender.com',
        ),
        'https://ob-park-backend.onrender.com/uploads/general/a.png',
      );
    });

    test('CustomerGarageService.updateVehicle hits PATCH /customer/vehicles/:id', () async {
      late Map<String, dynamic> sentBody;
      final client = MockClient((req) async {
        expect(req.method, 'PATCH');
        expect(req.url.path, '/customer/vehicles/veh-1');
        sentBody = jsonDecode(req.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'id': 'veh-1',
            'registrationNumber': 'KA05AB9999',
            'maker': 'Honda',
            'model': 'Elevate',
            'isDefault': true,
          }),
          200,
        );
      });

      final service = CustomerGarageService(apiClient: _TestApiClient(client));
      final updated = await service.updateVehicle(
        vehicleId: 'veh-1',
        registrationNumber: 'ka05 ab 9999',
        maker: 'Honda',
        model: 'Elevate',
      );

      expect(sentBody['registrationNumber'], 'KA05AB9999');
      expect(sentBody['model'], 'Elevate');
      expect(updated.model, 'Elevate');
    });
  });
}
