import 'package:flutter_test/flutter_test.dart';
import 'package:ob_park/services/deep_link_service.dart';

void main() {
  group('DeepLinkService.parseUri', () {
    test('parses driver deep link with pickup and drop-off details', () {
      final uri = Uri.parse(
        'https://obpark.in/app/book?service=driver'
        '&pickup=Koramangala%204th%20Block&pickup_lat=12.9352&pickup_lng=77.6245'
        '&drop=MG%20Road%20Bengaluru&drop_lat=12.9756&drop_lng=77.6094',
      );

      final payload = DeepLinkService.parseUri(uri);
      expect(payload, isA<DriverDeepLinkPayload>());
      final driver = payload! as DriverDeepLinkPayload;
      expect(driver.pickupAddress, 'Koramangala 4th Block');
      expect(driver.pickupLat, 12.9352);
      expect(driver.pickupLng, 77.6245);
      expect(driver.dropoffAddress, 'MG Road Bengaluru');
      expect(driver.dropoffLat, 12.9756);
      expect(driver.dropoffLng, 77.6094);
    });

    test('maps all mechanic website types to expected app service titles', () {
      const expectedMappings = <String, String?>{
        'servicing': 'General Service',
        'diagnostics': 'Car Inspection',
        'ac': 'AC Service',
        'tyre': 'Tyre Service',
        'battery': 'Battery Service',
        'repairs': null,
        'unknown': null,
      };

      for (final entry in expectedMappings.entries) {
        final uri = Uri.parse(
          'https://obpark.in/app/book?service=mechanic'
          '&type=${entry.key}&location=Indiranagar&lat=12.9784&lng=77.6408',
        );
        final payload = DeepLinkService.parseUri(uri);
        expect(payload, isA<MechanicDeepLinkPayload>());
        final mechanic = payload! as MechanicDeepLinkPayload;
        expect(mechanic.serviceTitle, entry.value, reason: 'type=${entry.key}');
        expect(mechanic.locationAddress, 'Indiranagar');
        expect(mechanic.lat, 12.9784);
        expect(mechanic.lng, 77.6408);
      }
    });

    test('rejects invalid host, path, scheme, or unknown service', () {
      expect(
        DeepLinkService.parseUri(Uri.parse('http://obpark.in/app/book?service=driver')),
        isNull,
      );
      expect(
        DeepLinkService.parseUri(Uri.parse('https://example.com/app/book?service=driver')),
        isNull,
      );
      expect(
        DeepLinkService.parseUri(Uri.parse('https://obpark.in/other?service=driver')),
        isNull,
      );
      expect(
        DeepLinkService.parseUri(Uri.parse('https://obpark.in/app/book?service=parking')),
        isNull,
      );
    });

    test('stores and consumes pending payload once (post-login handoff)', () {
      final service = DeepLinkService.instance;
      const sample = MechanicDeepLinkPayload(
        serviceTitle: 'AC Service',
        locationAddress: 'HSR Layout',
        lat: 12.9121,
        lng: 77.6446,
      );
      service.setPendingPayloadForTest(sample);

      final first = service.consumePendingPayload();
      final second = service.consumePendingPayload();
      expect(first, same(sample));
      expect(second, isNull);
    });
  });
}
