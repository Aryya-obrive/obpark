import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:ob_park/data/services/driver_booking_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ActiveDriverTrip {
  final dynamic driverPreference;
  final String preferenceId;
  final String preferenceTitle;
  final String preferenceSubtitle;
  final String preferencePriceText;
  final String pickupLocation;
  final String dropoffLocation;
  final String tripType;
  final bool isImmediate;
  final String? timeEstimate;
  final DateTime? scheduledDateTime;
  final String bookingId;
  final String? bookingCode;
  final String? startOtp;
  final String? driverName;
  final String? driverPhone;
  final double? driverRating;
  final String? driverPhotoUrl;
  final double? estimatedFare;
  final double? pickupLat;
  final double? pickupLng;
  final double? dropoffLat;
  final double? dropoffLng;
  final String status;
  final String serviceType;

  ActiveDriverTrip({
    this.driverPreference,
    String? preferenceId,
    String? preferenceTitle,
    String? preferenceSubtitle,
    String? preferencePriceText,
    required this.pickupLocation,
    required this.dropoffLocation,
    required this.tripType,
    required this.isImmediate,
    this.timeEstimate,
    this.scheduledDateTime,
    required this.bookingId,
    this.bookingCode,
    this.startOtp,
    this.driverName,
    this.driverPhone,
    this.driverRating,
    this.driverPhotoUrl,
    this.estimatedFare,
    this.pickupLat,
    this.pickupLng,
    this.dropoffLat,
    this.dropoffLng,
    this.status = 'ACCEPTED',
    this.serviceType = 'DRIVER',
  })  : preferenceId = preferenceId ??
            (driverPreference != null ? (driverPreference.id as String? ?? 'sedan') : 'sedan'),
        preferenceTitle = preferenceTitle ??
            (driverPreference != null ? (driverPreference.title as String? ?? 'Standard Driver') : 'Standard Driver'),
        preferenceSubtitle = preferenceSubtitle ??
            (driverPreference != null ? (driverPreference.subtitle as String? ?? '') : ''),
        preferencePriceText = preferencePriceText ??
            (driverPreference != null
                ? (driverPreference.priceText as String? ?? '₹0')
                : (estimatedFare != null ? '₹${estimatedFare.toStringAsFixed(0)}' : '₹0'));

  Map<String, dynamic> toJson() => {
        'preferenceId': preferenceId,
        'preferenceTitle': preferenceTitle,
        'preferenceSubtitle': preferenceSubtitle,
        'preferencePriceText': preferencePriceText,
        'pickupLocation': pickupLocation,
        'dropoffLocation': dropoffLocation,
        'tripType': tripType,
        'isImmediate': isImmediate,
        'timeEstimate': timeEstimate,
        'scheduledDateTime': scheduledDateTime?.toIso8601String(),
        'bookingId': bookingId,
        'bookingCode': bookingCode,
        'startOtp': startOtp,
        'driverName': driverName,
        'driverPhone': driverPhone,
        'driverRating': driverRating,
        'driverPhotoUrl': driverPhotoUrl,
        'estimatedFare': estimatedFare,
        'pickupLat': pickupLat,
        'pickupLng': pickupLng,
        'dropoffLat': dropoffLat,
        'dropoffLng': dropoffLng,
        'status': status,
        'serviceType': serviceType,
      };

  factory ActiveDriverTrip.fromJson(Map<String, dynamic> json) {
    return ActiveDriverTrip(
      preferenceId: json['preferenceId'] as String? ?? 'sedan',
      preferenceTitle: json['preferenceTitle'] as String? ?? 'Standard Driver',
      preferenceSubtitle: json['preferenceSubtitle'] as String? ?? '',
      preferencePriceText: json['preferencePriceText'] as String? ?? '₹0',
      pickupLocation: json['pickupLocation'] as String? ?? '',
      dropoffLocation: json['dropoffLocation'] as String? ?? '',
      tripType: json['tripType'] as String? ?? 'One Way',
      isImmediate: json['isImmediate'] as bool? ?? true,
      timeEstimate: json['timeEstimate'] as String?,
      scheduledDateTime: json['scheduledDateTime'] != null
          ? DateTime.tryParse(json['scheduledDateTime'].toString())
          : null,
      bookingId: json['bookingId'] as String? ?? '',
      bookingCode: json['bookingCode'] as String?,
      startOtp: json['startOtp'] as String?,
      driverName: json['driverName'] as String?,
      driverPhone: json['driverPhone'] as String?,
      driverRating: (json['driverRating'] as num?)?.toDouble(),
      driverPhotoUrl: json['driverPhotoUrl'] as String?,
      estimatedFare: (json['estimatedFare'] as num?)?.toDouble(),
      pickupLat: (json['pickupLat'] as num?)?.toDouble(),
      pickupLng: (json['pickupLng'] as num?)?.toDouble(),
      dropoffLat: (json['dropoffLat'] as num?)?.toDouble(),
      dropoffLng: (json['dropoffLng'] as num?)?.toDouble(),
      status: json['status'] as String? ?? 'ACCEPTED',
      serviceType: (json['serviceType'] as String? ?? 'DRIVER').toUpperCase(),
    );
  }

  factory ActiveDriverTrip.fromBooking(CustomerBookingResult booking) {
    final fare = booking.estimatedFare;
    final normalizedType = booking.serviceType.toUpperCase() == 'MECHANIC'
        ? 'MECHANIC'
        : 'DRIVER';
    return ActiveDriverTrip(
      preferenceId: normalizedType == 'MECHANIC' ? 'mechanic' : 'sedan',
      preferenceTitle: normalizedType == 'MECHANIC'
          ? 'Mechanic Service'
          : 'Driver Service',
      preferenceSubtitle: '',
      preferencePriceText: fare > 0 ? '₹${fare.toStringAsFixed(0)}' : '₹0',
      pickupLocation: booking.pickupAddress,
      dropoffLocation: booking.dropoffAddress ?? '',
      tripType: normalizedType == 'MECHANIC' ? 'Roadside Repair' : 'One Way',
      isImmediate: true,
      bookingId: booking.id,
      bookingCode: booking.bookingCode,
      startOtp: booking.startOtp,
      driverName: booking.crewName,
      driverPhone: booking.crewPhone,
      driverRating: booking.crewRating,
      driverPhotoUrl: booking.crewPhotoUrl,
      estimatedFare: fare,
      pickupLat: booking.pickupLat,
      pickupLng: booking.pickupLng,
      dropoffLat: booking.dropoffLat,
      dropoffLng: booking.dropoffLng,
      status: booking.status.toUpperCase(),
      serviceType: normalizedType,
    );
  }

  ActiveDriverTrip copyWith({
    String? status,
    String? bookingCode,
    String? startOtp,
    String? driverName,
    String? driverPhone,
    double? driverRating,
    String? driverPhotoUrl,
    double? estimatedFare,
  }) {
    return ActiveDriverTrip(
      driverPreference: driverPreference,
      preferenceId: preferenceId,
      preferenceTitle: preferenceTitle,
      preferenceSubtitle: preferenceSubtitle,
      preferencePriceText: preferencePriceText,
      pickupLocation: pickupLocation,
      dropoffLocation: dropoffLocation,
      tripType: tripType,
      isImmediate: isImmediate,
      timeEstimate: timeEstimate,
      scheduledDateTime: scheduledDateTime,
      bookingId: bookingId,
      bookingCode: bookingCode ?? this.bookingCode,
      startOtp: startOtp ?? this.startOtp,
      driverName: driverName ?? this.driverName,
      driverPhone: driverPhone ?? this.driverPhone,
      driverRating: driverRating ?? this.driverRating,
      driverPhotoUrl: driverPhotoUrl ?? this.driverPhotoUrl,
      estimatedFare: estimatedFare ?? this.estimatedFare,
      pickupLat: pickupLat,
      pickupLng: pickupLng,
      dropoffLat: dropoffLat,
      dropoffLng: dropoffLng,
      status: status ?? this.status,
      serviceType: serviceType,
    );
  }
}

