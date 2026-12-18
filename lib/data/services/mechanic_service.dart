import 'dart:convert';
import 'package:ob_park/data/services/api_client.dart';
import 'package:ob_park/data/services/driver_booking_service.dart';

enum MechanicIssueSymptom {
  wontStart('WONT_START', "Won't Start"),
  flatTyre('FLAT_TYRE', 'Flat Tyre'),
  overheating('OVERHEATING', 'Overheating'),
  brakeGear('BRAKE_GEAR', 'Brake / Gear'),
  strangeNoise('STRANGE_NOISE', 'Strange Noise'),
  notSure('NOT_SURE', 'Not Sure');

  final String apiValue;
  final String label;
  const MechanicIssueSymptom(this.apiValue, this.label);
}

class MechanicCandidateDto {
  final String crewId;
  final double? distanceKm;
  final double? latitude;
  final double? longitude;
  final String? name;

  const MechanicCandidateDto({
    required this.crewId,
    this.distanceKm,
    this.latitude,
    this.longitude,
    this.name,
  });

  factory MechanicCandidateDto.fromJson(Map<String, dynamic> json) {
    return MechanicCandidateDto(
      crewId: (json['crewId'] ?? json['userId'] ?? json['id'] ?? '').toString(),
      distanceKm: (json['distanceKm'] as num?)?.toDouble(),
      latitude: (json['latitude'] ?? json['lat'] as num?)?.toDouble(),
      longitude: (json['longitude'] ?? json['lng'] as num?)?.toDouble(),
      name: json['name']?.toString(),
    );
  }
}

class MechanicContactDto {
  final String name;
  final String phoneNumber;

  const MechanicContactDto({
    required this.name,
    required this.phoneNumber,
  });

  factory MechanicContactDto.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] is Map<String, dynamic>)
        ? json['data'] as Map<String, dynamic>
        : json;
    final mechanic = (data['mechanic'] is Map<String, dynamic>)
        ? data['mechanic'] as Map<String, dynamic>
        : null;
    final rawName = mechanic?['name'] ?? data['mechanicName'] ?? data['name'];
    final rawPhone = mechanic?['phone'] ??
        mechanic?['phoneNumber'] ??
        data['phoneNumber'] ??
        data['mechanicPhone'];
    return MechanicContactDto(
      name: (rawName != null && rawName.toString().trim().isNotEmpty)
          ? rawName.toString().trim()
          : 'Assigned Mechanic',
      phoneNumber: rawPhone != null ? rawPhone.toString().trim() : '',
    );
  }
}

class MechanicWarrantyDto {
  final String status;
  final String? expiresAt;
  final String? claimReason;
  final String? serviceSummary;

  const MechanicWarrantyDto({
    required this.status,
    this.expiresAt,
    this.claimReason,
    this.serviceSummary,
  });

  bool get isClaimed => status == 'CLAIMED';

  factory MechanicWarrantyDto.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] is Map<String, dynamic>)
        ? json['data'] as Map<String, dynamic>
        : json;
    return MechanicWarrantyDto(
      status: (data['status']?.toString() ?? 'ACTIVE').toUpperCase(),
      expiresAt: data['expiresAt']?.toString(),
      claimReason: data['claimReason']?.toString(),
      serviceSummary: data['serviceSummary']?.toString(),
    );
  }
}

class MechanicQuoteItemDto {
  final String name;
  final String? category;
  final int quantity;
  final double unitPrice;
  final double totalPrice;

  const MechanicQuoteItemDto({
    required this.name,
    this.category,
    this.quantity = 1,
    this.unitPrice = 0,
    this.totalPrice = 0,
  });

  static double _toDouble(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0;
    return 0;
  }

  static int _toInt(dynamic v) {
    if (v == null) return 1;
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 1;
    return 1;
  }

