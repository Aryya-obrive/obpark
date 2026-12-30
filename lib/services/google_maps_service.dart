// lib/services/google_maps_service.dart
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../data/services/api_client.dart';

// ─── Models ──────────────────────────────────────────────────────────────────

class EvConnectorInfo {
  final String type;
  final double? maxChargeRateKw;
  final int? count;
  final int? availableCount;

  const EvConnectorInfo({
    required this.type,
    this.maxChargeRateKw,
    this.count,
    this.availableCount,
  });

  String get displayType {
    switch (type.toUpperCase()) {
      case 'EV_CONNECTOR_TYPE_CCS_COMBO_2':
        return 'CCS 2';
      case 'EV_CONNECTOR_TYPE_CCS_COMBO_1':
        return 'CCS 1';
      case 'EV_CONNECTOR_TYPE_TYPE_2':
        return 'Type 2';
      case 'EV_CONNECTOR_TYPE_CHADEMO':
        return 'CHAdeMO';
      case 'EV_CONNECTOR_TYPE_J1772':
        return 'Type 1 (J1772)';
      case 'EV_CONNECTOR_TYPE_TESLA':
        return 'Tesla';
      case 'EV_CONNECTOR_TYPE_WALL_OUTLET':
        return 'Wall Socket';
      default:
        return type
            .replaceFirst('EV_CONNECTOR_TYPE_', '')
            .replaceAll('_', ' ')
            .trim();
    }
  }

  factory EvConnectorInfo.fromJson(Map<String, dynamic> json) {
    return EvConnectorInfo(
      type: json['type']?.toString() ?? 'EV_CONNECTOR_TYPE_OTHER',
      maxChargeRateKw: (json['maxChargeRateKw'] as num?)?.toDouble(),
      count: (json['count'] as num?)?.toInt(),
      availableCount: (json['availableCount'] as num?)?.toInt(),
    );
  }
}

class NearbyPlace {
  final String placeId;
  final String name;
  final String address;
  final LatLng location;
  final double? rating;
  final bool isOpen;
  final List<String> types;
  final int? connectorCount;
  final List<EvConnectorInfo> evConnectors;

  const NearbyPlace({
    required this.placeId,
    required this.name,
    required this.address,
    required this.location,
    this.rating,
    required this.isOpen,
    required this.types,
    this.connectorCount,
    this.evConnectors = const [],
  });

  factory NearbyPlace.fromNewApi(Map<String, dynamic> json) {
    final loc = json['location'];
    final evOpts = json['evChargeOptions'] as Map<String, dynamic>?;
    final rawAgg = evOpts?['connectorAggregation'] as List? ?? const [];
    final connectors = rawAgg
        .whereType<Map<String, dynamic>>()
        .map(EvConnectorInfo.fromJson)
        .toList();
    return NearbyPlace(
      placeId: json['id'] ?? '',
      name: json['displayName']?['text'] ?? 'Unknown',
      address: json['formattedAddress'] ?? json['shortFormattedAddress'] ?? '',
      location: LatLng(
        (loc['latitude'] as num).toDouble(),
        (loc['longitude'] as num).toDouble(),
      ),
      rating: (json['rating'] as num?)?.toDouble(),
      isOpen: json['regularOpeningHours']?['openNow'] ?? true,
      types: List<String>.from(json['types'] ?? []),
      connectorCount: (evOpts?['connectorCount'] as num?)?.toInt(),
      evConnectors: connectors,
    );
  }
}

class NavigationStep {
  final String instruction;
  final String maneuver;
  final int distanceMeters;
  final int durationSeconds;
  final String distanceText;
  final String durationText;
  final LatLng startLocation;
  final LatLng endLocation;
  final List<LatLng> polylinePoints;

  const NavigationStep({
    required this.instruction,
    required this.maneuver,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.distanceText,
    required this.durationText,
    required this.startLocation,
    required this.endLocation,
    required this.polylinePoints,
  });
}

class RouteInfo {
  final String distance;
  final String duration;
  final int distanceMeters;
  final int durationSeconds;
  final List<LatLng> polylinePoints;
  final List<NavigationStep> steps;