class ActiveDriverTripStore {
  ActiveDriverTripStore._();
  static final ActiveDriverTripStore instance = ActiveDriverTripStore._();

  static const String _storageKey = 'active_driver_trip_v1';
  static const Set<String> _resumableStatuses = {
    'ACCEPTED',
    'ARRIVED',
    'IN_PROGRESS',
  };

  final ValueNotifier<ActiveDriverTrip?> activeTrip = ValueNotifier(null);

  void setActiveTrip(ActiveDriverTrip trip) {
    activeTrip.value = trip;
    _persist(trip);
  }

  void updateFromBooking(CustomerBookingResult booking) {
    final current = activeTrip.value;
    if (current == null || current.bookingId != booking.id) return;
    final normalized = booking.status.toUpperCase();
    if (normalized == 'CANCELLED') {
      clear();
      return;
    }
    final updated = current.copyWith(
      status: normalized,
      bookingCode:
          booking.bookingCode.isNotEmpty ? booking.bookingCode : current.bookingCode,
      startOtp: booking.startOtp ?? current.startOtp,
      driverName: booking.crewName ?? current.driverName,
      driverPhone: booking.crewPhone ?? current.driverPhone,
      driverRating: booking.crewRating ?? current.driverRating,
      driverPhotoUrl: booking.crewPhotoUrl ?? current.driverPhotoUrl,
      estimatedFare: booking.estimatedFare,
    );
    activeTrip.value = updated;
    _persist(updated);
  }

