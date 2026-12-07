import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:ob_park/services/google_maps_service.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'BookDriverPreferenceScreen.dart';

class LocationSuggestion {
  final String title;
  final String subtitle;
  final LatLng coordinates;
  final String? placeId;

  LocationSuggestion({
    required this.title,
    required this.subtitle,
    required this.coordinates,
    this.placeId,
  });
}

class BookDriverChooseLocationScreen extends StatefulWidget {
  final bool isImmediate;
  final String? timeEstimate;
  final DateTime? scheduledDateTime;

  const BookDriverChooseLocationScreen({
    super.key,
    this.isImmediate = true,
    this.timeEstimate = '~ 30 mins',
    this.scheduledDateTime,
  });

  @override
  State<BookDriverChooseLocationScreen> createState() =>
      _BookDriverChooseLocationScreenState();
}

class _BookDriverChooseLocationScreenState
    extends State<BookDriverChooseLocationScreen> {
  GoogleMapController? _mapController;

  static const Color primaryDark = Color(0xFF00392F);
  static const Color primaryTeal = Color(0xFF135452);
  static const Color accentGreen = Color(0xFFE8F7F0);
  static const Color borderColor = Color(0xFFE5ECE9);

  // Default coordinate: Bangalore center (Koramangala)
  static const LatLng _defaultPickup = LatLng(12.9352, 77.6245); // Koramangala
  static const LatLng _defaultDropoff = LatLng(12.9756, 77.6094); // MG Road

  LatLng _pickupLatLng = _defaultPickup;
  LatLng _dropoffLatLng = _defaultDropoff;
  bool _hasPickupSelected = false;
  bool _hasDropoffSelected = false;

  final TextEditingController _pickupController = TextEditingController();
  final TextEditingController _dropoffController = TextEditingController();

  final FocusNode _pickupFocusNode = FocusNode();
  final FocusNode _dropoffFocusNode = FocusNode();

  String _tripType = 'One Way'; // 'One Way' or 'Round Trip'
  bool _isFetchingCurrentLocation = false;

  List<LocationSuggestion> _pickupSuggestions = [];
  List<LocationSuggestion> _dropoffSuggestions = [];

  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  late final GoogleMapsService _mapsService;
  Timer? _pickupDebounce;
  Timer? _dropoffDebounce;
  String? _pickupSessionToken;
  String? _dropoffSessionToken;

  // Mock Indian city places database for real-time instant dynamic autosuggest
  final List<LocationSuggestion> _placesDatabase = [
    LocationSuggestion(
      title: 'Koramangala',
      subtitle: 'Koramangala 4th Block, Bengaluru, Karnataka',
      coordinates: const LatLng(12.9352, 77.6245),
    ),
    LocationSuggestion(
      title: 'MG Road',
      subtitle: 'Mahatma Gandhi Road, Bengaluru, Karnataka',
      coordinates: const LatLng(12.9756, 77.6094),
    ),
    LocationSuggestion(
      title: 'Indiranagar',
      subtitle: '100ft Road, Indiranagar, Bengaluru, Karnataka',
      coordinates: const LatLng(12.9784, 77.6408),
    ),
    LocationSuggestion(
      title: 'Whitefield',
      subtitle: 'ITPL Main Rd, Whitefield, Bengaluru, Karnataka',
      coordinates: const LatLng(12.9698, 77.7499),
    ),
    LocationSuggestion(
      title: 'Kempegowda International Airport (BLR)',
      subtitle: 'KIAL Rd, Devanahalli, Bengaluru, Karnataka',
      coordinates: const LatLng(13.1986, 77.7066),
    ),
    LocationSuggestion(
      title: 'HSR Layout',
      subtitle: 'Sector 1, HSR Layout, Bengaluru, Karnataka',
      coordinates: const LatLng(12.9121, 77.6446),
    ),
    LocationSuggestion(
      title: 'Electronic City',
      subtitle: 'Phase 1, Electronic City, Bengaluru, Karnataka',
      coordinates: const LatLng(12.8452, 77.6602),
    ),
    LocationSuggestion(
      title: 'Jayanagar',
      subtitle: '4th Block, Jayanagar, Bengaluru, Karnataka',
      coordinates: const LatLng(12.9308, 77.5838),
    ),
    LocationSuggestion(
      title: 'Malleshwaram',
      subtitle: 'Sampige Road, Malleshwaram, Bengaluru, Karnataka',
      coordinates: const LatLng(13.0031, 77.5643),
    ),
    LocationSuggestion(
      title: 'Bellandur',
      subtitle: 'Outer Ring Road, Bellandur, Bengaluru, Karnataka',
      coordinates: const LatLng(12.9298, 77.6748),
    ),
    LocationSuggestion(
      title: 'Phoenix Marketcity',
      subtitle: 'Mahadevapura, Bengaluru, Karnataka',
      coordinates: const LatLng(12.9959, 77.6964),
    ),
    LocationSuggestion(
      title: 'Bangalore City Railway Station',
      subtitle: 'Majestic, Bengaluru, Karnataka',
      coordinates: const LatLng(12.9781, 77.5696),
    ),
  ];

  @override
  void initState() {
    super.initState();
    final apiKey = dotenv.isInitialized ? (dotenv.maybeGet('MAPS_API_KEY') ?? '') : '';
    _mapsService = GoogleMapsService(apiKey);
    _getCurrentUserLocation(moveCamera: true);

    _pickupFocusNode.addListener(() {
      if (!_pickupFocusNode.hasFocus) {
        setState(() => _pickupSuggestions = []);
      }
    });

    _dropoffFocusNode.addListener(() {
      if (!_dropoffFocusNode.hasFocus) {
        setState(() => _dropoffSuggestions = []);
      }
    });
  }

  @override
  void dispose() {
    _pickupDebounce?.cancel();
    _dropoffDebounce?.cancel();
    _pickupController.dispose();
    _dropoffController.dispose();
    _pickupFocusNode.dispose();
    _dropoffFocusNode.dispose();
    super.dispose();
  }

  void _onPickupChanged(String query) {
    _pickupDebounce?.cancel();
    if (query.trim().isEmpty) {
      _pickupSessionToken = null;
      setState(() => _pickupSuggestions = []);
      return;
    }
    _pickupDebounce = Timer(const Duration(milliseconds: 300), () async {
      final sessionToken = query.trim().length >= 2
          ? (_pickupSessionToken ??= GoogleMapsService.generateSessionToken())
          : null;
      final predictions = await _mapsService.autocomplete(
        input: query,
        location: _pickupLatLng,
        sessionToken: sessionToken,
      );
      if (!mounted) return;
      if (predictions.isNotEmpty) {
        setState(() {
          _pickupSuggestions = predictions
              .map((p) => LocationSuggestion(
                    title: p.mainText,
                    subtitle: p.secondaryText.isNotEmpty
                        ? p.secondaryText
                        : p.description,
                    coordinates: _pickupLatLng,
                    placeId: p.placeId,
                  ))
              .toList();
        });
      } else {
        final q = query.toLowerCase();
        setState(() {
          _pickupSuggestions = _placesDatabase.where((place) {
            return place.title.toLowerCase().contains(q) ||
                place.subtitle.toLowerCase().contains(q);
          }).toList();
        });
      }
    });
  }

  void _onDropoffChanged(String query) {
    _dropoffDebounce?.cancel();
    if (query.trim().isEmpty) {
      _dropoffSessionToken = null;
      setState(() => _dropoffSuggestions = []);
      return;
    }
    _dropoffDebounce = Timer(const Duration(milliseconds: 300), () async {
      final sessionToken = query.trim().length >= 2
          ? (_dropoffSessionToken ??= GoogleMapsService.generateSessionToken())
          : null;
      final predictions = await _mapsService.autocomplete(
        input: query,
        location: _pickupLatLng,
        sessionToken: sessionToken,
      );
      if (!mounted) return;
      if (predictions.isNotEmpty) {
        setState(() {
          _dropoffSuggestions = predictions
              .map((p) => LocationSuggestion(
                    title: p.mainText,
                    subtitle: p.secondaryText.isNotEmpty
                        ? p.secondaryText
                        : p.description,
                    coordinates: _dropoffLatLng,
                    placeId: p.placeId,
                  ))
              .toList();
        });
      } else {
        final q = query.toLowerCase();
        setState(() {
          _dropoffSuggestions = _placesDatabase.where((place) {
            return place.title.toLowerCase().contains(q) ||
                place.subtitle.toLowerCase().contains(q);
          }).toList();
        });
      }
    });
  }

  Future<void> _selectPickupSuggestion(LocationSuggestion suggestion) async {
    FocusScope.of(context).unfocus();
    final sessionToken = _pickupSessionToken;
    _pickupSessionToken = null;
    LatLng resolvedCoords = suggestion.coordinates;
    if (suggestion.placeId != null && suggestion.placeId!.isNotEmpty) {
      final fetched = await _mapsService.getPlaceLatLng(
        suggestion.placeId!,
        sessionToken: sessionToken,
      );
      if (fetched != null) resolvedCoords = fetched;
    }
    if (!mounted) return;
    setState(() {
      _pickupController.text = suggestion.subtitle.isNotEmpty
          ? '${suggestion.title}, ${suggestion.subtitle}'
          : suggestion.title;
      _pickupLatLng = resolvedCoords;
      _hasPickupSelected = true;
      _pickupSuggestions = [];
    });
    await _updateMapRoutes();
    _fitMapBounds();
  }

  Future<void> _selectDropoffSuggestion(LocationSuggestion suggestion) async {
    FocusScope.of(context).unfocus();
    final sessionToken = _dropoffSessionToken;
    _dropoffSessionToken = null;
    LatLng resolvedCoords = suggestion.coordinates;
    if (suggestion.placeId != null && suggestion.placeId!.isNotEmpty) {
      final fetched = await _mapsService.getPlaceLatLng(
        suggestion.placeId!,
        sessionToken: sessionToken,
      );
      if (fetched != null) resolvedCoords = fetched;
    }
    if (!mounted) return;
    setState(() {
      _dropoffController.text = suggestion.subtitle.isNotEmpty
          ? '${suggestion.title}, ${suggestion.subtitle}'
          : suggestion.title;
      _dropoffLatLng = resolvedCoords;
      _hasDropoffSelected = true;
      _dropoffSuggestions = [];
    });
    await _updateMapRoutes();
    _fitMapBounds();
  }

  Future<void> _updateMapRoutes() async {
    final nextMarkers = <Marker>{};
    if (_hasPickupSelected) {
      nextMarkers.add(
        Marker(
          markerId: const MarkerId('pickup_marker'),
          position: _pickupLatLng,
          infoWindow: InfoWindow(title: 'Pickup', snippet: _pickupController.text),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        ),
      );
    }
    if (_hasDropoffSelected) {
      nextMarkers.add(
        Marker(
          markerId: const MarkerId('dropoff_marker'),
          position: _dropoffLatLng,
          infoWindow: InfoWindow(title: 'Drop-off', snippet: _dropoffController.text),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ),
      );
    }

    if (!_hasPickupSelected || !_hasDropoffSelected) {
      setState(() {
        _markers = nextMarkers;
        _polylines = {};
      });
      return;
    }

    final fallbackPoints = [_pickupLatLng, _dropoffLatLng];

    setState(() {
      _markers = nextMarkers;
      _polylines = {
        Polyline(
          polylineId: const PolylineId('trip_route'),
          points: fallbackPoints,
          color: primaryDark,
          width: 5,
          startCap: Cap.roundCap,
          endCap: Cap.roundCap,
          jointType: JointType.round,
        ),
      };
    });

    final route = await _mapsService.getRoute(
      origin: _pickupLatLng,
      destination: _dropoffLatLng,
    );
    if (!mounted || route == null || route.polylinePoints.isEmpty) return;

    setState(() {
      _polylines = {
        Polyline(
          polylineId: const PolylineId('trip_route'),
          points: route.polylinePoints,
          color: primaryDark,
          width: 5,
          startCap: Cap.roundCap,
          endCap: Cap.roundCap,
          jointType: JointType.round,
        ),
      };
    });
  }

  void _fitMapBounds() {
    if (_mapController == null) return;
    if (_hasPickupSelected && !_hasDropoffSelected) {
      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(_pickupLatLng, 15.0),
      );
      return;
    }
    if (!_hasPickupSelected && _hasDropoffSelected) {
      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(_dropoffLatLng, 15.0),
      );
      return;
    }
    if (!_hasPickupSelected && !_hasDropoffSelected) return;

    final southWestLat = _pickupLatLng.latitude < _dropoffLatLng.latitude
        ? _pickupLatLng.latitude
        : _dropoffLatLng.latitude;
    final southWestLng = _pickupLatLng.longitude < _dropoffLatLng.longitude
        ? _pickupLatLng.longitude
        : _dropoffLatLng.longitude;

    final northEastLat = _pickupLatLng.latitude > _dropoffLatLng.latitude
        ? _pickupLatLng.latitude
        : _dropoffLatLng.latitude;
    final northEastLng = _pickupLatLng.longitude > _dropoffLatLng.longitude
        ? _pickupLatLng.longitude
        : _dropoffLatLng.longitude;

    final bounds = LatLngBounds(
      southwest: LatLng(southWestLat - 0.01, southWestLng - 0.01),
      northeast: LatLng(northEastLat + 0.01, northEastLng + 0.01),
    );

    _mapController?.animateCamera(CameraUpdate.newLatLngBounds(bounds, 60));
  }

  Future<void> _getCurrentUserLocation({bool moveCamera = true}) async {
    setState(() => _isFetchingCurrentLocation = true);
    try {
      final status = await Permission.location.request();
      if (status.isGranted) {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
        );
        final userLatLng = LatLng(pos.latitude, pos.longitude);
        final resolvedAddress = await _mapsService.reverseGeocode(userLatLng);
        if (!mounted) return;
        setState(() {
          _pickupLatLng = userLatLng;
          _hasPickupSelected = true;
          _pickupController.text = resolvedAddress ??
              'Current Location (${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)})';
        });
        await _updateMapRoutes();
        if (moveCamera) {
          _fitMapBounds();
        }
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => _isFetchingCurrentLocation = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryDark,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top Header Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                children: [
                  const CustomBackButton(color: Colors.white),
                  const Spacer(),
                  // Time Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.access_time, size: 14, color: Colors.white),
                        const SizedBox(width: 6),
                        Text(
                          widget.isImmediate
                              ? (widget.timeEstimate ?? 'Now (~30 mins)')
                              : (widget.scheduledDateTime != null
                                  ? '${widget.scheduledDateTime!.day}/${widget.scheduledDateTime!.month} ${widget.scheduledDateTime!.hour}:${widget.scheduledDateTime!.minute.toString().padLeft(2, '0')}'
                                  : 'Scheduled'),
                          style: const TextStyle(
                            fontFamily: 'Microgramma',
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Top Half: Interactive Google Map
            Expanded(
              flex: 4,
              child: Stack(
                children: [
                  GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: _pickupLatLng,
                      zoom: 13.5,
                    ),
                    markers: _markers,
                    polylines: _polylines,
                    myLocationEnabled: true,
                    myLocationButtonEnabled: false,
                    zoomControlsEnabled: false,
                    mapToolbarEnabled: false,
                    onMapCreated: (controller) {
                      _mapController = controller;
                      _fitMapBounds();
                    },
                  ),

                  // Floating Recenter Map Button
                  Positioned(
                    right: 16,
                    bottom: 16,
                    child: FloatingActionButton.small(
                      backgroundColor: Colors.white,
                      foregroundColor: primaryDark,
                      elevation: 3,
                      onPressed: _fitMapBounds,
                      child: const Icon(Icons.center_focus_strong, size: 20),
                    ),
                  ),
                ],
              ),
            ),

            // Bottom Half: White Rounded Location & Trip Selection Sheet
            Expanded(
              flex: 5,
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 16,
                      offset: Offset(0, -4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Pickup Location Section
                      const Text(
                        'Pickup Location',
                        style: TextStyle(
                          fontFamily: 'Microgramma',
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: primaryDark,
                        ),
                      ),
                      const SizedBox(height: 8),

                      Row(
                        children: [
                          Expanded(
                            child: _buildLocationInputField(
                              controller: _pickupController,
                              focusNode: _pickupFocusNode,
                              hintText: 'Enter Pickup Location',
                              onChanged: _onPickupChanged,
                            ),
                          ),
                          const SizedBox(width: 10),
                          // "Current Location" Button
                          InkWell(
                            onTap: _isFetchingCurrentLocation
                                ? null
                                : () => _getCurrentUserLocation(moveCamera: true),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 13,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: borderColor, width: 1.2),
                              ),
                              child: _isFetchingCurrentLocation
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: primaryDark,
                                      ),
                                    )
                                  : const Text(
                                      'Current Location',
                                      style: TextStyle(
                                        fontFamily: 'Microgramma',
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: primaryDark,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),

                      // Pickup Auto-Suggestions Dropdown
                      if (_pickupSuggestions.isNotEmpty)
                        _buildSuggestionsDropdown(_pickupSuggestions, isPickup: true),

                      const SizedBox(height: 16),

                      // 2. Drop-off Location Section
                      const Text(
                        'Drop-off Location',
                        style: TextStyle(
                          fontFamily: 'Microgramma',
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: primaryDark,
                        ),
                      ),
                      const SizedBox(height: 8),

                      Row(
                        children: [
                          Expanded(
                            child: _buildLocationInputField(
                              controller: _dropoffController,
                              focusNode: _dropoffFocusNode,
                              hintText: 'Enter Drop-off Location',
                              onChanged: _onDropoffChanged,
                            ),
                          ),
                          const SizedBox(width: 10),
                          // "+" Button (Add stop / Pick on map)
                          InkWell(
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Stop / custom drop-off selected'),
                                  backgroundColor: primaryDark,
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: borderColor, width: 1.2),
                              ),
                              child: const Icon(Icons.add, color: primaryDark, size: 20),
                            ),
                          ),
                        ],
                      ),

                      // Dropoff Auto-Suggestions Dropdown
                      if (_dropoffSuggestions.isNotEmpty)
                        _buildSuggestionsDropdown(_dropoffSuggestions, isPickup: false),

                      const SizedBox(height: 18),

                      // 3. Trip Type Section
                      const Text(
                        'Trip Type',
                        style: TextStyle(
                          fontFamily: 'Microgramma',
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: primaryDark,
                        ),
                      ),
                      const SizedBox(height: 10),

                      Row(
                        children: [
                          _buildTripTypeOption('One Way'),
                          const SizedBox(width: 14),
                          _buildTripTypeOption('Round Trip'),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // 4. Continue Button
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () {
                            final pickup = _pickupController.text.trim();
                            final dropoff = _dropoffController.text.trim();
                            if (pickup.isEmpty || dropoff.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Please enter both pickup and drop-off locations.',
                                  ),
                                  backgroundColor: primaryDark,
                                ),
                              );
                              return;
                            }
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BookDriverPreferenceScreen(
                                  pickupLocation: pickup,
                                  dropoffLocation: dropoff,
                                  pickupLat: _pickupLatLng.latitude,
                                  pickupLng: _pickupLatLng.longitude,
                                  dropoffLat: _dropoffLatLng.latitude,
                                  dropoffLng: _dropoffLatLng.longitude,
                                  tripType: _tripType,
                                  isImmediate: widget.isImmediate,
                                  timeEstimate: widget.timeEstimate,
                                  scheduledDateTime: widget.scheduledDateTime,
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryDark,
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Continue',
                            style: TextStyle(
                              fontFamily: 'Microgramma',
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationInputField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String hintText,
    required ValueChanged<String> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF9FBFB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        style: const TextStyle(
          fontFamily: 'Microgramma',
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: primaryDark,
        ),
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.location_on_outlined, color: primaryDark, size: 20),
          hintText: hintText,
          hintStyle: const TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 11,
            color: Color(0xFF90A4AE),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (_, value, __) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return IconButton(
                icon: const Icon(Icons.close, size: 18, color: Color(0xFF90A4AE)),
                onPressed: () {
                  controller.clear();
                  if (identical(controller, _pickupController)) {
                    _hasPickupSelected = false;
                  } else if (identical(controller, _dropoffController)) {
                    _hasDropoffSelected = false;
                  }
                  _updateMapRoutes();
                  onChanged('');
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestionsDropdown(List<LocationSuggestion> suggestions, {required bool isPickup}) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      constraints: const BoxConstraints(maxHeight: 180),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 6),
        itemCount: suggestions.length,
        separatorBuilder: (context, i) => const Divider(height: 1, color: borderColor),
        itemBuilder: (context, i) {
          final s = suggestions[i];
          return ListTile(
            dense: true,
            leading: const Icon(Icons.location_city, color: primaryDark, size: 18),
            title: Text(
              s.title,
              style: const TextStyle(
                fontFamily: 'Microgramma',
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: primaryDark,
              ),
            ),
            subtitle: Text(
              s.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Microgramma',
                fontSize: 10,
                color: Color(0xFF78909C),
              ),
            ),
            onTap: () {
              if (isPickup) {
                _selectPickupSuggestion(s);
              } else {
                _selectDropoffSuggestion(s);
              }
            },
          );
        },
      ),
    );
  }

  Widget _buildTripTypeOption(String type) {
    final isSelected = _tripType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _tripType = type;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFE8F7F0) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? primaryDark : borderColor,
              width: 1.2,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSelected ? Icons.check_circle : Icons.circle_outlined,
                size: 16,
                color: isSelected ? primaryDark : const Color(0xFF90A4AE),
              ),
              const SizedBox(width: 8),
              Text(
                type,
                style: TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  color: isSelected ? primaryDark : const Color(0xFF607D8B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showBookingConfirmationSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Trip Summary',
                    style: TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: primaryDark,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: primaryDark),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildSummaryRow(Icons.my_location, 'Pickup', _pickupController.text),
              const SizedBox(height: 10),
              _buildSummaryRow(Icons.location_on, 'Drop-off', _dropoffController.text),
              const SizedBox(height: 10),
              _buildSummaryRow(Icons.alt_route, 'Trip Type', _tripType),
              const SizedBox(height: 10),
              _buildSummaryRow(
                Icons.calendar_today,
                'Timing',
                widget.isImmediate
                    ? (widget.timeEstimate ?? 'Immediate (~30 mins)')
                    : (widget.scheduledDateTime != null
                        ? '${widget.scheduledDateTime!.day}/${widget.scheduledDateTime!.month} at ${widget.scheduledDateTime!.hour}:${widget.scheduledDateTime!.minute.toString().padLeft(2, '0')}'
                        : 'Scheduled'),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Finding verified drivers near your pickup location...'),
                        backgroundColor: primaryDark,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryDark,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Confirm & Find Driver',
                    style: TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: primaryDark),
        const SizedBox(width: 10),
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'Microgramma',
              fontSize: 11,
              color: Color(0xFF78909C),
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontFamily: 'Microgramma',
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: primaryDark,
            ),
          ),
        ),
      ],
    );
  }
}
