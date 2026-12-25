import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import '../Screens/homescreen/book_driver/BookDriverChooseLocationScreen.dart';
import '../Screens/homescreen/book_mechanic/BookMechanicScreen.dart';
import '../Screens/homescreen/book_mechanic/BookMechanicVehicleDetailsScreen.dart';
import '../data/services/api_client.dart';
import 'notification_service.dart';

/// Typed payload parsed from an incoming `https://obpark.in/app/book?...` link.
sealed class BookingDeepLinkPayload {
  const BookingDeepLinkPayload();
}

/// Pre-filled parameters for the Book a Driver flow.
class DriverDeepLinkPayload extends BookingDeepLinkPayload {
  final String? pickupAddress;
  final double? pickupLat;
  final double? pickupLng;
  final String? dropoffAddress;
  final double? dropoffLat;
  final double? dropoffLng;

  const DriverDeepLinkPayload({
    this.pickupAddress,
    this.pickupLat,
    this.pickupLng,
    this.dropoffAddress,
    this.dropoffLat,
    this.dropoffLng,
  });
}

/// Pre-filled parameters for the Book a Mechanic flow.
class MechanicDeepLinkPayload extends BookingDeepLinkPayload {
  /// Mapped OBPARK service title, or `null` when `type=repairs` / unmapped.
  final String? serviceTitle;
  final String? locationAddress;
  final double? lat;
  final double? lng;

  const MechanicDeepLinkPayload({
    this.serviceTitle,
    this.locationAddress,
    this.lat,
    this.lng,
  });
}

/// Handles Android App Links and iOS Universal Links for `https://obpark.in/app/*`.
class DeepLinkService {
  DeepLinkService._();
  static final DeepLinkService instance = DeepLinkService._();

  static const Map<String, String?> _mechanicTypeMap = {
    'servicing': 'General Service',
    'diagnostics': 'Car Inspection',
    'ac': 'AC Service',
    'tyre': 'Tyre Service',
    'battery': 'Battery Service',
    'repairs': null,
  };

  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSub;
  bool _initialized = false;
  bool _isHomeMounted = false;
  BookingDeepLinkPayload? _pendingPayload;

  /// Parses an incoming URI into a [BookingDeepLinkPayload], or `null` if invalid.
  static BookingDeepLinkPayload? parseUri(Uri uri) {
    if (uri.scheme.toLowerCase() != 'https') return null;
    final host = uri.host.toLowerCase();
    if (host != 'obpark.in' && host != 'www.obpark.in') return null;

    final normalizedPath = uri.path.endsWith('/') && uri.path.length > 1
        ? uri.path.substring(0, uri.path.length - 1)
        : uri.path;
    if (normalizedPath != '/app/book') return null;

    final params = uri.queryParameters;
    final service = params['service']?.trim().toLowerCase();

    if (service == 'driver') {
      return DriverDeepLinkPayload(
        pickupAddress: _cleanText(params['pickup']),
        pickupLat: _parseCoord(params['pickup_lat']),
        pickupLng: _parseCoord(params['pickup_lng']),
        dropoffAddress: _cleanText(params['drop']),
        dropoffLat: _parseCoord(params['drop_lat']),
        dropoffLng: _parseCoord(params['drop_lng']),
      );
    }

    if (service == 'mechanic') {
      final rawType = params['type']?.trim().toLowerCase();
      final mappedTitle =
          rawType != null && _mechanicTypeMap.containsKey(rawType)
              ? _mechanicTypeMap[rawType]
              : null;
      return MechanicDeepLinkPayload(
        serviceTitle: mappedTitle,
        locationAddress: _cleanText(params['location']),
        lat: _parseCoord(params['lat']),
        lng: _parseCoord(params['lng']),
      );
    }

    return null;
  }

  static String? _cleanText(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  static double? _parseCoord(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final parsed = double.tryParse(value.trim());
    return (parsed != null && parsed.isFinite) ? parsed : null;
  }

  /// Initializes cold-start and warm-stream deep-link listeners.
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        final payload = parseUri(initialUri);
        if (payload != null) {
          _pendingPayload = payload;
        }
      }
    } catch (e) {
      debugPrint('[DeepLinkService] getInitialLink error: $e');
    }

    _linkSub = _appLinks.uriLinkStream.listen(
      _onIncomingUri,
      onError: (Object err) {
        debugPrint('[DeepLinkService] uriLinkStream error: $err');
      },
    );
  }

  Future<void> _onIncomingUri(Uri uri) async {
    final payload = parseUri(uri);
    if (payload == null) return;

    final token = await ApiClient().getAccessToken();
    final isLoggedIn = token != null && token.isNotEmpty;
    final navState = NotificationService.navigatorKey.currentState;

    if (isLoggedIn && _isHomeMounted && navState != null) {
      _pendingPayload = null;
      _pushPayloadRoute(navState, payload);
      return;
    }

    // Store until the user finishes Splash / Onboarding / Login / OTP.
    _pendingPayload = payload;
  }

  /// Marks [ObparkHomeScreen] mounted and opens any pending deep link.
  void onHomeMounted(BuildContext context) {
    _isHomeMounted = true;
    consumePendingDeepLink(context);
  }

  /// Marks [ObparkHomeScreen] disposed.
  void onHomeDisposed() {
    _isHomeMounted = false;
  }

  /// Consumes any pending deep link and navigates to the pre-filled screen.
  void consumePendingDeepLink(BuildContext context) {
    final payload = consumePendingPayload();
    if (payload == null || !context.mounted) return;
    _pushPayloadRoute(Navigator.of(context), payload);
  }

  /// Returns and clears the pending deep-link payload (exposed for testing).
  @visibleForTesting
  BookingDeepLinkPayload? consumePendingPayload() {
    final payload = _pendingPayload;
    _pendingPayload = null;
    return payload;
  }

  /// Sets a pending payload directly (exposed for unit tests).
  @visibleForTesting
  void setPendingPayloadForTest(BookingDeepLinkPayload? payload) {
    _pendingPayload = payload;
  }

  void _pushPayloadRoute(
    NavigatorState navigator,
    BookingDeepLinkPayload payload,
  ) {
    switch (payload) {
      case DriverDeepLinkPayload():
        navigator.push(
          MaterialPageRoute(
            builder: (_) => BookDriverChooseLocationScreen(
              isImmediate: true,
              initialPickupAddress: payload.pickupAddress,
              initialPickupLat: payload.pickupLat,
              initialPickupLng: payload.pickupLng,
              initialDropoffAddress: payload.dropoffAddress,
              initialDropoffLat: payload.dropoffLat,
              initialDropoffLng: payload.dropoffLng,
            ),
          ),
        );
      case MechanicDeepLinkPayload():
        if (payload.serviceTitle != null) {
          navigator.push(
            MaterialPageRoute(
              builder: (_) => BookMechanicVehicleDetailsScreen(
                serviceTitle: payload.serviceTitle!,
                initialLocationAddress: payload.locationAddress,
                initialLat: payload.lat,
                initialLng: payload.lng,
              ),
            ),
          );
        } else {
          navigator.push(
            MaterialPageRoute(
              builder: (_) => BookMechanicScreen(
                initialLocationAddress: payload.locationAddress,
                initialLat: payload.lat,
                initialLng: payload.lng,
              ),
            ),
          );
        }
    }
  }

  void dispose() {
    _linkSub?.cancel();
    _linkSub = null;
    _initialized = false;
  }
}
