import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ob_park/services/google_maps_service.dart';

void main() {
  group('GoogleMapsService sessionToken Unit Tests', () {
    test('generateSessionToken returns unique valid RFC-4122 v4 UUIDs', () {
      final uuidV4Pattern = RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
      );
      final token1 = GoogleMapsService.generateSessionToken();
      final token2 = GoogleMapsService.generateSessionToken();

      expect(uuidV4Pattern.hasMatch(token1), isTrue);
      expect(uuidV4Pattern.hasMatch(token2), isTrue);
      expect(token1, isNot(equals(token2)));
    });

    test('autocomplete includes sessionToken in request body when provided', () async {
      late Map<String, dynamic> sentBody;
      late Map<String, String> sentHeaders;

      final client = MockClient((req) async {
        expect(req.url.toString(), 'https://places.googleapis.com/v1/places:autocomplete');
        sentHeaders = req.headers;
        sentBody = jsonDecode(req.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'suggestions': [
              {
                'placePrediction': {
                  'placeId': 'ChIJplace123',
                  'text': {'text': 'Connaught Place, New Delhi'},
                  'structuredFormat': {
                    'mainText': {'text': 'Connaught Place'},
                    'secondaryText': {'text': 'New Delhi, Delhi'},
                  },
                },
              },
            ],
          }),
          200,
        );
      });

      final service = GoogleMapsService('test-api-key', client: client);
      const token = '550e8400-e29b-41d4-a716-446655440000';
      final results = await service.autocomplete(
        input: 'Connaught',
        sessionToken: token,
      );

      expect(sentHeaders['X-Goog-Api-Key'], 'test-api-key');
      expect(sentBody['input'], 'Connaught');
      expect(sentBody['sessionToken'], token);
      expect(results, hasLength(1));
      expect(results.first.placeId, 'ChIJplace123');
    });

    test('getPlaceLatLng appends sessionToken query param and keeps minimal field mask', () async {
      late Uri sentUri;
      late Map<String, String> sentHeaders;

      final client = MockClient((req) async {
        sentUri = req.url;
        sentHeaders = req.headers;
        return http.Response(
          jsonEncode({
            'id': 'ChIJplace123',
            'location': {'latitude': 28.6315, 'longitude': 77.2167},
          }),
          200,
        );
      });

      final service = GoogleMapsService('test-api-key', client: client);
      const token = '550e8400-e29b-41d4-a716-446655440000';
      final coords = await service.getPlaceLatLng(
        'ChIJplace123',
        sessionToken: token,
      );

      expect(sentUri.scheme, 'https');
      expect(sentUri.host, 'places.googleapis.com');
      expect(sentUri.path, '/v1/places/ChIJplace123');
      expect(sentUri.queryParameters['sessionToken'], token);
      expect(sentHeaders['X-Goog-FieldMask'], 'id,location');
      expect(coords?.latitude, 28.6315);
      expect(coords?.longitude, 77.2167);
    });

    test('omitting sessionToken omits sessionToken field and query parameter', () async {
      late Map<String, dynamic> autocompleteBody;
      late Uri detailsUri;

      final client = MockClient((req) async {
        if (req.url.path.endsWith(':autocomplete')) {
          autocompleteBody = jsonDecode(req.body) as Map<String, dynamic>;
          return http.Response(jsonEncode({'suggestions': []}), 200);
        }
        detailsUri = req.url;
        return http.Response(
          jsonEncode({
            'id': 'ChIJplace123',
            'location': {'latitude': 12.9352, 'longitude': 77.6245},
          }),
          200,
        );
      });

      final service = GoogleMapsService('test-api-key', client: client);
      await service.autocomplete(input: 'Koramangala');
      await service.getPlaceLatLng('ChIJplace123');

      expect(autocompleteBody.containsKey('sessionToken'), isFalse);
      expect(detailsUri.queryParameters.containsKey('sessionToken'), isFalse);
    });
  });
}
