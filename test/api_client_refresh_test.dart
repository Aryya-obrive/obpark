import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ob_park/data/services/api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ApiClient single-flight refresh & session clearing', () {
    test('concurrent ApiClient instances share a single-flight /auth/refresh lock', () async {
      SharedPreferences.setMockInitialValues({
        'isLoggedIn': true,
        'userId': 'user-1',
      });
      FlutterSecureStorage.setMockInitialValues({
        'accessToken': 'stale-access',
        'refreshToken': 'valid-refresh',
      });

      var refreshHits = 0;
      final refreshGate = Completer<void>();

      final client = MockClient((req) async {
        if (req.url.path == '/auth/refresh') {
          refreshHits++;
          await refreshGate.future;
          return http.Response(
            jsonEncode({
              'accessToken': 'fresh-access',
              'refreshToken': 'fresh-refresh',
            }),
            200,
          );
        }
        if (req.headers['Authorization'] == 'Bearer stale-access') {
          return http.Response('Unauthorized', 401);
        }
        expect(req.headers['Authorization'], 'Bearer fresh-access');
        return http.Response(jsonEncode({'ok': true}), 200);
      });

      final clientA = ApiClient(client: client);
      final clientB = ApiClient(client: client);

      final futures = Future.wait([
        clientA.get('/bookings/my'),
        clientB.get('/profile'),
      ]);

      // Give both concurrent requests time to hit 401 and enter refreshAccessToken
      await Future<void>.delayed(const Duration(milliseconds: 20));
      refreshGate.complete();

      final responses = await futures;
      expect(responses[0].statusCode, 200);
      expect(responses[1].statusCode, 200);
      expect(refreshHits, 1);
    });

    test('revoked /auth/refresh (401/403) calls clearSession()', () async {
      for (final statusCode in [401, 403]) {
        SharedPreferences.setMockInitialValues({
          'isLoggedIn': true,
          'userId': 'user-1',
          'cached_profile': '{"id":"user-1"}',
          'obpark_active_driver_trip_v1': '{"bookingId":"b1"}',
          'obpark_notifications_history_v1': '[{"id":"n1"}]',
          'saved_store_location': '{"city":"Bengaluru"}',
          'saved_store_addresses_list': '[{"city":"Bengaluru"}]',
          'obpark_store_wishlist': '[{"productId":"p1"}]',
        });
        FlutterSecureStorage.setMockInitialValues({
          'accessToken': 'stale-access',
          'refreshToken': 'revoked-refresh',
        });

        final client = MockClient((req) async {
          if (req.url.path == '/auth/refresh') {
            return http.Response(jsonEncode({'message': 'Revoked'}), statusCode);
          }
          return http.Response('Unauthorized', 401);
        });

        final apiClient = ApiClient(client: client);
        final refreshed = await apiClient.refreshAccessToken();

        expect(refreshed, isFalse);
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool('isLoggedIn'), isNull);
        expect(prefs.getString('userId'), isNull);
        expect(prefs.getString('cached_profile'), isNull);
        expect(prefs.getString('obpark_active_driver_trip_v1'), isNull);
        expect(prefs.getString('obpark_notifications_history_v1'), isNull);
        expect(prefs.getString('saved_store_location'), isNull);
        expect(prefs.getString('saved_store_addresses_list'), isNull);
        expect(prefs.getString('obpark_store_wishlist'), isNull);
        expect(await apiClient.getAccessToken(), isNull);
        expect(await apiClient.getRefreshToken(), isNull);
      }
    });
  });
}
