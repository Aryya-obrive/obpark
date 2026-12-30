import 'dart:convert';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// Extracts and normalizes Indian vehicle registration plates from raw OCR text
/// or QR payloads (JSON, URL query parameters, or plain plate strings).
class PlateScannerService {
  static final RegExp _standardPlatePattern = RegExp(
    r'\b([A-Z]{2})[\s\-]*([0-9]{1,2})[\s\-]*([A-Z]{1,3})[\s\-]*([0-9]{4})\b',
  );
  static final RegExp _bhPlatePattern = RegExp(
    r'\b([0-9]{2})[\s\-]*(BH)[\s\-]*([0-9]{4})[\s\-]*([A-Z]{1,2})\b',
  );
  static final RegExp _compactCandidatePattern = RegExp(
    r'\b[A-Z0-9]{8,11}\b',
  );

  /// Runs on-device ML Kit text recognition on an image file at [imagePath]
  /// and extracts the best matching Indian registration plate, if found.
  static Future<String?> scanPlateFromImagePath(String imagePath) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final recognized = await recognizer.processImage(inputImage);
      return extractPlateFromText(recognized.text);
    } finally {
      await recognizer.close();
    }
  }

  /// Extracts a normalized registration number (e.g. `KA05AB1234` or
  /// `22BH1234AB`) from OCR output or QR payload text.
  static String? extractPlateFromText(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    // 1. Check JSON QR payloads
    if (trimmed.startsWith('{') && trimmed.endsWith('}')) {
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is Map) {
          for (final key in const [
            'registrationNumber',
            'registration',
            'plate',
            'plateNumber',
            'vehicleNumber',
            'regNo',
          ]) {
            final val = decoded[key]?.toString().trim();
            if (val != null && val.isNotEmpty) {
              final nested = extractPlateFromText(val);
              if (nested != null) return nested;
            }
          }
        }
      } catch (_) {}
    }

    // 2. Check URL query parameter payloads (e.g. ?plate=KA05AB1234)
    final uri = Uri.tryParse(trimmed);
    if (uri != null && uri.hasQuery) {
      for (final key in const [
        'plate',
        'reg',
        'regNo',
        'registration',
        'registrationNumber',
        'vehicleNumber',
      ]) {
        final qVal = uri.queryParameters[key];
        if (qVal != null && qVal.trim().isNotEmpty) {
          final nested = extractPlateFromText(qVal);
          if (nested != null) return nested;
        }
      }
    }

    // Normalize line breaks & strip IND badge noise
    final upper = trimmed
        .toUpperCase()
        .replaceAll(RegExp(r'\bIND\b'), ' ')
        .replaceAll('\n', ' ')
        .replaceAll(RegExp(r'[^A-Z0-9\s\-]'), ' ');

    // 3. Direct standard Indian plate match
    final directStd = _standardPlatePattern.firstMatch(upper);
    if (directStd != null) {
      return '${directStd.group(1)}${directStd.group(2)}${directStd.group(3)}${directStd.group(4)}';
    }

    // 4. Direct Bharat Series (BH) plate match
    final directBh = _bhPlatePattern.firstMatch(upper);
    if (directBh != null) {
      return '${directBh.group(1)}${directBh.group(2)}${directBh.group(3)}${directBh.group(4)}';
    }

    // 5. Try joining adjacent tokens (two-line plates like "KA 05\nAB 1234")
    final compact = upper.replaceAll(RegExp(r'[\s\-]+'), '');
    final joinedStd = RegExp(
      r'([A-Z]{2})([0-9]{2})([A-Z]{1,3})([0-9]{4})',
    ).firstMatch(compact);
    if (joinedStd != null) {
      return joinedStd.group(0);
    }

    // 6. OCR confusion repair on candidate 8-11 char tokens (O↔0, I↔1, etc.)
    final candidates = <String>[
      ..._compactCandidatePattern
          .allMatches(upper.replaceAll(RegExp(r'[\s\-]+'), ' '))
          .map((m) => m.group(0)!),
      if (compact.length >= 8 && compact.length <= 11) compact,
    ];
    for (final token in candidates) {
      final repaired = _tryRepairStandardPlate(token);
      if (repaired != null) return repaired;
    }

    return null;
  }

  static String? _tryRepairStandardPlate(String token) {
    if (token.length < 9 || token.length > 10) return null;
    // Try series lengths 1, 2, 3 (e.g. KA05A1234, KA05AB1234, DL01CAB1234)
    for (final seriesLen in const [2, 1, 3]) {
      if (token.length != 2 + 2 + seriesLen + 4) continue;
      final state = _toLetters(token.substring(0, 2));
      final rto = _toDigits(token.substring(2, 4));
      final series = _toLetters(token.substring(4, 4 + seriesLen));
      final numPart = _toDigits(token.substring(4 + seriesLen));
      if (state != null && rto != null && series != null && numPart != null) {
        return '$state$rto$series$numPart';
      }
    }
    return null;
  }

  static String? _toLetters(String s) {
    const map = {
      '0': 'O',
      '1': 'I',
      '2': 'Z',
      '5': 'S',
      '8': 'B',
    };
    final buf = StringBuffer();
    for (final ch in s.split('')) {
      final mapped = map[ch] ?? ch;
      if (!RegExp(r'^[A-Z]$').hasMatch(mapped)) return null;
      buf.write(mapped);
    }
    return buf.toString();
  }

  static String? _toDigits(String s) {
    const map = {
      'O': '0',
      'Q': '0',
      'D': '0',
      'I': '1',
      'L': '1',
      'Z': '2',
      'S': '5',
      'G': '6',
      'B': '8',
    };
    final buf = StringBuffer();
    for (final ch in s.split('')) {
      final mapped = map[ch] ?? ch;
      if (!RegExp(r'^[0-9]$').hasMatch(mapped)) return null;
      buf.write(mapped);
    }
    return buf.toString();
  }
}
