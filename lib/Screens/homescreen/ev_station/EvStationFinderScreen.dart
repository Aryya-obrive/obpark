import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/models/EvStationModel.dart';
import 'package:ob_park/services/google_maps_service.dart';
import 'package:ob_park/widgets/obpark_loader.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'EvFiltersScreen.dart';
import 'EvHistoryScreen.dart';
import 'EvStationDetailsScreen.dart';

class EvStationFinderScreen extends StatefulWidget {
  final List<EvStationModel>? initialStations;

  const EvStationFinderScreen({
    super.key,
    this.initialStations,
  });

  @override
  State<EvStationFinderScreen> createState() => _EvStationFinderScreenState();
}

class _EvStationFinderScreenState extends State<EvStationFinderScreen> {
  late final GoogleMapsService _mapsService;
  final TextEditingController _searchController = TextEditingController();
  GoogleMapController? _mapController;
  Position? _currentPosition;

  bool _isLoading = true;
  bool _isMapExpanded = false;
  String _selectedCategory = 'All';
  String _searchQuery = '';
  String? _statusMessage;
  Timer? _debounce;

  List<EvStationModel> _stations = [];
  final Set<Marker> _markers = {};

  static const LatLng _fallbackCenter = LatLng(12.9716, 77.5946);

  static const List<({String label, IconData icon})> _quickCategories = [
    (label: 'All', icon: Icons.ev_station_rounded),
    (label: 'Malls', icon: Icons.local_mall_outlined),
    (label: 'Commercial', icon: Icons.business_outlined),
    (label: 'Airports', icon: Icons.flight_takeoff_rounded),
    (label: 'Hospitals', icon: Icons.local_hospital_outlined),
    (label: 'Hotels', icon: Icons.hotel_outlined),
  ];

