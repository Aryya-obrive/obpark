import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../providers/cart_provider.dart';
import '../providers/user_provider.dart';
import '../Screens/stores/CartLocationMapScreen.dart';

/// Service that monitors whether the user is in a different physical location
/// from their saved/selected store delivery address when they access the Store or Cart.
class StoreLocationMismatchService {
  static bool _isChecking = false;
  static bool _promptDismissedInCurrentSession = false;
  static DateTime? _lastPromptTime;
  static const double _mismatchDistanceMeters = 20000.0; // 20 km threshold

  /// Resets the session flag (e.g., when the user logs in, logs out, or switches accounts).
  static void resetSession() {
    _promptDismissedInCurrentSession = false;
    _lastPromptTime = null;
    _isChecking = false;
  }

  /// Public geocoding helper to resolve any address string into lat/lng coordinates
  static Future<Map<String, double>?> geocodeAddress(String query) async {
    return _forwardGeocode(query);
  }

  /// Checks if the user's current GPS position is significantly different from
  /// their active store address. If mismatched, presents a modern bottom sheet.
  static Future<void> checkLocationMismatch(
    BuildContext context,
    WidgetRef ref, {
    bool force = false,
  }) async {
    if (_isChecking) return;
    if (!force && _promptDismissedInCurrentSession) return;

    // Suppression: don't ask again within 6 hours unless forced
    if (!force && _lastPromptTime != null) {
      final hoursSinceLast = DateTime.now().difference(_lastPromptTime!).inHours;
      if (hoursSinceLast < 6) return;
    }

    final cartState = ref.read(cartProvider);
    final selectedAddress = cartState.selectedAddress;

    // If user has no saved/selected store address, there is no mismatch to prompt
    if (selectedAddress == null) return;

    _isChecking = true;

    try {
      // 1. Check if location services are enabled
      final isServiceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!isServiceEnabled) {
        _isChecking = false;
        return;
      }

      // 2. Check location permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _isChecking = false;
        return;
      }

