// lib/Screens/navigation/NavigationScreen.dart
import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../services/google_maps_service.dart';
import 'ActiveNavigationScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';

// ─── Category config ─────────────────────────────────────────────────────────

class _Category {
  final String label;
  final List<String> types;
  final IconData icon;
  final Color color;
  final double markerHue;

  const _Category({
    required this.label,
    required this.types,
    required this.icon,
    required this.color,
    required this.markerHue,
  });
}

const _categories = [
  _Category(
    label: 'EV Stations',
    types: ['electric_vehicle_charging_station'],
    icon: Icons.ev_station_rounded,
    color: AppColors.success,
    markerHue: BitmapDescriptor.hueGreen,
  ),
  _Category(
    label: 'Parking',
    types: ['parking'],
    icon: Icons.local_parking_rounded,
    color: Color(0xFF1565C0),
    markerHue: BitmapDescriptor.hueBlue,
  ),
  _Category(
    label: 'Petrol Pumps',
    types: ['gas_station'],
    icon: Icons.local_gas_station_rounded,
    color: AppColors.warning,
    markerHue: BitmapDescriptor.hueOrange,
  ),
  _Category(
    label: 'Malls',
    types: ['shopping_mall'],
    icon: Icons.local_mall_rounded,
    color: Color(0xFF6A1B9A),
    markerHue: BitmapDescriptor.hueViolet,
  ),
  _Category(
    label: 'Hospitals',
    types: ['hospital'],
    icon: Icons.local_hospital_rounded,
    color: AppColors.error,
    markerHue: BitmapDescriptor.hueRed,
  ),
];

// ─── Screen ───────────────────────────────────────────────────────────────────

class NavigationScreen extends StatefulWidget {
  final VoidCallback onBackPressed;
  const NavigationScreen({super.key, required this.onBackPressed});

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen>
    with SingleTickerProviderStateMixin {
  GoogleMapController? _mapController;
  Position? _currentPosition;
  bool _hasLocationPermission = false;
  bool _isLoading = false;
  bool _isBusy = false;

  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};

  NearbyPlace? _selectedPlace;
  RouteInfo? _routeInfo;
  bool _isNavigating = false;

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  List<PlacePrediction> _predictions = [];
  Timer? _debounce;
  String? _searchSessionToken;

  String? _activeCategory;


  late final GoogleMapsService _maps;
  late final AnimationController _cardAnim;
  late final Animation<Offset> _cardSlide;

