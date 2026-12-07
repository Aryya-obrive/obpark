import 'dart:convert';
import 'api_client.dart';

class FareEstimateResult {
  final double? distanceKm;
  final int? durationMinutes;
  final double standardFare;
  final double surgeMultiplier;
  final double estimatedFare;

  const FareEstimateResult({
    this.distanceKm,
    this.durationMinutes,
    required this.standardFare,
    required this.surgeMultiplier,
    required this.estimatedFare,
  });

  factory FareEstimateResult.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] is Map<String, dynamic>)
        ? json['data'] as Map<String, dynamic>
        : json;
    return FareEstimateResult(
      distanceKm: (data['distanceKm'] as num?)?.toDouble(),
      durationMinutes: (data['durationMinutes'] as num?)?.toInt(),
      standardFare: (data['standardFare'] as num?)?.toDouble() ?? 0.0,
      surgeMultiplier: (data['surgeMultiplier'] as num?)?.toDouble() ?? 1.0,
      estimatedFare: (data['estimatedFare'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class CustomerBookingResult {
  final String id;
  final String bookingCode;
  final String serviceType;
  final String status;
  final String pickupAddress;
  final double? pickupLat;
  final double? pickupLng;
  final String? dropoffAddress;
  final double? dropoffLat;
  final double? dropoffLng;
  final double estimatedFare;
  final double? finalFare;
  final String? startOtp;
  final String? cancelReason;
  final String? crewName;
  final String? crewPhone;
  final double? crewRating;
  final String? crewPhotoUrl;
  final double? crewLat;
  final double? crewLng;
  final String? approvalOtp;
  final Map<String, dynamic>? rawQuote;
  final DateTime? scheduledAt;
  final DateTime? createdAt;
  final String? vehicleModelInfo;
  final String? issueSymptom;
  final String? customerProblemDesc;

  const CustomerBookingResult({
    required this.id,
    required this.bookingCode,
    this.serviceType = 'DRIVER',
    required this.status,
    required this.pickupAddress,
    this.pickupLat,
    this.pickupLng,
    this.dropoffAddress,
    this.dropoffLat,
    this.dropoffLng,
    required this.estimatedFare,
    this.finalFare,
    this.startOtp,
    this.cancelReason,
    this.crewName,
    this.crewPhone,
    this.crewRating,
    this.crewPhotoUrl,
    this.crewLat,
    this.crewLng,
    this.approvalOtp,
    this.rawQuote,
    this.scheduledAt,
    this.createdAt,
    this.vehicleModelInfo,
    this.issueSymptom,
    this.customerProblemDesc,
  });

  static DateTime? _toDateTime(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    return DateTime.tryParse(v.toString());
  }

  static double? _toDouble(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  factory CustomerBookingResult.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] is Map<String, dynamic>)
        ? json['data'] as Map<String, dynamic>
        : json;

    String? crewName;
    String? crewPhone;
    double? crewRating;
    String? crewPhotoUrl;

    String? resolvePhotoUrl(dynamic raw) {
      if (raw == null) return null;
      final trimmed = raw.toString().trim();
      if (trimmed.isEmpty) return null;
      if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
        return trimmed;
      }
      final normalizedPath = trimmed.startsWith('/') ? trimmed : '/$trimmed';
      return '${ApiClient.baseUrl}$normalizedPath';
    }

    final crewProfile = data['crewProfile'] as Map<String, dynamic>?;
    double? crewLat = _toDouble(data['crewLat'] ?? data['driverLat'] ?? data['mechanicLat']);
    double? crewLng = _toDouble(data['crewLng'] ?? data['driverLng'] ?? data['mechanicLng']);
    if (crewProfile != null) {
      crewRating = _toDouble(crewProfile['avgRating']);
      crewLat ??= _toDouble(crewProfile['currentLat'] ?? crewProfile['latitude'] ?? crewProfile['lat']);
      crewLng ??= _toDouble(crewProfile['currentLng'] ?? crewProfile['longitude'] ?? crewProfile['lng']);
      crewPhotoUrl = resolvePhotoUrl(
        crewProfile['profileImageUrl'] ??
            crewProfile['profilePhotoUrl'] ??
            crewProfile['profileImage'] ??
            crewProfile['profilePhoto'],
      );
      final crewUser = crewProfile['user'] as Map<String, dynamic>?;
      if (crewUser != null) {
        final first = (crewUser['firstName'] as String? ?? '').trim();
        final last = (crewUser['lastName'] as String? ?? '').trim();
        final combined = '$first $last'.trim();
        if (combined.isNotEmpty) crewName = combined;
        crewPhone = crewUser['phoneNumber'] as String?;
        crewPhotoUrl ??= resolvePhotoUrl(
          crewUser['profileImageUrl'] ??
              crewUser['profilePhotoUrl'] ??
              crewUser['profileImage'] ??
              crewUser['profilePhoto'],
        );
      }
    }

    dynamic candidateQuote = data['repairQuote'] ??
        data['mechanicQuote'] ??
        data['quote'] ??
        data['quotation'] ??
        data['repairQuotation'];
    if (candidateQuote == null) {
      final listQuotes = data['repairQuotes'] ?? data['quotes'];
      if (listQuotes is List && listQuotes.isNotEmpty) {
        final maps = listQuotes.whereType<Map<String, dynamic>>().toList();
        if (maps.isNotEmpty) {
          candidateQuote = maps.lastWhere(
            (q) => (q['status']?.toString().toUpperCase() == 'APPROVED'),
            orElse: () => maps.lastWhere(
              (q) => (q['status']?.toString().toUpperCase() != 'REJECTED'),
              orElse: () => maps.last,
            ),
          );
        }
      }
    }
    final rawQuote =
        candidateQuote is Map<String, dynamic> ? candidateQuote : null;
    final approvalOtp = (data['approvalOtp'] ??
            data['quoteApprovalOtp'] ??
            rawQuote?['approvalOtp'])
        ?.toString();

    return CustomerBookingResult(
      id: (data['id'] ?? data['bookingId'])?.toString() ?? '',
      bookingCode: data['bookingCode'] as String? ?? '',
      serviceType: (data['serviceType'] as String? ?? 'DRIVER').toUpperCase(),
      status: (data['status'] as String? ?? 'PENDING').toUpperCase(),
      pickupAddress: data['pickupAddress'] as String? ?? '',
      pickupLat: _toDouble(data['pickupLat']),
      pickupLng: _toDouble(data['pickupLng']),
      dropoffAddress: data['dropoffAddress'] as String?,
      dropoffLat: _toDouble(data['dropoffLat']),
      dropoffLng: _toDouble(data['dropoffLng']),
      estimatedFare: _toDouble(data['estimatedFare']) ?? 0.0,
      finalFare: _toDouble(
        data['finalFare'] ??
            data['actualFare'] ??
            data['totalFare'] ??
            data['totalAmount'] ??
            data['amount'],
      ),
      startOtp: data['startOtp']?.toString(),
      cancelReason: (data['cancelReason'] ?? data['cancellationReason'])?.toString(),
      crewName: crewName,
      crewPhone: crewPhone,
      crewRating: crewRating,
      crewPhotoUrl: crewPhotoUrl,
      crewLat: crewLat,
      crewLng: crewLng,
      approvalOtp: approvalOtp,
      rawQuote: rawQuote,
      scheduledAt: _toDateTime(data['scheduledAt']),
      createdAt: _toDateTime(data['createdAt']),
      vehicleModelInfo: data['vehicleModelInfo']?.toString(),
      issueSymptom: data['issueSymptom']?.toString(),
      customerProblemDesc: data['customerProblemDesc']?.toString(),
    );
  }
}