      // 3. Fetch current device GPS coordinates (with timeout)
      final Position currentPosition = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 8),
        ),
      );

      // 4. Extract saved address coordinates and location details
      double? savedLat;
      double? savedLng;
      if (selectedAddress['latitude'] != null) {
        savedLat = double.tryParse(selectedAddress['latitude'].toString());
      }
      if (selectedAddress['longitude'] != null) {
        savedLng = double.tryParse(selectedAddress['longitude'].toString());
      }

      final String savedCity = (selectedAddress['city'] ?? '').toString().trim();
      final String savedFullAddress =
          (selectedAddress['fullAddress'] ?? selectedAddress['houseNo'] ?? 'Saved Address')
              .toString()
              .trim();
      final String savedLabel = (selectedAddress['label'] ??
              selectedAddress['type'] ??
              (savedCity.isNotEmpty ? savedCity : 'Home'))
          .toString()
          .trim();

      // If coordinates are missing from the saved address, attempt forward geocoding
      if (savedLat == null || savedLng == null) {
        String query = savedFullAddress.isNotEmpty ? savedFullAddress : savedCity;
        if (savedCity.isNotEmpty && !query.toLowerCase().contains(savedCity.toLowerCase())) {
          query = '$query, $savedCity';
        }
        if (query.isNotEmpty) {
          var geocoded = await _forwardGeocode(query);
          // If geocoding full address returned null, fallback to city level geocoding
          if (geocoded == null && savedCity.isNotEmpty && savedCity != query) {
            geocoded = await _forwardGeocode(savedCity);
          }
          if (geocoded != null) {
            savedLat = geocoded['lat'];
            savedLng = geocoded['lng'];
            // Backfill coordinates into selected address for future instant checks
            final updatedAddress = Map<String, dynamic>.from(selectedAddress);
            updatedAddress['latitude'] = savedLat;
            updatedAddress['longitude'] = savedLng;
            ref.read(cartProvider.notifier).setAddress(updatedAddress);
          }
        }
      }

      // 5. Reverse geocode current GPS to get city & human-readable area
      final currentDetails = await _reverseGeocode(
        currentPosition.latitude,
        currentPosition.longitude,
      );
      final currentCity = currentDetails['city'] ?? 'Current Area';
      final currentFormatted = currentDetails['formatted'] ??
          '$currentCity, ${currentDetails['state'] ?? ''}'.trim();

      // 6. Calculate distance and detect mismatch
      bool isMismatch = false;
      double? distanceInMeters;

      if (savedLat != null && savedLng != null) {
        distanceInMeters = Geolocator.distanceBetween(
          currentPosition.latitude,
          currentPosition.longitude,
          savedLat,
          savedLng,
        );
        isMismatch = distanceInMeters > _mismatchDistanceMeters;
      } else if (savedCity.isNotEmpty && currentCity.isNotEmpty) {
        // Fallback: compare city names if geocoding coordinates were unavailable
        final savedNorm = savedCity.toLowerCase();
        final currentNorm = currentCity.toLowerCase();
        isMismatch = !savedNorm.contains(currentNorm) && !currentNorm.contains(savedNorm);
      }

      debugPrint('[LocationMismatchService] Check:');
      debugPrint('  Saved: "$savedFullAddress" ($savedLat, $savedLng), City: "$savedCity"');
      debugPrint('  GPS: (${currentPosition.latitude}, ${currentPosition.longitude}), City: "$currentCity"');
      debugPrint('  Distance: ${distanceInMeters != null ? '${(distanceInMeters / 1000).toStringAsFixed(2)} km' : 'unknown'}');
      debugPrint('  isMismatch: $isMismatch');

      if (!isMismatch) {
        _isChecking = false;
        return;
      }

      // 7. Mismatch detected! Show modern bottom sheet if context is mounted
      if (!context.mounted) {
        _isChecking = false;
        return;
      }

      _lastPromptTime = DateTime.now();

      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (bottomSheetContext) {
          return _LocationMismatchBottomSheet(
            savedLabel: savedLabel,
            savedAddress: savedFullAddress,
            currentCity: currentCity,
            currentFormattedAddress: currentFormatted,
            distanceKm: distanceInMeters != null ? (distanceInMeters / 1000).round() : null,
            onUpdateToCurrent: () {
              Navigator.pop(bottomSheetContext);
              _promptDismissedInCurrentSession = true;

              // Create and apply updated current location address
              final updated = {
                'houseNo': currentFormatted.split(',').first.trim(),
                'landmark': '',
                'name': ref.read(userProvider).name.isNotEmpty
                    ? ref.read(userProvider).name
                    : 'Current Location',
                'contact': ref.read(userProvider).phoneNumber,
                'type': 'Current Location',
                'fullAddress': currentFormatted,
                'city': currentCity,
                'label': currentCity.isNotEmpty ? currentCity : 'Current Location',
                'latitude': currentPosition.latitude,
                'longitude': currentPosition.longitude,
              };

              ref.read(cartProvider.notifier).setAddress(updated);

              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: const Color(0xFF074139),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    content: Row(
                      children: [
                        const Icon(Icons.check_circle_outline, color: Colors.white, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Store location updated to $currentCity',
                            style: const TextStyle(
                              fontFamily: 'Microgramma',
                              fontSize: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    action: SnackBarAction(
                      label: 'Adjust Map',
                      textColor: const Color(0xFF25D366),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CartLocationMapScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                );
              }
            },
            onChooseOnMap: () {
              Navigator.pop(bottomSheetContext);
              _promptDismissedInCurrentSession = true;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CartLocationMapScreen(),
                ),
              );
            },
            onKeepSaved: () {
              Navigator.pop(bottomSheetContext);
              _promptDismissedInCurrentSession = true;
            },
          );
        },
      );
    } catch (e) {
      debugPrint('StoreLocationMismatchService error: $e');
    } finally {
      _isChecking = false;
    }
  }

  static String _resolveMapsApiKey() {
    final envKey = dotenv.isInitialized
        ? (dotenv.maybeGet('MAPS_API_KEY')?.trim() ?? '')
        : '';
    return envKey.isNotEmpty
        ? envKey
        : const String.fromEnvironment('MAPS_API_KEY');
  }

  /// Reverse geocodes coordinates via Google Geocoding API with Nominatim fallback
  static Future<Map<String, String>> _reverseGeocode(double lat, double lon) async {
    final apiKey = _resolveMapsApiKey();

    // 1. Try Google Reverse Geocoding API
    if (apiKey.isNotEmpty) {
      try {
        final uri = Uri.parse(
          'https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lon&key=$apiKey',
        );
        final response = await http.get(uri).timeout(const Duration(seconds: 8));
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final results = data['results'] as List?;
          if (results != null && results.isNotEmpty) {
            final first = results.first;
            final formatted = first['formatted_address'] as String? ?? '';
            final components = first['address_components'] as List? ?? [];

            String city = '';
            String state = '';
            String suburb = '';

            for (final comp in components) {
              final types = List<String>.from(comp['types'] ?? []);
              if (types.contains('locality')) {
                city = comp['long_name'] ?? '';
              } else if (types.contains('sublocality') || types.contains('sublocality_level_1')) {
                suburb = comp['long_name'] ?? '';
              } else if (types.contains('administrative_area_level_1')) {
                state = comp['long_name'] ?? '';
              }
            }

            if (city.isEmpty) city = suburb;
            String displayFormatted = formatted;
            if (suburb.isNotEmpty && city.isNotEmpty && suburb != city) {
              displayFormatted = '$suburb, $city';
            } else if (city.isNotEmpty) {
              displayFormatted = city;
            }

            return {
              'city': city,
              'state': state,
              'suburb': suburb,
              'formatted': displayFormatted,
            };
          }
        }
      } catch (e) {
        debugPrint('[LocationMismatchService] Google Reverse Geocode error: $e');
      }
    }

    // 2. Fallback to Nominatim Reverse Geocoding
    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=json&lat=$lat&lon=$lon',
      );
      final response = await http.get(
        url,
        headers: {'User-Agent': 'OBPARK-App'},
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final address = data['address'] as Map<String, dynamic>? ?? {};

        final city = address['city'] ??
            address['town'] ??
            address['municipality'] ??
            address['city_district'] ??
            address['county'] ??
            '';
        final state = address['state'] ?? '';
        final suburb = address['suburb'] ?? address['neighbourhood'] ?? address['road'] ?? '';

        String formatted = data['display_name'] as String? ?? '';
        if (suburb.isNotEmpty && city.isNotEmpty) {
          formatted = '$suburb, $city';
        } else if (city.isNotEmpty && state.isNotEmpty) {
          formatted = '$city, $state';
        }

        return {
          'city': city.toString(),
          'state': state.toString(),
          'suburb': suburb.toString(),
          'formatted': formatted,
        };
      }
    } catch (_) {}
    return {};
  }

  /// Forward geocodes an address string via Google Places / Google Geocoding / Nominatim
  static Future<Map<String, double>?> _forwardGeocode(String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return null;

    final apiKey = _resolveMapsApiKey();

    // 1. Google Places Text Search (New API)
    if (apiKey.isNotEmpty) {
      try {
        final uri = Uri.parse('https://places.googleapis.com/v1/places:searchText');
        final response = await http.post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'X-Goog-Api-Key': apiKey,
            'Accept-Language': 'en-US,en;q=0.9',
            'X-Goog-FieldMask': 'places.location,places.displayName,places.formattedAddress',
          },
          body: json.encode({
            'textQuery': cleanQuery,
            'maxResultCount': 1,
          }),
        ).timeout(const Duration(seconds: 8));

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final places = data['places'] as List?;
          if (places != null && places.isNotEmpty) {
            final loc = places.first['location'];
            if (loc != null) {
              final lat = (loc['latitude'] as num?)?.toDouble();
              final lng = (loc['longitude'] as num?)?.toDouble();
              if (lat != null && lng != null) {
                debugPrint('[LocationMismatchService] Google Places resolved "$cleanQuery" -> ($lat, $lng)');
                return {'lat': lat, 'lng': lng};
              }
            }
          }
        }
      } catch (e) {
        debugPrint('[LocationMismatchService] Google Places Text Search error: $e');
      }

      // 2. Google Geocoding API
      try {
        final geoUri = Uri.parse(
          'https://maps.googleapis.com/maps/api/geocode/json?address=${Uri.encodeComponent(cleanQuery)}&key=$apiKey',
        );
        final response = await http.get(geoUri).timeout(const Duration(seconds: 8));
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final results = data['results'] as List?;
          if (results != null && results.isNotEmpty) {
            final loc = results.first['geometry']?['location'];
            if (loc != null) {
              final lat = (loc['lat'] as num?)?.toDouble();
              final lng = (loc['lng'] as num?)?.toDouble();
              if (lat != null && lng != null) {
                debugPrint('[LocationMismatchService] Google Geocoding resolved "$cleanQuery" -> ($lat, $lng)');
                return {'lat': lat, 'lng': lng};
              }
            }
          }
        }
      } catch (e) {
        debugPrint('[LocationMismatchService] Google Geocoding error: $e');
      }
    }

    // 3. Fallback to OpenStreetMap / Nominatim
    var osmResult = await _nominatimSearch(cleanQuery);
    if (osmResult != null) return osmResult;

    // 4. Try broader query by stripping flat/room prefix if comma present
    final parts = cleanQuery.split(',');
    if (parts.length > 1) {
      final broaderQuery = parts.sublist(1).join(',').trim();
      if (broaderQuery.isNotEmpty) {
        osmResult = await _nominatimSearch(broaderQuery);
        if (osmResult != null) return osmResult;
      }
    }

    return null;
  }

  static Future<Map<String, double>?> _nominatimSearch(String query) async {
    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/search?format=json&q=${Uri.encodeComponent(query)}&limit=1',
      );
      final response = await http.get(
        url,
        headers: {'User-Agent': 'OBPARK-App'},
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final List list = json.decode(response.body);
        if (list.isNotEmpty) {
          final first = list.first;
          final lat = double.tryParse(first['lat']?.toString() ?? '');
          final lon = double.tryParse(first['lon']?.toString() ?? '');
          if (lat != null && lon != null) {
            return {'lat': lat, 'lng': lon};
          }
        }
      }
    } catch (_) {}
    return null;
  }
}

