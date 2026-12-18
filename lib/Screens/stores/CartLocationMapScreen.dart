import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'CartAddAddressScreen.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class CartLocationMapScreen extends StatefulWidget {
  const CartLocationMapScreen({super.key});

  @override
  State<CartLocationMapScreen> createState() => _CartLocationMapScreenState();
}

class _CartLocationMapScreenState extends State<CartLocationMapScreen> {
  bool _isLocationShared = false;
  GoogleMapController? _mapController;
  Position? _currentPosition;
  final Set<Marker> _markers = {};
  String _resolvedAddress = 'Locating...';
  String _resolvedCityState = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkExistingPermission();
  }

  Future<void> _checkExistingPermission() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
        if (mounted) {
          setState(() {
            _isLocationShared = true;
            _isLoading = true;
          });
        }
        _determinePosition();
      }
    } catch (_) {}
  }

  Future<void> _determinePosition() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
        Position position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
        );
        setState(() {
          _currentPosition = position;
          _markers.clear();
          _markers.add(
            Marker(
              markerId: const MarkerId('current_location'),
              position: LatLng(position.latitude, position.longitude),
            ),
          );
        });

        _mapController?.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: LatLng(position.latitude, position.longitude),
              zoom: 15.0,
            ),
          ),
        );

        await _reverseGeocode(position.latitude, position.longitude);
      } else {
        setState(() {
          _isLoading = false;
          _resolvedAddress = 'Location permission denied';
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _resolvedAddress = 'Failed to fetch location';
      });
    }
  }

  Future<void> _reverseGeocode(double lat, double lon) async {
    try {
      final url = Uri.parse('https://nominatim.openstreetmap.org/reverse?format=json&lat=$lat&lon=$lon');
      final response = await http
          .get(url, headers: {'User-Agent': 'OBPARK-App'})
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final displayName = data['display_name'] as String;
        final address = data['address'] as Map<String, dynamic>;
        final city = address['city'] ?? address['town'] ?? address['village'] ?? address['suburb'] ?? '';
        final state = address['state'] ?? '';
        final postcode = address['postcode'] ?? '';

        setState(() {
          _resolvedAddress = displayName;
          _resolvedCityState = '$city, $state $postcode'.trim();
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
          _resolvedAddress = 'Address lookup failed';
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _resolvedAddress = 'Address lookup error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const CustomBackButton(),
      ),
      body: Stack(
        children: [
          // Live Google Map Background
          Positioned.fill(
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _currentPosition != null
                    ? LatLng(_currentPosition!.latitude, _currentPosition!.longitude)
                    : const LatLng(19.1154, 72.8727), // Marol default
                zoom: 13.0,
              ),
              myLocationEnabled: _isLocationShared,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              markers: _markers,
              onMapCreated: (GoogleMapController controller) {
                _mapController = controller;
              },
            ),
          ),

          // Loading Overlay
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(color: AppColors.brandContrast),
            ),

          // Bottom Sheet
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!_isLocationShared) ...[
                      const Center(
                        child: Text(
                          'Allow Location Access',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Center(
                        child: Text(
                          'Turn on exact location access for a better\nexperience while using the app',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppColors.brandPrimary, AppColors.brandPrimary],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _isLocationShared = true;
                                _isLoading = true;
                              });
                              _determinePosition();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            child: const Text(
                              'Share my location',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppColors.brandContrast,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ] else ...[
                      const Text(
                        'Selected Location',
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.location_on, color: AppColors.brandContrast, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _resolvedAddress,
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 12,
                                    color: AppColors.textPrimary,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                if (_resolvedCityState.isNotEmpty)
                                  Text(
                                    _resolvedCityState,
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 10,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading
                              ? null
                              : () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => CartAddAddressScreen(
                                        initialAddress: _resolvedAddress,
                                        initialCityState: _resolvedCityState,
                                        initialLatitude: _currentPosition?.latitude,
                                        initialLongitude: _currentPosition?.longitude,
                                      ),
                                    ),
                                  );
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.brandPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          child: const Text(
                            'Confirm Location',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.brandContrast,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