  void updateStatus(String status) {
    final current = activeTrip.value;
    if (current == null) return;
    final normalized = status.toUpperCase();
    if (normalized == 'CANCELLED') {
      clear();
      return;
    }
    final updated = current.copyWith(status: normalized);
    activeTrip.value = updated;
    _persist(updated);
  }

  void clear() {
    activeTrip.value = null;
    _clearPersisted();
  }

  /// Restores an active driver trip after app restart, verifying its live state
  /// against the backend (`GET /bookings/:id` and `GET /bookings/my`).
  Future<ActiveDriverTrip?> restoreAndSync(
    DriverBookingService bookingService,
  ) async {
    ActiveDriverTrip? candidate;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          final parsed = ActiveDriverTrip.fromJson(decoded);
          if (parsed.bookingId.isNotEmpty) {
            if (_resumableStatuses.contains(parsed.status.toUpperCase())) {
              candidate = parsed;
            } else {
              clear();
            }
          }
        }
      }
    } catch (_) {}

    if (candidate != null) {
      try {
        final latest = await bookingService.getBookingById(candidate.bookingId);
        final status = latest.status.toUpperCase();
        if (_resumableStatuses.contains(status)) {
          final synced = candidate.copyWith(
            status: status,
            bookingCode: latest.bookingCode.isNotEmpty
                ? latest.bookingCode
                : candidate.bookingCode,
            startOtp: latest.startOtp ?? candidate.startOtp,
            driverName: latest.crewName ?? candidate.driverName,
            driverPhone: latest.crewPhone ?? candidate.driverPhone,
            driverRating: latest.crewRating ?? candidate.driverRating,
            driverPhotoUrl: latest.crewPhotoUrl ?? candidate.driverPhotoUrl,
            estimatedFare: latest.estimatedFare,
          );
          setActiveTrip(synced);
          return synced;
        } else {
          clear();
          return null;
        }
      } catch (_) {
        // Offline or transient error: keep cached trip so banner/resume still works
        if (_resumableStatuses.contains(candidate.status.toUpperCase())) {
          activeTrip.value = candidate;
          return candidate;
        }
      }
    }

    // Fallback: query backend `GET /bookings/my` in case cache was cleared
    final backendActive = await bookingService.getActiveCrewBooking();
    if (backendActive != null) {
      final synced = ActiveDriverTrip.fromBooking(backendActive);
      setActiveTrip(synced);
      return synced;
    }

    return null;
  }

  Future<void> _persist(ActiveDriverTrip trip) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(trip.toJson()));
    } catch (_) {}
  }

  Future<void> _clearPersisted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_storageKey);
    } catch (_) {}
  }
}