enum IncidentType {
  propertyDamage('PROPERTY_DAMAGE', 'Property Damage'),
  misconduct('MISCONDUCT', 'Driver Misconduct'),
  fraud('FRAUD', 'Fraud / Overbilling'),
  safetyConcern('SAFETY_CONCERN', 'Safety Concern'),
  serviceQuality('SERVICE_QUALITY', 'Service Quality'),
  overcharging('OVERCHARGING', 'Overcharging'),
  other('OTHER', 'Other Issue');

  final String apiValue;
  final String label;
  const IncidentType(this.apiValue, this.label);
}

class DriverBookingException implements Exception {
  final String message;
  final int? statusCode;

  const DriverBookingException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class BookingPaymentInitResult {
  final String orderId;
  final int amount;
  final String currency;
  final String keyId;

  const BookingPaymentInitResult({
    required this.orderId,
    required this.amount,
    required this.currency,
    required this.keyId,
  });

  factory BookingPaymentInitResult.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] is Map<String, dynamic>)
        ? json['data'] as Map<String, dynamic>
        : json;
    final paiseRaw = data['amountInPaise'] ?? data['amount_in_paise'];
    final int resolvedPaise = paiseRaw != null
        ? (paiseRaw is num
            ? paiseRaw.round()
            : (int.tryParse(paiseRaw.toString()) ?? 0))
        : (data['amount'] is num
            ? (data['amount'] as num).toInt()
            : (int.tryParse(data['amount']?.toString() ?? '') ?? 0));
    return BookingPaymentInitResult(
      orderId: data['orderId']?.toString() ?? '',
      amount: resolvedPaise,
      currency: data['currency']?.toString() ?? 'INR',
      keyId: data['keyId']?.toString() ?? '',
    );
  }
}