/// Modern Bottom Sheet presenting the location mismatch prompt
class _LocationMismatchBottomSheet extends StatelessWidget {
  final String savedLabel;
  final String savedAddress;
  final String currentCity;
  final String currentFormattedAddress;
  final int? distanceKm;
  final VoidCallback onUpdateToCurrent;
  final VoidCallback onChooseOnMap;
  final VoidCallback onKeepSaved;

  const _LocationMismatchBottomSheet({
    required this.savedLabel,
    required this.savedAddress,
    required this.currentCity,
    required this.currentFormattedAddress,
    this.distanceKm,
    required this.onUpdateToCurrent,
    required this.onChooseOnMap,
    required this.onKeepSaved,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 20,
            spreadRadius: 2,
            offset: Offset(0, -4),
          ),
        ],
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Header icon + title + dismiss cross
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5F1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFBFE3D7), width: 1.5),
                ),
                child: const Icon(
                  Icons.wrong_location_rounded,
                  color: Color(0xFF074139),
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Different Location Detected',
                      style: TextStyle(
                        fontFamily: 'Microgramma',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF074139),
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'You appear to be in a different area from your saved delivery address.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.grey.shade600,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded, size: 20, color: Colors.grey),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: onKeepSaved,
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Location Comparison Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF7FAF9),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE2EBE7)),
            ),
            child: Column(
              children: [
                // Saved Address Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.home_outlined, size: 16, color: Color(0xFF555555)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  'SAVED STORE ADDRESS ($savedLabel)',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                    color: Color(0xFF777777),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE0E0E0),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'Current',
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF444444),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            savedAddress,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF222222),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // Distance divider badge
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      const Expanded(child: Divider(color: Color(0xFFD6E3DE), thickness: 1)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5F1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFBFE3D7)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.near_me_rounded, size: 12, color: Color(0xFF074139)),
                              const SizedBox(width: 4),
                              Text(
                                distanceKm != null
                                    ? '~$distanceKm km away'
                                    : 'Different location',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF074139),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Expanded(child: Divider(color: Color(0xFFD6E3DE), thickness: 1)),
                    ],
                  ),
                ),

                // Detected Location Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Color(0xFFD8F3E5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.my_location_rounded, size: 16, color: Color(0xFF008955)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Flexible(
                                child: Text(
                                  'CURRENT GPS LOCATION',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                    color: Color(0xFF008955),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFD8F3E5),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'Detected',
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF00754A),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            currentFormattedAddress,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF074139),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Informative helper tip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F8F6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded, size: 15, color: Color(0xFF074139)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Updating ensures accurate product stock, delivery slots, and local store availability.',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Primary Button: Update to Current Location
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: onUpdateToCurrent,
              icon: const Icon(Icons.check_circle_outline_rounded, color: Colors.white, size: 18),
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'Update to $currentCity',
                  style: const TextStyle(
                    fontFamily: 'Microgramma',
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF074139),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // Secondary row: Choose on Map OR Keep Saved
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: OutlinedButton.icon(
                    onPressed: onChooseOnMap,
                    icon: const Icon(Icons.map_outlined, size: 16, color: Color(0xFF074139)),
                    label: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Choose on Map',
                        style: TextStyle(
                          fontFamily: 'Microgramma',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF074139),
                        ),
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF074139), width: 1.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: TextButton(
                    onPressed: onKeepSaved,
                    style: TextButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Keep $savedLabel',
                        style: TextStyle(
                          fontFamily: 'Microgramma',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