  @override
  void initState() {
    super.initState();
    final envKey = dotenv.isInitialized
        ? (dotenv.maybeGet('MAPS_API_KEY')?.trim() ?? '')
        : '';
    _mapsService = GoogleMapsService(
      envKey.isNotEmpty ? envKey : const String.fromEnvironment('MAPS_API_KEY'),
    );
    if (widget.initialStations != null) {
      _stations = widget.initialStations!;
      _isLoading = false;
      _rebuildMarkers();
    } else {
      _initLocationAndLoad();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _initLocationAndLoad() async {
    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });
    LatLng target = _fallbackCenter;
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.whileInUse ||
          perm == LocationPermission.always) {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings:
              const LocationSettings(accuracy: LocationAccuracy.high),
        );
        _currentPosition = pos;
        target = LatLng(pos.latitude, pos.longitude);
      } else {
        _statusMessage =
            'Location permission unavailable — showing stations around default city center.';
      }
    } catch (_) {
      _statusMessage =
          'Could not detect GPS location — showing stations around default city center.';
    }
    await _fetchLiveStations(target);
  }

  Future<void> _fetchLiveStations(LatLng center, {String? keyword}) async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    final activeKeyword = (keyword != null && keyword.trim().isNotEmpty)
        ? keyword.trim()
        : (_selectedCategory != 'All' ? _selectedCategory : null);

    final places = await _mapsService.searchEvStations(
      location: center,
      radius: 15000,
      keyword: activeKeyword,
    );

    if (!mounted) return;
    final converted = places
        .map(
          (p) => EvStationModel.fromNearbyPlace(
            p,
            userLat: _currentPosition?.latitude ?? center.latitude,
            userLng: _currentPosition?.longitude ?? center.longitude,
            quickPlaceType: _selectedCategory,
          ),
        )
        .toList()
      ..sort((a, b) => a.distance.compareTo(b.distance));

    setState(() {
      _stations = converted;
      _isLoading = false;
      if (converted.isEmpty) {
        _statusMessage = _mapsService.apiKey.trim().isEmpty
            ? 'Maps API key is not configured for live station lookup.'
            : 'No live EV charging stations found nearby for this filter.';
      } else {
        _statusMessage = null;
      }
      _rebuildMarkers();
    });
    _zoomToFit();
  }

  List<EvStationModel> get _visibleStations {
    if (_searchQuery.isEmpty) return _stations;
    final q = _searchQuery.toLowerCase();
    return _stations
        .where(
          (s) =>
              s.name.toLowerCase().contains(q) ||
              s.address.toLowerCase().contains(q) ||
              s.connectorTypes.any((c) => c.toLowerCase().contains(q)),
        )
        .toList();
  }

  void _rebuildMarkers() {
    _markers.clear();
    for (final station in _visibleStations) {
      _markers.add(
        Marker(
          markerId: MarkerId(
            station.placeId.isNotEmpty ? station.placeId : station.name,
          ),
          position: LatLng(station.latitude, station.longitude),
          infoWindow: InfoWindow(
            title: station.name,
            snippet: '${station.distance} km • ${station.slotsLabel}',
            onTap: () => _openDetails(station),
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueGreen,
          ),
        ),
      );
    }
  }

  void _zoomToFit() {
    if (_mapController == null) return;
    final list = _visibleStations;
    if (list.isEmpty) return;

    double minLat = list.first.latitude;
    double maxLat = list.first.latitude;
    double minLng = list.first.longitude;
    double maxLng = list.first.longitude;

    if (_currentPosition != null) {
      minLat = minLat < _currentPosition!.latitude
          ? minLat
          : _currentPosition!.latitude;
      maxLat = maxLat > _currentPosition!.latitude
          ? maxLat
          : _currentPosition!.latitude;
      minLng = minLng < _currentPosition!.longitude
          ? minLng
          : _currentPosition!.longitude;
      maxLng = maxLng > _currentPosition!.longitude
          ? maxLng
          : _currentPosition!.longitude;
    }
    for (final s in list.take(8)) {
      if (s.latitude < minLat) minLat = s.latitude;
      if (s.latitude > maxLat) maxLat = s.latitude;
      if (s.longitude < minLng) minLng = s.longitude;
      if (s.longitude > maxLng) maxLng = s.longitude;
    }
    if ((maxLat - minLat).abs() < 0.002 && (maxLng - minLng).abs() < 0.002) {
      _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(LatLng(minLat, minLng), 14),
      );
      return;
    }
    _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat, minLng),
          northeast: LatLng(maxLat, maxLng),
        ),
        48,
      ),
    );
  }

  void _openDetails(EvStationModel station) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EvStationDetailsScreen(station: station),
      ),
    );
  }

  LatLng get _activeCenter => _currentPosition != null
      ? LatLng(_currentPosition!.latitude, _currentPosition!.longitude)
      : _fallbackCenter;

  @override
  Widget build(BuildContext context) {
    final visible = _visibleStations;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              UtilityAppBar(
                title: 'EV Charging Stations',
                badgeLabel: 'LIVE PLACES • REAL STATIONS',
                trailingWidget: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Pressable(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const EvHistoryScreen(),
                          ),
                        );
                      },
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration:
                            AppColors.neumorphicDecoration(isCircle: true),
                        child: const Icon(
                          Icons.history_rounded,
                          size: 18,
                          color: AppColors.brandContrast,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Pressable(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EvFiltersScreen(
                              initialStations: _stations,
                              centerLocation: _activeCenter,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration:
                            AppColors.neumorphicDecoration(isCircle: true),
                        child: const Icon(
                          Icons.tune_rounded,
                          size: 18,
                          color: AppColors.brandContrast,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: AppColors.neumorphicDecoration(borderRadius: 10),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.search_rounded,
                        size: 20,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          textInputAction: TextInputAction.search,
                          onSubmitted: (val) =>
                              _fetchLiveStations(_activeCenter, keyword: val),
                          onChanged: (val) {
                            setState(() {
                              _searchQuery = val.trim();
                              _rebuildMarkers();
                            });
                            _debounce?.cancel();
                            if (val.trim().length >= 3) {
                              _debounce = Timer(
                                const Duration(milliseconds: 650),
                                () => _fetchLiveStations(
                                  _activeCenter,
                                  keyword: val.trim(),
                                ),
                              );
                            }
                          },
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 13.5,
                            color: AppColors.textPrimary,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Search EV hub, area, charger...',
                            hintStyle: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                          ),
                        ),
                      ),
                      if (_searchQuery.isNotEmpty)
                        InkWell(
                          onTap: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                            _fetchLiveStations(_activeCenter);
                          },
                          child: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.brandContrast,
                  onRefresh: () => _fetchLiveStations(_activeCenter),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildMapCard(),
                        const SizedBox(height: 14),
                        SizedBox(
                          height: 40,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _quickCategories.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 8),
                            itemBuilder: (_, index) {
                              final cat = _quickCategories[index];
                              final active = _selectedCategory == cat.label;
                              return Pressable(
                                onTap: () {
                                  setState(
                                      () => _selectedCategory = cat.label);
                                  _fetchLiveStations(
                                    _activeCenter,
                                    keyword: cat.label == 'All'
                                        ? _searchQuery
                                        : cat.label,
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12),
                                  decoration: active
                                      ? AppColors.frostedDecoration(
                                          selected: true, borderRadius: 10)
                                      : AppColors.tactileTileDecoration(
                                          borderRadius: 10),
                                  child: Row(
                                    children: [
                                      Icon(
                                        cat.icon,
                                        size: 15,
                                        color: AppColors.brandContrast,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        cat.label,
                                        style: const TextStyle(
                                          fontFamily: 'HelveticaNeue',
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Nearby Real Stations',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            if (!_isLoading && visible.isNotEmpty)
                              Text(
                                '${visible.length} found',
                                style: const TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.success,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (_isLoading)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 36),
                            child: Center(child: ObparkLoader(size: 34)),
                          )
                        else if (visible.isEmpty)
                          UtilityEmptyStateCard(
                            icon: Icons.ev_station_outlined,
                            title: 'No EV Stations Found',
                            message: _statusMessage ??
                                'Try clearing filters or searching another nearby hub.',
                            actionLabel: 'Retry Live Lookup',
                            onAction: () => _fetchLiveStations(_activeCenter),
                          )
                        else
                          ...visible.map(_buildStationCard),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMapCard() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: AppColors.neumorphicDecoration(borderRadius: 12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeInOut,
        height: _isMapExpanded ? 290 : 185,
        width: double.infinity,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Stack(
            children: [
              GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: _activeCenter,
                  zoom: 13,
                ),
                onMapCreated: (c) {
                  _mapController = c;
                  _zoomToFit();
                },
                markers: _markers,
                myLocationEnabled: _currentPosition != null,
                myLocationButtonEnabled: true,
                zoomControlsEnabled: false,
                gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                  Factory<OneSequenceGestureRecognizer>(
                    () => EagerGestureRecognizer(),
                  ),
                },
              ),
              Positioned(
                top: 10,
                left: 10,
                child: Pressable(
                  onTap: () => setState(() => _isMapExpanded = !_isMapExpanded),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: AppColors.neumorphicDecoration(isCircle: true),
                    child: Icon(
                      _isMapExpanded
                          ? Icons.close_fullscreen_rounded
                          : Icons.open_in_full_rounded,
                      size: 16,
                      color: AppColors.brandContrast,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStationCard(EvStationModel station) {
    return Pressable(
      onTap: () => _openDetails(station),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(15),
        decoration: AppColors.neumorphicDecoration(borderRadius: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: AppColors.flatIconBadgeDecoration(borderRadius: 10),
                  child: const Icon(
                    Icons.ev_station_rounded,
                    color: AppColors.brandContrast,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        station.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        station.address,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: (station.isOpen ? AppColors.success : AppColors.error)
                        .withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    station.isOpen ? 'OPEN' : 'CLOSED',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color:
                          station.isOpen ? AppColors.success : AppColors.error,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _metaChip(
                  Icons.near_me_outlined,
                  '${station.distance.toStringAsFixed(1)} km',
                ),
                const SizedBox(width: 8),
                if (station.rating > 0) ...[
                  _metaChip(
                    Icons.star_rounded,
                    station.rating.toStringAsFixed(1),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    station.connectorTypes.isNotEmpty
                        ? station.connectorTypes.join(' • ')
                        : station.slotsLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandContrast,
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _metaChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.brandContrast),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.brandContrast,
            ),
          ),
        ],
      ),
    );
  }
}