class BookingPaymentStatusResult {
  final String status;
  final double? amount;
  final String? razorpayOrderId;
  final String? razorpayPaymentId;

  const BookingPaymentStatusResult({
    required this.status,
    this.amount,
    this.razorpayOrderId,
    this.razorpayPaymentId,
  });

  bool get isPaid => status == 'PAID' || status == 'SUCCESS';

  factory BookingPaymentStatusResult.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] is Map<String, dynamic>)
        ? json['data'] as Map<String, dynamic>
        : json;
    return BookingPaymentStatusResult(
      status: (data['status']?.toString() ?? 'PENDING').toUpperCase(),
      amount: CustomerBookingResult._toDouble(data['amount']),
      razorpayOrderId: data['razorpayOrderId']?.toString(),
      razorpayPaymentId: data['razorpayPaymentId']?.toString(),
    );
  }
}

class DriverBookingService {
  final ApiClient _apiClient;

  DriverBookingService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<FareEstimateResult> estimateFare({
    required double pickupLat,
    required double pickupLng,
    double? dropoffLat,
    double? dropoffLng,
  }) async {
    final response = await _apiClient.post(
      '/bookings/estimate',
      body: {
        'serviceType': 'DRIVER',
        'pickupLat': pickupLat,
        'pickupLng': pickupLng,
        if (dropoffLat != null) 'dropoffLat': dropoffLat,
        if (dropoffLng != null) 'dropoffLng': dropoffLng,
      },
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return FareEstimateResult.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }

    throw DriverBookingException(
      _extractError(response.body, 'Failed to estimate fare (${response.statusCode}).'),
      statusCode: response.statusCode,
    );
  }

  Future<CustomerBookingResult> createBooking({
    required String pickupAddress,
    required double pickupLat,
    required double pickupLng,
    String? dropoffAddress,
    double? dropoffLat,
    double? dropoffLng,
    String? vehicleId,
    DateTime? scheduledAt,
  }) async {
    final response = await _apiClient.post(
      '/bookings/create',
      body: {
        'serviceType': 'DRIVER',
        'pickupAddress': pickupAddress,
        'pickupLat': pickupLat,
        'pickupLng': pickupLng,
        if (dropoffAddress != null && dropoffAddress.trim().isNotEmpty)
          'dropoffAddress': dropoffAddress.trim(),
        if (dropoffLat != null) 'dropoffLat': dropoffLat,
        if (dropoffLng != null) 'dropoffLng': dropoffLng,
        if (vehicleId != null && vehicleId.trim().isNotEmpty)
          'vehicleId': vehicleId.trim(),
        if (scheduledAt != null) 'scheduledAt': scheduledAt.toUtc().toIso8601String(),
      },
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return CustomerBookingResult.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }

    throw DriverBookingException(
      _extractError(response.body, 'Failed to create booking (${response.statusCode}).'),
      statusCode: response.statusCode,
    );
  }

  Future<CustomerBookingResult> getBookingById(String bookingId) async {
    final response = await _apiClient.get('/bookings/$bookingId');
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return CustomerBookingResult.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }

    throw DriverBookingException(
      _extractError(response.body, 'Failed to fetch booking (${response.statusCode}).'),
      statusCode: response.statusCode,
    );
  }

  /// Fetches all bookings for the authenticated customer (`GET /bookings/my`).
  Future<List<CustomerBookingResult>> getMyBookings() async {
    final response = await _apiClient.get('/bookings/my');
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw DriverBookingException(
        _extractError(response.body, 'Failed to fetch bookings (${response.statusCode}).'),
        statusCode: response.statusCode,
      );
    }
    final decoded = jsonDecode(response.body);
    final List<dynamic> items = decoded is Map<String, dynamic> && decoded['data'] is List
        ? decoded['data'] as List<dynamic>
        : (decoded is List ? decoded : const []);
    return items
        .whereType<Map<String, dynamic>>()
        .map(CustomerBookingResult.fromJson)
        .toList();
  }

  /// Queries `GET /bookings/my` and returns the most recent active DRIVER or
  /// MECHANIC booking (`ACCEPTED`, `ARRIVED`, `IN_PROGRESS`, or `PENDING`).
  Future<CustomerBookingResult?> getActiveCrewBooking() async {
    try {
      final items = await getMyBookings();
      const assignedStatuses = {'ACCEPTED', 'ARRIVED', 'IN_PROGRESS'};
      const supportedTypes = {'DRIVER', 'MECHANIC'};
      CustomerBookingResult? pendingMatch;
      for (final booking in items) {
        if (!supportedTypes.contains(booking.serviceType)) continue;
        if (assignedStatuses.contains(booking.status)) {
          return booking;
        }
        if (booking.status == 'PENDING' && pendingMatch == null) {
          pendingMatch = booking;
        }
      }
      return pendingMatch;
    } catch (_) {}
    return null;
  }

  /// Backward-compatible alias for active DRIVER or MECHANIC booking lookup.
  Future<CustomerBookingResult?> getActiveDriverBooking() =>
      getActiveCrewBooking();

  Future<void> cancelBooking(String bookingId, String reason) async {
    final response = await _apiClient.post(
      '/bookings/$bookingId/cancel',
      body: {'reason': reason},
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw DriverBookingException(
        _extractError(response.body, 'Failed to cancel booking (${response.statusCode}).'),
        statusCode: response.statusCode,
      );
    }
  }

  /// Submits a 1–5 star customer rating and optional feedback comment.
  Future<void> rateBooking({
    required String bookingId,
    required int ratingStars,
    String? feedbackComment,
  }) async {
    if (ratingStars < 1 || ratingStars > 5) {
      throw const DriverBookingException('Rating must be between 1 and 5 stars.');
    }

    final trimmedComment = feedbackComment?.trim();
    final response = await _apiClient.post(
      '/bookings/$bookingId/rate',
      body: {
        'ratingStars': ratingStars,
        if (trimmedComment != null && trimmedComment.isNotEmpty)
          'feedbackComment': trimmedComment,
      },
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw DriverBookingException(
        _extractError(response.body, 'Failed to submit rating (${response.statusCode}).'),
        statusCode: response.statusCode,
      );
    }
  }

  /// Files a safety or quality incident report for a booking.
  Future<void> fileIncident({
    required String bookingId,
    required IncidentType type,
    required String description,
    List<String>? evidenceUrls,
  }) async {
    final trimmed = description.trim();
    if (trimmed.isEmpty) {
      throw const DriverBookingException('Please enter a description of the incident.');
    }

    final response = await _apiClient.post(
      '/bookings/$bookingId/incident',
      body: {
        'type': type.apiValue,
        'description': trimmed,
        'evidenceUrls': evidenceUrls ?? const <String>[],
      },
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw DriverBookingException(
        _extractError(response.body, 'Failed to submit incident report (${response.statusCode}).'),
        statusCode: response.statusCode,
      );
    }
  }

  /// Fetches details of a previously filed incident (`GET /incidents/:id`).
  Future<Map<String, dynamic>> getIncidentById(String incidentId) async {
    final response = await _apiClient.get('/incidents/$incidentId');
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return decoded['data'] is Map<String, dynamic>
            ? decoded['data'] as Map<String, dynamic>
            : decoded;
      }
      return const {};
    }
    throw DriverBookingException(
      _extractError(response.body, 'Failed to fetch incident (${response.statusCode}).'),
      statusCode: response.statusCode,
    );
  }

  /// Initiates Razorpay checkout for a COMPLETED booking (`POST /bookings/:id/payment/initiate`).
  Future<BookingPaymentInitResult> initiateBookingPayment(String bookingId) async {
    final response = await _apiClient.post('/bookings/$bookingId/payment/initiate');
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return BookingPaymentInitResult.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }
    throw DriverBookingException(
      _extractError(response.body, 'Failed to initiate booking payment (${response.statusCode}).'),
      statusCode: response.statusCode,
    );
  }

  /// Verifies Razorpay signature & captures booking payment (`POST /bookings/:id/payment/verify`).
  Future<void> verifyBookingPayment({
    required String bookingId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    final response = await _apiClient.post(
      '/bookings/$bookingId/payment/verify',
      body: {
        'razorpayOrderId': razorpayOrderId,
        'razorpayPaymentId': razorpayPaymentId,
        'razorpaySignature': razorpaySignature,
      },
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw DriverBookingException(
        _extractError(response.body, 'Failed to verify booking payment (${response.statusCode}).'),
        statusCode: response.statusCode,
      );
    }
  }

  /// Checks current payment status (`GET /bookings/:id/payment`).
  Future<BookingPaymentStatusResult?> getBookingPaymentStatus(String bookingId) async {
    try {
      final response = await _apiClient.get('/bookings/$bookingId/payment');
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return BookingPaymentStatusResult.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
    } catch (_) {}
    return null;
  }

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
}
