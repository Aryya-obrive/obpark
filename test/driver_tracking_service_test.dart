import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:ob_park/services/driver_tracking_service.dart';

void main() {
  group('DriverTrackingService Unit Tests', () {
    test('DriverLocationUpdate.fromPayload parses numeric coordinates and telemetry fields', () {
      final update = DriverLocationUpdate.fromPayload({
        'jobId': 'b7891cf2-e325-4fc1-a987-9876543210ab',
        'latitude': 28.6300,
        'longitude': 77.2150,
        'heading': 145.5,
        'speed': 32.5,
        'timestamp': '2026-11-27T18:05:12.000Z',
      });

      expect(update, isNotNull);
      expect(update!.jobId, 'b7891cf2-e325-4fc1-a987-9876543210ab');
      expect(update.latitude, 28.6300);
      expect(update.longitude, 77.2150);
      expect(update.heading, 145.5);
      expect(update.speedKmh, 32.5);
      expect(update.timestamp, isNotNull);
    });

    test('DriverLocationUpdate.fromPayload parses JSON strings, lat/lng aliases, and rejects missing coords', () {
      final stringPayload = jsonEncode({
        'jobId': 'job-1',
        'lat': '12.9352',
        'lng': '77.6245',
      });
      final parsed = DriverLocationUpdate.fromPayload(stringPayload);
      expect(parsed, isNotNull);
      expect(parsed!.latitude, 12.9352);
      expect(parsed.longitude, 77.6245);
      expect(parsed.heading, 0.0);

      expect(DriverLocationUpdate.fromPayload({'jobId': 'job-1'}), isNull);
    });

    test('handleLocationEvent and handleStatusEvent emit matching jobId updates and ignore mismatched jobs', () async {
      final service = DriverTrackingService(
        mapsBaseUrl: 'https://obpark-maps.onrender.com',
      );
      expect(
        service.trackingNamespaceUrl,
        'https://obpark-maps.onrender.com/tracking',
      );

      final locations = <DriverLocationUpdate>[];
      final statuses = <DriverJobStatusUpdate>[];
      final locSub = service.locationStream.listen(locations.add);
      final statusSub = service.statusStream.listen(statuses.add);

      // Mismatched job should be ignored
      service.handleLocationEvent(
        {'jobId': 'other-job', 'latitude': 10.0, 'longitude': 20.0},
        expectedJobId: 'active-job',
      );
      // Matching job should emit
      service.handleLocationEvent(
        {'jobId': 'active-job', 'latitude': 28.6315, 'longitude': 77.2167, 'heading': 90},
        expectedJobId: 'active-job',
      );

      service.handleStatusEvent(
        {'jobId': 'other-job', 'status': 'ARRIVED'},
        expectedJobId: 'active-job',
      );
      service.handleStatusEvent(
        {'jobId': 'active-job', 'status': 'in_progress'},
        expectedJobId: 'active-job',
      );

      await Future<void>.delayed(Duration.zero);

      expect(locations, hasLength(1));
      expect(locations.first.latitude, 28.6315);
      expect(locations.first.heading, 90.0);

      expect(statuses, hasLength(1));
      expect(statuses.first.status, 'IN_PROGRESS');

      await locSub.cancel();
      await statusSub.cancel();
      service.dispose();
    });

    test('unwraps nested data and location envelopes in DriverLocationUpdate', () {
      final nestedData = DriverLocationUpdate.fromPayload({
        'bookingId': 'b-10',
        'data': {'lat': 27.4728, 'lng': 94.9120, 'heading': 45},
      });
      expect(nestedData, isNotNull);
      expect(nestedData!.jobId, 'b-10');
      expect(nestedData.latitude, 27.4728);
      expect(nestedData.longitude, 94.9120);

      final nestedLoc = DriverLocationUpdate.fromPayload({
        'jobId': 'b-11',
        'location': {'latitude': 28.6139, 'longitude': 77.2090},
      });
      expect(nestedLoc, isNotNull);
      expect(nestedLoc!.jobId, 'b-11');
      expect(nestedLoc.latitude, 28.6139);
      expect(nestedLoc.longitude, 77.2090);
    });
  });
}
