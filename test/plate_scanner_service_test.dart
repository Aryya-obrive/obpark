import 'package:flutter_test/flutter_test.dart';
import 'package:ob_park/services/plate_scanner_service.dart';

void main() {
  group('PlateScannerService.extractPlateFromText', () {
    test('extracts standard Indian plates with spaces, hyphens, and IND noise', () {
      expect(
        PlateScannerService.extractPlateFromText('IND\nKA 05 AB 1234'),
        'KA05AB1234',
      );
      expect(
        PlateScannerService.extractPlateFromText('MH-12-DE-1433'),
        'MH12DE1433',
      );
      expect(
        PlateScannerService.extractPlateFromText('AS 06 X 9876'),
        'AS06X9876',
      );
    });

    test('extracts Bharat Series (BH) plates', () {
      expect(
        PlateScannerService.extractPlateFromText('22 BH 4567 AA'),
        '22BH4567AA',
      );
    });

    test('repairs common OCR digit/letter confusions in plate slots', () {
      expect(
        PlateScannerService.extractPlateFromText('DL O1 AB I234'),
        'DL01AB1234',
      );
    });

    test('extracts plate from JSON and URL QR payloads', () {
      expect(
        PlateScannerService.extractPlateFromText(
          '{"registrationNumber":"TN 09 XY 9988"}',
        ),
        'TN09XY9988',
      );
      expect(
        PlateScannerService.extractPlateFromText(
          'https://obpark.in/v?plate=GJ01CD5566',
        ),
        'GJ01CD5566',
      );
    });

    test('returns null for unrelated text', () {
      expect(PlateScannerService.extractPlateFromText('OBPARK GARAGE'), isNull);
      expect(PlateScannerService.extractPlateFromText(''), isNull);
    });
  });
}