  const RouteInfo({
    required this.distance,
    required this.duration,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.polylinePoints,
    this.steps = const [],
  });
}

class PlacePrediction {
  final String placeId;
  final String description;
  final String mainText;
  final String secondaryText;

  const PlacePrediction({
    required this.placeId,
    required this.description,
    required this.mainText,
    required this.secondaryText,
  });
}

// ─── Service ─────────────────────────────────────────────────────────────────

class GoogleMapsService {
  static const Duration _requestTimeout = Duration(seconds: 15);
  static const String defaultMapsBaseUrl = String.fromEnvironment(
    'OBPARK_MAPS_BASE_URL',
    defaultValue: 'https://maps.obpark.in',
  );
  static final Random _secureRandom = Random.secure();

  final String apiKey;
  final String mapsBaseUrl;
  final http.Client _httpClient;
  final Future<String?> Function()? _accessTokenProvider;
  final Future<String?> Function()? _onUnauthorizedRefresh;

  static Future<String?> _defaultAccessToken() async {
    try {
      return await ApiClient().getAccessToken();
    } catch (_) {
      return null;
    }
  }

  static Future<String?> _defaultUnauthorizedRefresh() async {
    try {
      return (await ApiClient().refreshAccessToken())
          ? await ApiClient().getAccessToken()
          : null;
    } catch (_) {
      return null;
    }
  }

  GoogleMapsService(
    this.apiKey, {
    http.Client? client,
    this.mapsBaseUrl = defaultMapsBaseUrl,
    Future<String?> Function()? accessTokenProvider,
    Future<String?> Function()? onUnauthorizedRefresh,
  })  : _httpClient = client ?? http.Client(),
        _accessTokenProvider =
            accessTokenProvider ?? (client == null ? _defaultAccessToken : null),
        _onUnauthorizedRefresh = onUnauthorizedRefresh ??
            (client == null ? _defaultUnauthorizedRefresh : null);

