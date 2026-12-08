import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ob_park/services/google_maps_service.dart';

void main() {
  group('GoogleMapsService OSRM getRoute Unit Tests', () {
    test('getRoute uses obpark-maps /routing/directions and converts GeoJSON [lng, lat] to LatLng(lat, lng)', () async {
      final calledUris = <Uri>[];

      final client = MockClient((req) async {
        calledUris.add(req.url);
        expect(req.method, 'GET');
        expect(req.url.host, 'maps.obpark.in');
        expect(req.url.path, '/routing/directions');
        expect(req.headers['Authorization'], 'Bearer test-jwt-token');
        expect(req.url.queryParameters, {
          'originLat': '28.6315',
          'originLng': '77.2167',
          'destLat': '28.5562',
          'destLng': '77.1',
        });

        return http.Response(
          jsonEncode({
            'status': 'success',
            'cached': true,
            'isFallback': false,
            'distanceMeters': 18500.4,
            'distanceKm': 18.5,
            'durationSeconds': 2100,
            'durationMinutes': 35,
            'geometry': {
              'type': 'LineString',
              'coordinates': [
                [77.2167, 28.6315],
                [77.1800, 28.6000],
                [77.1000, 28.5562],
              ],
            },
          }),
          200,
        );
      });

      final service = GoogleMapsService(
        '',
        client: client,
        accessTokenProvider: () async => 'test-jwt-token',
      );
      final route = await service.getRoute(
        origin: const LatLng(28.6315, 77.2167),
        destination: const LatLng(28.5562, 77.1000),
      );

      expect(calledUris, hasLength(1));
      expect(route, isNotNull);
      expect(route!.distanceMeters, 18500);
      expect(route.durationSeconds, 2100);
      expect(route.distance, '18.5 km');
      expect(route.duration, '35 min');
      expect(route.polylinePoints, const [
        LatLng(28.6315, 77.2167),
        LatLng(28.6000, 77.1800),
        LatLng(28.5562, 77.1000),
      ]);
    });

    test('getRoute falls back to distanceKm and durationMinutes when meter/second fields are absent', () async {
      final client = MockClient((req) async {
        return http.Response(
          jsonEncode({
            'status': 'success',
            'distanceKm': 4.2,
            'durationMinutes': 12,
            'geometry': {
              'type': 'LineString',
              'coordinates': [
                [77.6245, 12.9352],
                [77.6094, 12.9756],
              ],
            },
          }),
          200,
        );
      });

      final service = GoogleMapsService(
        '',
        client: client,
        accessTokenProvider: () async => 'test-jwt-token',
      );
      final route = await service.getRoute(
        origin: const LatLng(12.9352, 77.6245),
        destination: const LatLng(12.9756, 77.6094),
      );

      expect(route, isNotNull);
      expect(route!.distanceMeters, 4200);
      expect(route.durationSeconds, 720);
      expect(route.distance, '4.2 km');
      expect(route.duration, '12 min');
    });

    test('getRoute falls back to Google Routes API when obpark-maps fails', () async {
      final calledHosts = <String>[];

      final client = MockClient((req) async {
        calledHosts.add(req.url.host);
        if (req.url.host == 'maps.obpark.in') {
          return http.Response('Service Unavailable', 503);
        }
        expect(req.url.host, 'routes.googleapis.com');
        return http.Response(
          jsonEncode({
            'routes': [
              {
                'distanceMeters': 3200,
                'duration': '480s',
                'polyline': {'encodedPolyline': '_p~iF~ps|U_ulLnnqC'},
                'legs': [],
              },
            ],
          }),
          200,
        );
      });

      final service = GoogleMapsService('google-key', client: client);
      final route = await service.getRoute(
        origin: const LatLng(12.9352, 77.6245),
        destination: const LatLng(12.9756, 77.6094),
      );

      expect(calledHosts, ['maps.obpark.in', 'routes.googleapis.com']);
      expect(route, isNotNull);
      expect(route!.distanceMeters, 3200);
      expect(route.durationSeconds, 480);
      expect(route.polylinePoints, isNotEmpty);
    });

    test('getRoute with includeSteps=true skips OSRM and queries Google Routes API directly', () async {
      final calledHosts = <String>[];

      final client = MockClient((req) async {
        calledHosts.add(req.url.host);
        return http.Response(
          jsonEncode({
            'routes': [
              {
                'distanceMeters': 1500,
                'duration': '240s',
                'polyline': {'encodedPolyline': '_p~iF~ps|U_ulLnnqC'},
                'legs': [
                  {
                    'steps': [
                      {
                        'navigationInstruction': {
                          'instructions': 'Turn right onto MG Road',
                          'maneuver': 'TURN_RIGHT',
                        },
                        'distanceMeters': 500,
                        'staticDuration': '60s',
                        'startLocation': {
                          'latLng': {'latitude': 12.9352, 'longitude': 77.6245},
                        },
                        'endLocation': {
                          'latLng': {'latitude': 12.9756, 'longitude': 77.6094},
                        },
                      },
                    ],
                  },
                ],
              },
            ],
          }),
          200,
        );
      });

      final service = GoogleMapsService('google-key', client: client);
      final route = await service.getRoute(
        origin: const LatLng(12.9352, 77.6245),
        destination: const LatLng(12.9756, 77.6094),
        includeSteps: true,
      );

      expect(calledHosts, ['routes.googleapis.com']);
      expect(route, isNotNull);
      expect(route!.steps, hasLength(1));
      expect(route.steps.first.instruction, 'Turn right onto MG Road');
    });

    test('getRoute refreshes token and retries /routing/directions once on HTTP 401', () async {
      final authHeaders = <String?>[];
      var refreshCalls = 0;

      final client = MockClient((req) async {
        expect(req.url.host, 'maps.obpark.in');
        expect(req.url.path, '/routing/directions');
        authHeaders.add(req.headers['Authorization']);
        if (authHeaders.length == 1) {
          return http.Response('Unauthorized', 401);
        }
        return http.Response(
          jsonEncode({
            'distanceMeters': 2400,
            'durationSeconds': 360,
            'geometry': {
              'type': 'LineString',
              'coordinates': [
                [77.2167, 28.6315],
                [77.1000, 28.5562],
              ],
            },
          }),
          200,
        );
      });

      final service = GoogleMapsService(
        '',
        client: client,
        accessTokenProvider: () async => 'expired-jwt',
        onUnauthorizedRefresh: () async {
          refreshCalls++;
          return 'refreshed-jwt';
        },
      );

      final route = await service.getRoute(
        origin: const LatLng(28.6315, 77.2167),
        destination: const LatLng(28.5562, 77.1000),
      );

      expect(refreshCalls, 1);
      expect(authHeaders, ['Bearer expired-jwt', 'Bearer refreshed-jwt']);
      expect(route, isNotNull);
      expect(route!.distanceMeters, 2400);
      expect(route.durationSeconds, 360);
    });
  });
}