  factory MechanicQuoteItemDto.fromJson(Map<String, dynamic> json, {String? defaultCategory}) {
    final qty = _toInt(json['quantity'] ?? json['qty']);
    final unit = _toDouble(
      json['unitPrice'] ??
          json['unitCost'] ??
          json['price'] ??
          json['rate'] ??
          json['cost'] ??
          json['amount'],
    );
    final total = _toDouble(json['totalPrice'] ?? json['total'] ?? json['lineTotal'] ?? json['amount']);
    return MechanicQuoteItemDto(
      name: (json['name'] ??
              json['itemName'] ??
              json['serviceName'] ??
              json['title'] ??
              json['label'] ??
              json['description'] ??
              json['partName'] ??
              'Service Item')
          .toString(),
      category: (json['category'] ?? json['type'] ?? defaultCategory)?.toString(),
      quantity: qty,
      unitPrice: unit > 0 ? unit : (qty > 0 ? total / qty : 0),
      totalPrice: total > 0 ? total : unit * qty,
    );
  }
}

class MechanicQuoteDto {
  final String status;
  final String? approvalOtp;
  final double totalAmount;
  final double partsTotal;
  final double laborTotal;
  final List<MechanicQuoteItemDto> items;
  final String? notes;

  const MechanicQuoteDto({
    required this.status,
    this.approvalOtp,
    this.totalAmount = 0,
    this.partsTotal = 0,
    this.laborTotal = 0,
    this.items = const [],
    this.notes,
  });

  static double _toDouble(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0;
    return 0;
  }

  factory MechanicQuoteDto.fromJson(Map<String, dynamic> json) {
    var data = (json['data'] is Map<String, dynamic>)
        ? json['data'] as Map<String, dynamic>
        : json;
    if (data['quote'] is Map<String, dynamic>) {
      data = data['quote'] as Map<String, dynamic>;
    } else if (data['repairQuote'] is Map<String, dynamic>) {
      data = data['repairQuote'] as Map<String, dynamic>;
    } else if (data['quotation'] is Map<String, dynamic>) {
      data = data['quotation'] as Map<String, dynamic>;
    }

    final parsedItems = <MechanicQuoteItemDto>[];
    final rawItems = data['items'] ??
        data['lineItems'] ??
        data['quoteItems'] ??
        data['services'];
    if (rawItems is List) {
      for (final item in rawItems.whereType<Map<String, dynamic>>()) {
        parsedItems.add(MechanicQuoteItemDto.fromJson(item));
      }
    }
    if (data['parts'] is List) {
      for (final p in (data['parts'] as List).whereType<Map<String, dynamic>>()) {
        parsedItems.add(MechanicQuoteItemDto.fromJson(p, defaultCategory: 'Part'));
      }
    }
    if (data['labor'] is List) {
      for (final l in (data['labor'] as List).whereType<Map<String, dynamic>>()) {
        parsedItems.add(MechanicQuoteItemDto.fromJson(l, defaultCategory: 'Labor'));
      }
    }

    final partsTotal = _toDouble(data['partsTotal'] ?? data['partsCost']);
    final laborTotal = _toDouble(data['laborTotal'] ?? data['laborCost'] ?? data['labourCost']);
    final explicitTotal = _toDouble(
      data['totalAmount'] ??
          data['grandTotal'] ??
          data['finalAmount'] ??
          data['totalCost'] ??
          data['totalEstimate'] ??
          data['quoteAmount'] ??
          data['amount'] ??
          data['total'],
    );
    final computedSum = parsedItems.fold<double>(0, (sum, i) => sum + i.totalPrice);
    final total = explicitTotal > 0
        ? explicitTotal
        : (partsTotal + laborTotal > 0 ? partsTotal + laborTotal : computedSum);

    return MechanicQuoteDto(
      status: (data['status']?.toString() ?? 'PENDING_APPROVAL').toUpperCase(),
      approvalOtp: data['approvalOtp']?.toString(),
      totalAmount: total,
      partsTotal: partsTotal,
      laborTotal: laborTotal,
      items: parsedItems,
      notes: data['notes']?.toString(),
    );
  }
}