  @override
  void initState() {
    super.initState();
    final envKey = dotenv.isInitialized
        ? (dotenv.maybeGet('MAPS_API_KEY')?.trim() ?? '')
        : '';
    _maps = GoogleMapsService(
      envKey.isNotEmpty ? envKey : const String.fromEnvironment('MAPS_API_KEY'),
    );
    _cardAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _cardSlide = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _cardAnim, curve: Curves.easeOut));
    _determinePosition();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    _debounce?.cancel();
    _mapController?.dispose();
    _cardAnim.dispose();
    super.dispose();
  }

  // ─── Location ──────────────────────────────────────────────────────────────

  Future<void> _determinePosition() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      if (mounted) setState(() => _hasLocationPermission = true);

      // Show last known position immediately so map never blocks on GPS fix
      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null && mounted) {
        setState(() {
          _currentPosition = lastKnown;
          _isLoading = false;
        });
        _animateToUser();
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.high),
      );
      if (!mounted) return;
      setState(() {
        _currentPosition = pos;
        _isLoading = false;
      });
      _animateToUser();
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  LatLng get _userLatLng => _currentPosition != null
      ? LatLng(_currentPosition!.latitude, _currentPosition!.longitude)
      : const LatLng(19.1154, 72.8727);

  void _animateToUser() {
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: _userLatLng, zoom: 14.5),
      ),
    );
  }

  // ─── Nearby Search ─────────────────────────────────────────────────────────

  Future<void> _searchNearby(_Category cat) async {
    if (_activeCategory == cat.label) {
      setState(() {
        _activeCategory = null;
        _markers.clear();
        _polylines.clear();
        _selectedPlace = null;
        _routeInfo = null;
        _isNavigating = false;
        _isBusy = false;
      });
      _cardAnim.reverse();
      return;
    }

    setState(() {
      _isBusy = true;
      _activeCategory = cat.label;
      _markers.clear();
      _polylines.clear();
      _selectedPlace = null;
      _routeInfo = null;
      _isNavigating = false;
    });
    _cardAnim.reverse();

    final places = await _maps.searchNearby(
      location: _userLatLng,
      includedTypes: cat.types,
      radius: 5000,
      maxResults: 20,
    );

    if (!mounted) return;

    if (places.isEmpty) {
      // Try larger radius
      final wider = await _maps.searchNearby(
        location: _userLatLng,
        includedTypes: cat.types,
        radius: 15000,
        maxResults: 20,
      );
      if (!mounted) return;
      _buildMarkers(wider, cat);
    } else {
      _buildMarkers(places, cat);
    }
  }

  void _buildMarkers(List<NearbyPlace> places, _Category cat) {
    final newMarkers = <Marker>{
      // User dot
      Marker(
        markerId: const MarkerId('_user'),
        position: _userLatLng,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        infoWindow: const InfoWindow(title: 'You are here'),
        zIndexInt: 2,
      ),
    };

    for (final place in places) {
      newMarkers.add(Marker(
        markerId: MarkerId(place.placeId),
        position: place.location,
        icon: BitmapDescriptor.defaultMarkerWithHue(cat.markerHue),
        infoWindow: InfoWindow(title: place.name, snippet: place.address),
        onTap: () => _selectPlace(place),
        zIndexInt: 1,
      ));
    }

    setState(() {
      _markers
        ..clear()
        ..addAll(newMarkers);
      _isBusy = false;
    });

    if (places.isNotEmpty) {
      _fitBounds(places.map((p) => p.location).toList());
    } else {
      _snack('No ${cat.label} found within 15 km', error: true);
    }
  }

  // ─── Place selection ───────────────────────────────────────────────────────

  void _selectPlace(NearbyPlace place) {
    setState(() {
      _selectedPlace = place;
      _routeInfo = null;
      _isNavigating = false;
    });
    _cardAnim.forward();
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: place.location, zoom: 16),
      ),
    );
  }

  // ─── Directions ────────────────────────────────────────────────────────────

  Future<void> _getDirections() async {
    if (_selectedPlace == null) return;
    setState(() => _isBusy = true);

    final route = await _maps.getRoute(
      origin: _userLatLng,
      destination: _selectedPlace!.location,
    );

    if (!mounted) return;
    if (route != null) {
      setState(() {
        _polylines
          ..clear()
          ..add(Polyline(
            polylineId: const PolylineId('route'),
            points: route.polylinePoints,
            color: AppColors.brandPrimary,
            width: 6,
          ));
        _routeInfo = route;
        _isBusy = false;
      });
      _fitBounds(route.polylinePoints);
    } else {
      setState(() => _isBusy = false);
      _snack('Could not calculate route', error: true);
    }
  }

  // ─── Start In-App Turn-by-Turn Navigation ────────────────────────────────

  Future<void> _startNavigation() async {
    if (_selectedPlace == null) return;

    RouteInfo? route = _routeInfo;
    if (route == null || route.steps.isEmpty) {
      setState(() => _isBusy = true);
      final detailedRoute = await _maps.getRoute(
        origin: _userLatLng,
        destination: _selectedPlace!.location,
        includeSteps: true,
      );
      if (mounted) setState(() => _isBusy = false);
      if (detailedRoute != null) {
        route = detailedRoute;
      }
    }

    if (route == null) {
      _snack('Could not calculate navigation route', error: true);
      return;
    }

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ActiveNavigationScreen(
          destination: _selectedPlace!,
          routeInfo: route!,
          startLocation: _userLatLng,
        ),
      ),
    );
  }

  // ─── Autocomplete ──────────────────────────────────────────────────────────

  void _onSearchChanged(String q) {
    _debounce?.cancel();
    if (q.trim().length < 2) {
      _searchSessionToken = null;
      setState(() => _predictions = []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      final sessionToken =
          _searchSessionToken ??= GoogleMapsService.generateSessionToken();
      final results = await _maps.autocomplete(
        input: q,
        location: _currentPosition != null ? _userLatLng : null,
        sessionToken: sessionToken,
      );
      if (mounted) setState(() => _predictions = results);
    });
  }

  Future<void> _onPredictionTapped(PlacePrediction p) async {
    final sessionToken = _searchSessionToken;
    _searchSessionToken = null;
    _searchController.text = p.mainText;
    _searchFocus.unfocus();
    setState(() {
      _predictions = [];
      _isBusy = true;
    });

    final latLng = await _maps.getPlaceLatLng(
      p.placeId,
      sessionToken: sessionToken,
    );
    if (!mounted) return;

    if (latLng != null) {
      final place = NearbyPlace(
        placeId: p.placeId,
        name: p.mainText,
        address: p.secondaryText,
        location: latLng,
        isOpen: true,
        types: [],
      );
      setState(() {
        _markers.removeWhere((m) => m.markerId.value == '_search');
        _markers.add(Marker(
          markerId: const MarkerId('_search'),
          position: latLng,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: InfoWindow(title: p.mainText, snippet: p.secondaryText),
          onTap: () => _selectPlace(place),
        ));
        _isBusy = false;
      });
      _selectPlace(place);
    } else {
      setState(() => _isBusy = false);
      _snack('Location not found', error: true);
    }
  }

  Future<void> _performTextSearch(String query) async {
    if (query.trim().isEmpty) return;

    _searchFocus.unfocus();
    setState(() {
      _predictions = [];
      _isBusy = true;
      _activeCategory = null;
      _markers.clear();
      _polylines.clear();
      _selectedPlace = null;
      _routeInfo = null;
      _isNavigating = false;
    });

    final places = await _maps.textSearch(
      query: query,
      location: _currentPosition != null ? _userLatLng : null,
      radius: 20000,
    );

    if (!mounted) return;

    setState(() {
      _isBusy = false;
    });

    if (places.isEmpty) {
      _snack('No places found for "$query"');
      return;
    }

    final newMarkers = <Marker>{
      Marker(
        markerId: const MarkerId('_user'),
        position: _userLatLng,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        infoWindow: const InfoWindow(title: 'You are here'),
        zIndexInt: 2,
      ),
    };

    for (final p in places) {
      newMarkers.add(Marker(
        markerId: MarkerId(p.placeId),
        position: p.location,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: InfoWindow(title: p.name, snippet: p.address),
        onTap: () => _selectPlace(p),
        zIndexInt: 1,
      ));
    }

    setState(() {
      _markers.clear();
      _markers.addAll(newMarkers);
    });

    final points = places.map((p) => p.location).toList();
    points.add(_userLatLng);
    _fitBounds(points);
  }

  Future<Map<String, String>?> _reverseGeocode(double lat, double lon) async {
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
        return {
          'displayName': displayName,
          'cityState': '$city, $state $postcode'.trim(),
        };
      }
    } catch (e) {
      debugPrint('OSM Reverse Geocode error: $e');
    }
    return null;
  }

  Future<void> _onMapLongPressed(LatLng latLng) async {
    setState(() {
      _isBusy = true;
      _predictions = [];
    });

    final details = await _reverseGeocode(latLng.latitude, latLng.longitude);
    if (!mounted) return;

    setState(() {
      _isBusy = false;
    });

    final address = details?['displayName'] ?? 'Selected Location';

    final place = NearbyPlace(
      placeId: 'picked_location_${latLng.latitude}_${latLng.longitude}',
      name: 'Pinned Location',
      address: address,
      location: latLng,
      isOpen: true,
      types: [],
    );

    setState(() {
      _markers.removeWhere((m) => m.markerId.value == '_picked');
      _markers.add(Marker(
        markerId: const MarkerId('_picked'),
        position: latLng,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: InfoWindow(title: 'Pinned Location', snippet: address),
        onTap: () => _selectPlace(place),
        zIndexInt: 1,
      ));
    });

    _selectPlace(place);
  }

  // ─── Camera helpers ────────────────────────────────────────────────────────

  void _fitBounds(List<LatLng> pts) {
    if (pts.isEmpty) return;
    double minLat = pts[0].latitude, maxLat = pts[0].latitude;
    double minLng = pts[0].longitude, maxLng = pts[0].longitude;
    for (final p in pts) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }
    _mapController?.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat - 0.004, minLng - 0.004),
          northeast: LatLng(maxLat + 0.004, maxLng + 0.004),
        ),
        72,
      ),
    );
  }

  void _snack(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg,
          style: const TextStyle(fontFamily: 'HelveticaNeue', color: Colors.white)),
      backgroundColor: error ? Colors.red.shade700 : AppColors.brandPrimary,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    ));
  }

  // ─── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final bottom = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      body: Stack(
        children: [
          // ── Google Map ──
          GoogleMap(
            initialCameraPosition: CameraPosition(target: _userLatLng, zoom: 14),
            myLocationEnabled: _hasLocationPermission,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            compassEnabled: true,
            trafficEnabled: _isNavigating,
            markers: _markers,
            polylines: _polylines,
            onMapCreated: (c) {
              _mapController = c;
              if (_currentPosition != null) _animateToUser();
            },
            onTap: (_) {
              _searchFocus.unfocus();
              setState(() => _predictions = []);
              if (_selectedPlace == null) return;
              setState(() {
                _selectedPlace = null;
                _routeInfo = null;
                _isNavigating = false;
              });
              _cardAnim.reverse();
            },
            onLongPress: _onMapLongPressed,
          ),

          // ── Loading overlay ──
          if (_isLoading || _isBusy)
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.18),
                child: const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.brandPrimary,
                    strokeWidth: 3,
                  ),
                ),
              ),
            ),

          // ── Search bar ──
          Positioned(
            top: top + 12,
            left: 16,
            right: 16,
            child: _SearchBar(
              controller: _searchController,
              focusNode: _searchFocus,
              onBack: widget.onBackPressed,
              onChanged: _onSearchChanged,
              onSubmitted: _performTextSearch,
              onClear: () {
                _searchController.clear();
                setState(() => _predictions = []);
              },
            ),
          ),

          // ── Prediction list (separate Positioned — never shifts search bar) ──
          if (_predictions.isNotEmpty)
            Positioned(
              top: top + 12 + 52 + 6,
              left: 16,
              right: 16,
              child: _PredictionList(
                predictions: _predictions,
                onTap: _onPredictionTapped,
              ),
            ),

          // ── Category chips (always fixed at top+76, never shifts) ──
          Positioned(
            top: top + 76,
            left: 0,
            right: 0,
            child: _CategoryChips(
              categories: _categories,
              active: _activeCategory,
              onTap: _searchNearby,
            ),
          ),

          // ── My Location FAB ──
          Positioned(
            right: 16,
            bottom: (_selectedPlace != null ? 276 : 92) + bottom,
            child: _LocateFab(onTap: () {
              if (_currentPosition != null) {
                _animateToUser();
              } else {
                _determinePosition();
              }
            }),
          ),

          // ── Route info banner ──
          if (_routeInfo != null)
            Positioned(
              bottom: 276 + bottom,
              left: 16,
              right: 64,
              child: _RouteBanner(
                route: _routeInfo!,
                onDismiss: () => setState(() {
                  _routeInfo = null;
                  _polylines.clear();
                  _isNavigating = false;
                }),
              ),
            ),

          // ── Place detail card ──
          if (_selectedPlace != null)
            Positioned(
              bottom: bottom + 80,
              left: 12,
              right: 12,
              child: SlideTransition(
                position: _cardSlide,
                child: _PlaceCard(
                  place: _selectedPlace!,
                  routeInfo: _routeInfo,
                  isBusy: _isBusy,
                  onDirections: _getDirections,
                  onStart: _startNavigation,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Sub-widgets ─────────────────────────────────────────────────────────────

class _SearchBar extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onBack;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback onClear;

  const _SearchBar({
    required this.controller,
    required this.focusNode,
    required this.onBack,
    required this.onChanged,
    this.onSubmitted,
    required this.onClear,
  });

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    final hasText = widget.controller.text.isNotEmpty;
    if (hasText != _hasText) {
      setState(() => _hasText = hasText);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, size: 24),
            color: AppColors.brandContrast,
            onPressed: widget.onBack,
          ),
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: widget.focusNode,
              onChanged: widget.onChanged,
              textInputAction: TextInputAction.search,
              onSubmitted: widget.onSubmitted,
              decoration: InputDecoration(
                hintText: 'Search places, parking, EV...',
                hintStyle: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 13,
                  color: Colors.grey.shade500,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                filled: false,
                isDense: true,
              ),
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 14,
                color: Color(0xFF111111),
              ),
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: _hasText
                ? IconButton(
                    key: const ValueKey('clear'),
                    icon: const Icon(Icons.close, size: 18),
                    color: Colors.grey,
                    onPressed: widget.onClear,
                  )
                : const SizedBox(width: 8, key: ValueKey('empty')),
          ),
        ],
      ),
    );
  }
}