  /// Generates an RFC-4122 v4 UUID suitable for Google Places Autocomplete
  /// session billing (`sessionToken`).
  static String generateSessionToken() {
    final bytes = List<int>.generate(16, (_) => _secureRandom.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40; // Version 4
    bytes[8] = (bytes[8] & 0x3f) | 0x80; // Variant RFC-4122

    String hexByte(int b) => b.toRadixString(16).padLeft(2, '0');
    final hex = bytes.map(hexByte).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
        '${hex.substring(20, 32)}';
  }

  // ─── Places API (New) - Nearby Search ────────────────────────────────────

  Future<List<NearbyPlace>> searchNearby({
    required LatLng location,
    required List<String> includedTypes,
    double radius = 5000,
    int maxResults = 20,
  }) async {
    if (apiKey.trim().isEmpty) return [];
    try {
      final uri = Uri.parse('https://places.googleapis.com/v1/places:searchNearby');
      final body = json.encode({
        'includedTypes': includedTypes,
        'maxResultCount': maxResults,
        'locationRestriction': {
          'circle': {
            'center': {
              'latitude': location.latitude,
              'longitude': location.longitude,
            },
            'radius': radius,
          },
        },
      });

      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'X-Goog-Api-Key': apiKey,
          'Accept-Language': 'en-US,en;q=0.9',
          'X-Goog-FieldMask':
              'places.id,places.displayName,places.formattedAddress,places.shortFormattedAddress,places.location,places.rating,places.regularOpeningHours,places.types,places.evChargeOptions',
        },
        body: body,
      ).timeout(_requestTimeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final places = data['places'] as List? ?? [];
        return places.map((p) => NearbyPlace.fromNewApi(p)).toList();
      } else {
        debugPrint('Nearby Search error ${response.statusCode}: ${response.body}');
        return [];
      }
    } catch (e) {
      debugPrint('searchNearby error: $e');
      return [];
    }
  }

  // ─── Places API (New) - Text Search ──────────────────────────────────────

  Future<List<NearbyPlace>> textSearch({
    required String query,
    LatLng? location,
    double radius = 10000,
    int maxResults = 10,
  }) async {
    try {

      final Map<String, dynamic> bodyMap = {
        'textQuery': query,
        'maxResultCount': maxResults,
      };
      if (location != null) {
        bodyMap['locationBias'] = {
          'circle': {
            'center': {
              'latitude': location.latitude,
              'longitude': location.longitude,
            },
            'radius': radius,
          },
        };
      }

      final response = await http.post(
        Uri.parse('https://places.googleapis.com/v1/places:searchText'),
        headers: {
          'Content-Type': 'application/json',
          'X-Goog-Api-Key': apiKey,
          'Accept-Language': 'en-US,en;q=0.9',
          'X-Goog-FieldMask':
              'places.id,places.displayName,places.formattedAddress,places.shortFormattedAddress,places.location,places.rating,places.regularOpeningHours,places.types,places.evChargeOptions',
        },
        body: json.encode(bodyMap),
      ).timeout(_requestTimeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final places = data['places'] as List? ?? [];
        return places.map((p) => NearbyPlace.fromNewApi(p)).toList();
      } else {
        debugPrint('Text Search error ${response.statusCode}: ${response.body}');
        return [];
      }
    } catch (e) {
      debugPrint('textSearch error: $e');
      return [];
    }
  }

  /// Fetches live EV charging stations around [location] using Google Places
  /// API (New), supporting both type-based nearby lookup and keyword search.
  Future<List<NearbyPlace>> searchEvStations({
    required LatLng location,
    double radius = 10000,
    String? keyword,
  }) async {
    final cleanKeyword = keyword?.trim() ?? '';
    if (cleanKeyword.isNotEmpty) {
      return textSearch(
        query: 'EV charging station $cleanKeyword',
        location: location,
        radius: radius,
        maxResults: 20,
      );
    }
    final nearby = await searchNearby(
      location: location,
      includedTypes: const ['electric_vehicle_charging_station'],
      radius: radius,
      maxResults: 20,
    );
    if (nearby.isNotEmpty) return nearby;
    return textSearch(
      query: 'EV charging station',
      location: location,
      radius: radius,
      maxResults: 20,
    );
  }

  // ─── Places Autocomplete (New API) ─────────────────────────────────────

  Future<List<PlacePrediction>> autocomplete({
    required String input,
    LatLng? location,
    String? sessionToken,
  }) async {
    if (input.trim().length < 2) return [];
    if (apiKey.trim().isEmpty) return [];
    try {
      final Map<String, dynamic> body = {
        'input': input,
        'regionCode': 'IN',
      };
      if (sessionToken != null && sessionToken.isNotEmpty) {
        body['sessionToken'] = sessionToken;
      }
      if (location != null) {
        body['locationBias'] = {
          'circle': {
            'center': {
              'latitude': location.latitude,
              'longitude': location.longitude,
            },
            'radius': 50000.0,
          },
        };
      }

      final response = await _httpClient.post(
        Uri.parse('https://places.googleapis.com/v1/places:autocomplete'),
        headers: {
          'Content-Type': 'application/json',
          'X-Goog-Api-Key': apiKey,
          'Accept-Language': 'en-US,en;q=0.9',
        },
        body: json.encode(body),
      ).timeout(_requestTimeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final suggestions = data['suggestions'] as List? ?? [];
        return suggestions
            .where((s) => s['placePrediction'] != null)
            .map((s) {
          final p = s['placePrediction'];
          final sf = p['structuredFormat'] ?? {};
          return PlacePrediction(
            placeId: p['placeId'] ?? '',
            description: p['text']?['text'] ?? '',
            mainText: sf['mainText']?['text'] ?? p['text']?['text'] ?? '',
            secondaryText: sf['secondaryText']?['text'] ?? '',
          );
        }).toList();
      } else {
        debugPrint('Autocomplete error ${response.statusCode}: ${response.body}');
        return [];
      }
    } catch (e) {
      debugPrint('autocomplete error: $e');
      return [];
    }
  }

  // ─── Place Details → LatLng (New API) ────────────────────────────────

  Future<LatLng?> getPlaceLatLng(
    String placeId, {
    String? sessionToken,
  }) async {
    if (apiKey.trim().isEmpty) return null;
    try {
      final uri = Uri.https(
        'places.googleapis.com',
        '/v1/places/$placeId',
        sessionToken != null && sessionToken.isNotEmpty
            ? {'sessionToken': sessionToken}
            : null,
      );
      final response = await _httpClient.get(
        uri,
        headers: {
          'X-Goog-Api-Key': apiKey,
          'X-Goog-FieldMask': 'id,location',
        },
      ).timeout(_requestTimeout);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final loc = data['location'];
        if (loc != null) {
          return LatLng(
            (loc['latitude'] as num).toDouble(),
            (loc['longitude'] as num).toDouble(),
          );
        }
      } else {
        debugPrint('getPlaceLatLng error ${response.statusCode}: ${response.body}');
      }
      return null;
    } catch (e) {
      debugPrint('getPlaceLatLng error: $e');
      return null;
    }
  }

  // ─── OSRM Routing (obpark-maps) with Google Routes Fallback ──────────────

  Future<RouteInfo?> _getOsrmRoute({
    required LatLng origin,
    required LatLng destination,
  }) async {
    try {
      final base = Uri.parse(mapsBaseUrl);
      final cleanBasePath = base.path.endsWith('/')
          ? base.path.substring(0, base.path.length - 1)
          : base.path;
      final uri = base.replace(
        path: '$cleanBasePath/routing/directions',
        queryParameters: {
          'originLat': origin.latitude.toString(),
          'originLng': origin.longitude.toString(),
          'destLat': destination.latitude.toString(),
          'destLng': destination.longitude.toString(),
        },
      );
      final token = await _accessTokenProvider?.call();
      final headers = (token != null && token.trim().isNotEmpty)
          ? {'Authorization': 'Bearer ${token.trim()}'}
          : null;
      var response =
          await _httpClient.get(uri, headers: headers).timeout(_requestTimeout);
      if (response.statusCode == 401 && _onUnauthorizedRefresh != null) {
        final refreshedToken = await _onUnauthorizedRefresh();
        if (refreshedToken != null && refreshedToken.trim().isNotEmpty) {
          response = await _httpClient
              .get(
                uri,
                headers: {'Authorization': 'Bearer ${refreshedToken.trim()}'},
              )
              .timeout(_requestTimeout);
        }
      }
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final rawCoords = data['geometry']?['coordinates'] as List? ?? [];
        final polyPoints = <LatLng>[];
        for (final pair in rawCoords) {
          if (pair is List && pair.length >= 2) {
            final lng = (pair[0] as num).toDouble();
            final lat = (pair[1] as num).toDouble();
            polyPoints.add(LatLng(lat, lng));
          }
        }
        if (polyPoints.isNotEmpty) {
          final distMeters = (data['distanceMeters'] as num?)?.round() ??
              (((data['distanceKm'] as num?)?.toDouble() ?? 0) * 1000).round();
          final durSec = (data['durationSeconds'] as num?)?.round() ??
              (((data['durationMinutes'] as num?)?.toDouble() ?? 0) * 60).round();
          return RouteInfo(
            distanceMeters: distMeters,
            durationSeconds: durSec,
            distance: _formatDistance(distMeters),
            duration: _formatDuration(durSec),
            polylinePoints: polyPoints,
          );
        }
      } else {
        debugPrint('OSRM directions error ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      debugPrint('OSRM directions error: $e');
    }
    return null;
  }

  Future<RouteInfo?> getRoute({
    required LatLng origin,
    required LatLng destination,
    bool includeSteps = false,
  }) async {
    // 1. Try obpark-maps OSRM engine first ($0 Google billing) unless turn-by-turn steps are needed
    RouteInfo? osrmFallback;
    if (!includeSteps) {
      final osrmRoute = await _getOsrmRoute(
        origin: origin,
        destination: destination,
      );
      if (osrmRoute != null) {
        if (osrmRoute.polylinePoints.length > 2 ||
            osrmRoute.distanceMeters <= 120 ||
            apiKey.trim().isEmpty) {
          return osrmRoute;
        }
        osrmFallback = osrmRoute;
      }
    }

    if (apiKey.trim().isEmpty) return osrmFallback;

    // 2. Fallback / turn-by-turn steps via Google Routes API v2
    try {
      final response = await _httpClient.post(
        Uri.parse('https://routes.googleapis.com/directions/v2:computeRoutes'),
        headers: {
          'Content-Type': 'application/json',
          'X-Goog-Api-Key': apiKey,
          'Accept-Language': 'en-US,en;q=0.9',
          'X-Goog-FieldMask':
              'routes.duration,routes.distanceMeters,routes.polyline.encodedPolyline,'
              'routes.legs.steps.navigationInstruction,routes.legs.steps.distanceMeters,'
              'routes.legs.steps.staticDuration,routes.legs.steps.startLocation,'
              'routes.legs.steps.endLocation,routes.legs.steps.polyline.encodedPolyline',
        },
        body: json.encode({
          'origin': {
            'location': {
              'latLng': {
                'latitude': origin.latitude,
                'longitude': origin.longitude,
              }
            }
          },
          'destination': {
            'location': {
              'latLng': {
                'latitude': destination.latitude,
                'longitude': destination.longitude,
              }
            }
          },
          'travelMode': 'DRIVE',
          'languageCode': 'en-US',
          'units': 'METRIC',
          'computeAlternativeRoutes': false,
        }),
      ).timeout(_requestTimeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final routes = data['routes'] as List? ?? [];
        if (routes.isNotEmpty) {
          final route = routes[0];
          final distMeters = route['distanceMeters'] as int? ?? 0;
          final durStr = route['duration'] as String? ?? '0s';
          final durSec = int.tryParse(durStr.replaceAll('s', '')) ?? 0;
          final encoded = route['polyline']?['encodedPolyline'] as String? ?? '';
          final polyPoints = _decodePolyline(encoded);

          final steps = <NavigationStep>[];
          final legs = route['legs'] as List? ?? [];
          if (legs.isNotEmpty) {
            final legSteps = legs[0]['steps'] as List? ?? [];
            for (final s in legSteps) {
              final nav = s['navigationInstruction'] ?? {};
              final instruction = _cleanHtml(nav['instructions'] as String? ?? 'Continue on route');
              final maneuver = (nav['maneuver'] as String? ?? 'STRAIGHT').toUpperCase();
              final sDist = s['distanceMeters'] as int? ?? 0;
              final sDurStr = s['staticDuration'] as String? ?? '0s';
              final sDurSec = int.tryParse(sDurStr.replaceAll('s', '')) ?? 0;

              final startL = s['startLocation']?['latLng'];
              final endL = s['endLocation']?['latLng'];
              final startLoc = startL != null
                  ? LatLng((startL['latitude'] as num).toDouble(), (startL['longitude'] as num).toDouble())
                  : origin;
              final endLoc = endL != null
                  ? LatLng((endL['latitude'] as num).toDouble(), (endL['longitude'] as num).toDouble())
                  : destination;

              final stepEnc = s['polyline']?['encodedPolyline'] as String?;
              final stepPts = (stepEnc != null && stepEnc.isNotEmpty)
                  ? _decodePolyline(stepEnc)
                  : <LatLng>[startLoc, endLoc];

              steps.add(NavigationStep(
                instruction: instruction,
                maneuver: maneuver,
                distanceMeters: sDist,
                durationSeconds: sDurSec,
                distanceText: _formatDistance(sDist),
                durationText: _formatDuration(sDurSec),
                startLocation: startLoc,
                endLocation: endLoc,
                polylinePoints: stepPts,
              ));
            }
          }

          return RouteInfo(
            distanceMeters: distMeters,
            durationSeconds: durSec,
            distance: _formatDistance(distMeters),
            duration: _formatDuration(durSec),
            polylinePoints: polyPoints,
            steps: steps,
          );
        }
      }
    } catch (e) {
      debugPrint('Routes API computeRoutes error: $e');
    }

    // 2. Fallback to Google Directions API
    try {
      final uri = Uri.parse(
        'https://maps.googleapis.com/maps/api/directions/json'
        '?origin=${origin.latitude},${origin.longitude}'
        '&destination=${destination.latitude},${destination.longitude}'
        '&mode=driving'
        '&language=en'
        '&units=metric'
        '&key=$apiKey',
      );
      final response = await _httpClient.get(uri).timeout(_requestTimeout);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final routes = data['routes'] as List? ?? [];
        if (routes.isNotEmpty) {
          final route = routes[0];
          final leg = (route['legs'] as List? ?? []).firstOrNull ?? {};
          final distMeters = (leg['distance']?['value'] as num?)?.toInt() ?? 0;
          final durSec = (leg['duration']?['value'] as num?)?.toInt() ?? 0;
          final distText = leg['distance']?['text'] as String? ?? _formatDistance(distMeters);
          final durText = leg['duration']?['text'] as String? ?? _formatDuration(durSec);
          final overviewPoly = route['overview_polyline']?['points'] as String? ?? '';
          final polyPoints = _decodePolyline(overviewPoly);

          final steps = <NavigationStep>[];
          final legSteps = leg['steps'] as List? ?? [];
          for (final s in legSteps) {
            final instruction = _cleanHtml(s['html_instructions'] as String? ?? 'Continue on route');
            final maneuver = (s['maneuver'] as String? ?? 'STRAIGHT').toUpperCase().replaceAll('-', '_');
            final sDist = (s['distance']?['value'] as num?)?.toInt() ?? 0;
            final sDur = (s['duration']?['value'] as num?)?.toInt() ?? 0;
            final sDistText = s['distance']?['text'] as String? ?? _formatDistance(sDist);
            final sDurText = s['duration']?['text'] as String? ?? _formatDuration(sDur);

            final sStart = s['start_location'];
            final sEnd = s['end_location'];
            final startLoc = sStart != null
                ? LatLng((sStart['lat'] as num).toDouble(), (sStart['lng'] as num).toDouble())
                : origin;
            final endLoc = sEnd != null
                ? LatLng((sEnd['lat'] as num).toDouble(), (sEnd['lng'] as num).toDouble())
                : destination;

            final stepPoly = s['polyline']?['points'] as String?;
            final stepPts = (stepPoly != null && stepPoly.isNotEmpty)
                ? _decodePolyline(stepPoly)
                : <LatLng>[startLoc, endLoc];

            steps.add(NavigationStep(
              instruction: instruction,
              maneuver: maneuver,
              distanceMeters: sDist,
              durationSeconds: sDur,
              distanceText: sDistText,
              durationText: sDurText,
              startLocation: startLoc,
              endLocation: endLoc,
              polylinePoints: stepPts,
            ));
          }

          return RouteInfo(
            distanceMeters: distMeters,
            durationSeconds: durSec,
            distance: distText,
            duration: durText,
            polylinePoints: polyPoints,
            steps: steps,
          );
        }
      }
    } catch (e) {
      debugPrint('Directions API error: $e');
    }

    return osrmFallback;
  }

  // ─── Geocoding API - Reverse Geocode LatLng → Address ───────────────────

  Future<String?> reverseGeocode(LatLng coords) async {
    if (apiKey.trim().isEmpty) return null;
    try {
      final uri = Uri.parse(
        'https://maps.googleapis.com/maps/api/geocode/json'
        '?latlng=${coords.latitude},${coords.longitude}'
        '&key=$apiKey',
      );
      final response = await http.get(uri).timeout(_requestTimeout);
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final results = data['results'] as List? ?? [];
        if (results.isNotEmpty) {
          return results[0]['formatted_address'] as String?;
        }
      }
      return null;
    } catch (e) {
      debugPrint('reverseGeocode error: $e');
      return null;
    }
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────

  String _cleanHtml(String htmlString) {
    return htmlString
        .replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  String _formatDistance(int meters) {
    if (meters < 1000) return '$meters m';
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }

  String _formatDuration(int seconds) {
    if (seconds < 60) return '$seconds sec';
    final mins = seconds ~/ 60;
    if (mins < 60) return '$mins min';
    final hrs = mins ~/ 60;
    final rem = mins % 60;
    return rem == 0 ? '$hrs hr' : '$hrs hr $rem min';
  }

  List<LatLng> _decodePolyline(String encoded) {
    final points = <LatLng>[];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;
    while (index < len) {
      int shift = 0, result = 0, b;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      lat += (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      lng += (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      points.add(LatLng(lat / 1e5, lng / 1e5));
    }
    return points;
  }
}