class MechanicServiceException implements Exception {
  final String message;
  final int? statusCode;

  const MechanicServiceException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class MechanicService {
  final ApiClient _apiClient;

  MechanicService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  String _extractError(String body, String fallback) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic> && decoded['message'] != null) {
        final msg = decoded['message'];
        if (msg is List) return msg.join(', ');
        return msg.toString();
      }
    } catch (_) {}
    return fallback;
  }

  /// Queries `GET /mechanic/dispatch/candidates?latitude=...&longitude=...&radiusKm=...`
  Future<List<MechanicCandidateDto>> findNearbyMechanics({
    required double latitude,
    required double longitude,
    double radiusKm = 10,
  }) async {
    try {
      final response = await _apiClient.get(
        '/mechanic/dispatch/candidates?latitude=$latitude&longitude=$longitude&radiusKm=$radiusKm',
      );
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body);
        final List<dynamic> list = decoded is List
            ? decoded
            : (decoded is Map<String, dynamic> && decoded['data'] is List
                ? decoded['data'] as List<dynamic>
                : (decoded is Map<String, dynamic> && decoded['candidates'] is List
                    ? decoded['candidates'] as List<dynamic>
                    : const []));
        return list
            .whereType<Map<String, dynamic>>()
            .map(MechanicCandidateDto.fromJson)
            .toList();
      }
    } catch (_) {}
    return const [];
  }

  /// Creates a scheduled mechanic booking (`POST /bookings/create` with `serviceType: MECHANIC` and `scheduledAt`).
  Future<CustomerBookingResult> createScheduledMechanicBooking({
    required String pickupAddress,
    required double pickupLat,
    required double pickupLng,
    required DateTime scheduledAt,
    String? vehicleId,
  }) async {
    final response = await _apiClient.post(
      '/bookings/create',
      body: {
        'serviceType': 'MECHANIC',
        'pickupAddress': pickupAddress.trim(),
        'pickupLat': pickupLat,
        'pickupLng': pickupLng,
        if (vehicleId != null && vehicleId.trim().isNotEmpty)
          'vehicleId': vehicleId.trim(),
        'scheduledAt': scheduledAt.toUtc().toIso8601String(),
      },
    );
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return CustomerBookingResult.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }
    throw MechanicServiceException(
      _extractError(response.body, 'Failed to schedule mechanic booking (${response.statusCode}).'),
      statusCode: response.statusCode,
    );
  }

  /// Creates a roadside mechanic breakdown request (`POST /mechanic/intake/request`).
  Future<CustomerBookingResult> createBreakdownRequest({
    required String pickupAddress,
    required double pickupLat,
    required double pickupLng,
    required MechanicIssueSymptom issueSymptom,
    required String customerProblemDesc,
    String? vehicleModelInfo,
    List<String>? problemMediaUrls,
  }) async {
    final response = await _apiClient.post(
      '/mechanic/intake/request',
      body: {
        'pickupAddress': pickupAddress.trim(),
        'pickupLat': pickupLat,
        'pickupLng': pickupLng,
        'issueSymptom': issueSymptom.apiValue,
        'customerProblemDesc': customerProblemDesc.trim(),
        if (vehicleModelInfo != null && vehicleModelInfo.trim().isNotEmpty)
          'vehicleModelInfo': vehicleModelInfo.trim(),
        if (problemMediaUrls != null && problemMediaUrls.isNotEmpty)
          'problemMediaUrls': problemMediaUrls,
      },
    );
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return CustomerBookingResult.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }
    throw MechanicServiceException(
      _extractError(response.body, 'Failed to submit mechanic request (${response.statusCode}).'),
      statusCode: response.statusCode,
    );
  }

  /// Fetches assigned mechanic contact details (`GET /mechanic/intake/contact/:bookingId`).
  Future<MechanicContactDto> getEmergencyContact(String bookingId) async {
    final response = await _apiClient.get('/mechanic/intake/contact/$bookingId');
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return MechanicContactDto.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }
    throw MechanicServiceException(
      _extractError(response.body, 'Failed to load mechanic contact (${response.statusCode}).'),
      statusCode: response.statusCode,
    );
  }

  static Map<String, dynamic>? _selectLatestQuoteMap(List<dynamic> rawList) {
    final maps = rawList.whereType<Map<String, dynamic>>().toList();
    if (maps.isEmpty) return null;
    return maps.lastWhere(
      (q) => q['status']?.toString().toUpperCase() == 'APPROVED',
      orElse: () => maps.lastWhere(
        (q) => q['status']?.toString().toUpperCase() != 'REJECTED',
        orElse: () => maps.last,
      ),
    );
  }

  /// Fetches the submitted repair quotation (`GET /mechanic/quote/:bookingId`), if any.
  Future<MechanicQuoteDto?> getQuote(String bookingId) async {
    try {
      final response = await _apiClient.get('/mechanic/quote/$bookingId');
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          final innerList = decoded['data'] ?? decoded['quotes'];
          if (innerList is List) {
            final chosen = _selectLatestQuoteMap(innerList);
            if (chosen != null) return MechanicQuoteDto.fromJson(chosen);
          }
          return MechanicQuoteDto.fromJson(decoded);
        }
        if (decoded is List) {
          final chosen = _selectLatestQuoteMap(decoded);
          if (chosen != null) return MechanicQuoteDto.fromJson(chosen);
        }
      }
    } catch (_) {}
    return null;
  }

  /// Approves a mechanic repair quotation (`POST /mechanic/quote/:bookingId/approve`).
  /// [approvalOtp] is optional; when omitted or empty, the authenticated customer
  /// approves the quotation directly without requiring an OTP.
  Future<void> approveQuote({
    required String bookingId,
    String? approvalOtp,
  }) async {
    final trimmedOtp = approvalOtp?.trim();
    final body = (trimmedOtp != null && trimmedOtp.isNotEmpty)
        ? <String, dynamic>{'approvalOtp': trimmedOtp}
        : <String, dynamic>{};
    final response = await _apiClient.post(
      '/mechanic/quote/$bookingId/approve',
      body: body,
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw MechanicServiceException(
        _extractError(response.body, 'Failed to approve quote (${response.statusCode}).'),
        statusCode: response.statusCode,
      );
    }
  }

  /// Rejects a mechanic repair quotation (`POST /mechanic/quote/:bookingId/reject`).
  Future<void> rejectQuote({
    required String bookingId,
    required String rejectionReason,
  }) async {
    final response = await _apiClient.post(
      '/mechanic/quote/$bookingId/reject',
      body: {'rejectionReason': rejectionReason.trim()},
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw MechanicServiceException(
        _extractError(response.body, 'Failed to reject quote (${response.statusCode}).'),
        statusCode: response.statusCode,
      );
    }
  }

  /// Views active 7-day workmanship warranty certificate (`GET /mechanic/warranty/:bookingId`).
  Future<MechanicWarrantyDto> getWarranty(String bookingId) async {
    final response = await _apiClient.get('/mechanic/warranty/$bookingId');
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return MechanicWarrantyDto.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }
    throw MechanicServiceException(
      _extractError(response.body, 'Failed to fetch warranty (${response.statusCode}).'),
      statusCode: response.statusCode,
    );
  }

  /// Files a 7-day warranty claim (`POST /mechanic/warranty/:bookingId/claim`).
  Future<void> claimWarranty({
    required String bookingId,
    required String claimReason,
  }) async {
    final response = await _apiClient.post(
      '/mechanic/warranty/$bookingId/claim',
      body: {'claimReason': claimReason.trim()},
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw MechanicServiceException(
        _extractError(response.body, 'Failed to file warranty claim (${response.statusCode}).'),
        statusCode: response.statusCode,
      );
    }
  }
}