class _PredictionList extends StatelessWidget {
  final List<PlacePrediction> predictions;
  final void Function(PlacePrediction) onTap;

  const _PredictionList({required this.predictions, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: predictions.length > 5 ? 5 : predictions.length,
        separatorBuilder: (_, __) =>
            Divider(height: 1, color: Colors.grey.shade100, indent: 48),
        itemBuilder: (_, i) {
          final p = predictions[i];
          return ListTile(
            dense: true,
            leading: const Icon(Icons.location_on_outlined,
                color: AppColors.brandPrimary, size: 20),
            title: Text(p.mainText,
                style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontWeight: FontWeight.w600,
                    fontSize: 13)),
            subtitle: Text(p.secondaryText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 11,
                    color: Colors.grey.shade500)),
            onTap: () => onTap(p),
          );
        },
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  final List<_Category> categories;
  final String? active;
  final void Function(_Category) onTap;

  const _CategoryChips(
      {required this.categories, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        clipBehavior: Clip.none,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final cat = categories[i];
          final isActive = active == cat.label;
          return GestureDetector(
            onTap: () => onTap(cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isActive ? cat.color : Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isActive ? cat.color : Colors.grey.shade200,
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(cat.icon,
                      size: 16,
                      color: isActive ? Colors.white : cat.color),
                  const SizedBox(width: 6),
                  Text(cat.label,
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        color: isActive
                            ? Colors.white
                            : AppColors.textPrimary,
                      )),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LocateFab extends StatelessWidget {
  final VoidCallback onTap;
  const _LocateFab({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: 'locate_me',
      mini: true,
      backgroundColor: Colors.white,
      foregroundColor: AppColors.brandContrast,
      elevation: 4,
      onPressed: onTap,
      child: const Icon(Icons.my_location_rounded),
    );
  }
}

class _RouteBanner extends StatelessWidget {
  final RouteInfo route;
  final VoidCallback onDismiss;

  const _RouteBanner({required this.route, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.brandPrimary,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.navigation_rounded, color: AppColors.brandContrast, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(route.duration,
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: AppColors.brandContrast,
                    )),
                Text(route.distance,
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 12,
                      color: AppColors.brandContrast.withValues(alpha: 0.85),
                    )),
              ],
            ),
          ),
          GestureDetector(
            onTap: onDismiss,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.brandContrast.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, color: AppColors.brandContrast, size: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  final NearbyPlace place;
  final RouteInfo? routeInfo;
  final bool isBusy;
  final Future<void> Function() onDirections;
  final Future<void> Function() onStart;

  const _PlaceCard({
    required this.place,
    required this.routeInfo,
    required this.isBusy,
    required this.onDirections,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: AppColors.liquidGlassDecoration(
            borderRadius: 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Name + badges
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(place.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            )),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on,
                            size: 13, color: AppColors.success),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(place.address,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              )),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (place.rating != null)
                    _Badge(
                      label: '★ ${place.rating!.toStringAsFixed(1)}',
                      bg: const Color(0xFFFFF3E0),
                      fg: AppColors.warning,
                    ),
                  const SizedBox(height: 4),
                  _Badge(
                    label: place.isOpen ? 'Open' : 'Closed',
                    bg: place.isOpen
                        ? AppColors.secondarySurface
                        : const Color(0xFFFFEBEE),
                    fg: place.isOpen
                        ? AppColors.success
                        : Colors.red.shade700,
                  ),
                ],
              ),
            ],
          ),

          // Route distance/time if available
          if (routeInfo != null) ...[
            const SizedBox(height: 10),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F0FE),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.directions_car_rounded,
                      size: 16, color: AppColors.brandContrast),
                  const SizedBox(width: 8),
                  Text(
                    '${routeInfo!.duration}  ·  ${routeInfo!.distance}',
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 14),

          // Buttons
          Row(
            children: [
              // Directions button
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.55),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    side: BorderSide(
                        color: AppColors.textPrimary.withValues(alpha: 0.22),
                        width: 1.1),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: isBusy && routeInfo == null
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.brandContrast),
                        )
                      : const Icon(Icons.alt_route_rounded,
                          size: 16, color: AppColors.brandContrast),
                  label: Text(
                    routeInfo == null ? 'Directions' : 'Reroute',
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  onPressed: isBusy ? null : onDirections,
                ),
              ),
              const SizedBox(width: 10),
              // Start Navigation button
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.navigation_rounded,
                      size: 16, color: AppColors.brandContrast),
                  label: const Text(
                    'Start',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: AppColors.brandContrast,
                    ),
                  ),
                  onPressed: onStart,
                ),
              ),
            ],
          ),
        ],
      ),
      ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;
  const _Badge({required this.label, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text(label,
          style: TextStyle(
              fontFamily: 'HelveticaNeue',
              fontWeight: FontWeight.w700,
              fontSize: 11,
              color: fg)),
    );
  }
}
