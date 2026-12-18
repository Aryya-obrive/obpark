import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'EvFiltersScreen.dart';
import '../../../models/EvStationModel.dart';
import 'EvStationDetailsScreen.dart';
import 'package:ob_park/widgets/obpark_loader.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class EvStationFinderScreen extends StatefulWidget {
  const EvStationFinderScreen({super.key});

  @override
  State<EvStationFinderScreen> createState() => _EvStationFinderScreenState();
}

class _EvStationFinderScreenState extends State<EvStationFinderScreen> {
  GoogleMapController? _mapController;
  Position? _currentPosition;
  bool _isLoading = true;
  final Set<Marker> _markers = {};
  String _selectedCategory = 'All';
  bool _isMapExpanded = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  List<EvStationModel> _stations = [];

  @override
  void initState() {
    super.initState();
    _stations = getRealEvStations();
    _determinePosition();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _mapController?.dispose();
    super.dispose();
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
        if (mounted) {
          setState(() {
            _currentPosition = position;
            _stations = getRealEvStations(
              userLat: position.latitude,
              userLng: position.longitude,
            );
            _isLoading = false;
            _loadMarkers();
          });
          _zoomToFitStations();
        }
      } else {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _loadMarkers();
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _loadMarkers();
        });
      }
    }
  }

  List<EvStationModel> get _displayedStations {
    return _stations.where((station) {
      final matchesCategory = _selectedCategory == 'All' ||
          station.quickPlaceType.toLowerCase() == _selectedCategory.toLowerCase();
      final matchesSearch = _searchQuery.isEmpty ||
          station.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          station.address.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          station.quickPlaceType.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  void _loadMarkers() {
    setState(() {
      _markers.clear();
      final stationsToShow = _displayedStations;
      for (var station in stationsToShow) {
        _markers.add(
          Marker(
            markerId: MarkerId(station.name),
            position: LatLng(station.latitude, station.longitude),
            infoWindow: InfoWindow(
              title: station.name,
              snippet: '${station.availableSlots}/${station.totalSlots} Slots • ₹${station.pricePerKwh}/kWh',
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
            onTap: () {
              _showStationDetails(station);
            },
          ),
        );
      }
    });
  }

  void _zoomToFitStations() {
    if (_mapController == null || _displayedStations.isEmpty) return;
    if (_displayedStations.length == 1) {
      _panToStation(_displayedStations.first);
      return;
    }

    double minLat = _displayedStations.first.latitude;
    double maxLat = _displayedStations.first.latitude;
    double minLng = _displayedStations.first.longitude;
    double maxLng = _displayedStations.first.longitude;

    if (_currentPosition != null) {
      minLat = min(minLat, _currentPosition!.latitude);
      maxLat = max(maxLat, _currentPosition!.latitude);
      minLng = min(minLng, _currentPosition!.longitude);
      maxLng = max(maxLng, _currentPosition!.longitude);
    }

    for (var s in _displayedStations) {
      if (s.latitude < minLat) minLat = s.latitude;
      if (s.latitude > maxLat) maxLat = s.latitude;
      if (s.longitude < minLng) minLng = s.longitude;
      if (s.longitude > maxLng) maxLng = s.longitude;
    }

    final bounds = LatLngBounds(
      southwest: LatLng(minLat - 0.005, minLng - 0.005),
      northeast: LatLng(maxLat + 0.005, maxLng + 0.005),
    );

    _mapController?.animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
  }

  void _showStationDetails(EvStationModel station) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EvStationDetailsScreen(station: station),
      ),
    );
  }

  void _panToStation(EvStationModel station) {
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(station.latitude, station.longitude),
          zoom: 15.0,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          children: [
            // Background Header
            Container(
              height: 220,
              decoration: const BoxDecoration(
                color: AppColors.brandPrimary,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  _buildAppBar(context),
                  const SizedBox(height: 16),
                  _buildSearchBar(),
                  const SizedBox(height: 16),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        children: [
                          _buildMapSection(),
                          const SizedBox(height: 20),
                          _buildCategoriesSection(),
                          const SizedBox(height: 24),
                          _buildNearbyStationsSection(context),
                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const CustomBackButton(),
          const Text(
            'EV Station Finder',
            style: TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.brandContrast,
            ),
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const EvFiltersScreen()),
              );
            },
            child: const Icon(Icons.tune, color: Colors.white, size: 28),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.0),
              child: Icon(Icons.search, color: Colors.grey, size: 20),
            ),
            Expanded(
              child: Center(
                child: TextField(
                  controller: _searchController,
                  textAlignVertical: TextAlignVertical.center,
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 12,
                    color: Colors.black87,
                  ),
                  onChanged: (val) {
                    setState(() {
                      _searchQuery = val;
                      _loadMarkers();
                    });
                  },
                  decoration: const InputDecoration(
                    hintText: 'Search location, mall, office, airport...',
                    hintStyle: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    filled: false,
                    isCollapsed: true,
                  ),
                ),
              ),
            ),
            if (_searchQuery.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.clear, color: Colors.grey, size: 18),
                onPressed: () {
                  _searchController.clear();
                  setState(() {
                    _searchQuery = '';
                    _loadMarkers();
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapSection() {
    final LatLng defaultTarget = _currentPosition != null
        ? LatLng(_currentPosition!.latitude, _currentPosition!.longitude)
        : (_stations.isNotEmpty
            ? LatLng(_stations.first.latitude, _stations.first.longitude)
            : const LatLng(12.9352, 77.6245));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        height: _isMapExpanded ? 380.0 : 220.0,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.secondarySurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: _isLoading
              ? const ObparkLoader(message: 'Loading EV stations...')
              : Stack(
                  children: [
                    Positioned.fill(
                      child: GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: defaultTarget,
                          zoom: 13.0,
                        ),
                        myLocationEnabled: true,
                        myLocationButtonEnabled: false,
                        zoomControlsEnabled: false,
                        markers: _markers,
                        gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                          Factory<OneSequenceGestureRecognizer>(
                            () => EagerGestureRecognizer(),
                          ),
                        },
                        onMapCreated: (GoogleMapController controller) {
                          _mapController = controller;
                          _zoomToFitStations();
                        },
                      ),
                    ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _isMapExpanded = !_isMapExpanded;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.15),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            _isMapExpanded ? Icons.fullscreen_exit : Icons.fullscreen,
                            color: AppColors.brandPrimary,
                            size: 20,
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

  Widget _buildCategoriesSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Find Nearby EV Stations',
            style: TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Fast • Reliable • Everywhere',
            style: TextStyle(
              fontSize: 12,
              color: Colors.teal.shade800,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCategoryIcon(Icons.storefront, 'Malls'),
              _buildCategoryIcon(Icons.business, 'Commercial'),
              _buildCategoryIcon(Icons.flight_takeoff, 'Airports'),
              _buildCategoryIcon(Icons.local_hospital, 'Hospitals'),
              _buildCategoryIcon(Icons.more_horiz, 'More'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryIcon(IconData icon, String label) {
    final isSelected = _selectedCategory == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategory = isSelected ? 'All' : label;
          _loadMarkers();
        });
        _zoomToFitStations();
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.brandPrimary : AppColors.secondarySurface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: isSelected ? AppColors.brandContrast : AppColors.textPrimary, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNearbyStationsSection(BuildContext context) {
    final stations = _displayedStations;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _selectedCategory == 'All' ? 'Nearby Stations' : '$_selectedCategory Stations',
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              if (_selectedCategory != 'All')
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedCategory = 'All';
                      _loadMarkers();
                    });
                    _zoomToFitStations();
                  },
                  child: Text(
                    'Clear Filter',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.red.shade700,
                    ),
                  ),
                )
              else
                Text(
                  '${stations.length} Available',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal.shade800,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (stations.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 32),
              alignment: Alignment.center,
              child: const Text(
                'No stations found for this selection.',
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
            )
          else
            ...stations.map((station) => Padding(
                  padding: const EdgeInsets.only(bottom: 14.0),
                  child: _buildStationCard(context, station),
                )),
        ],
      ),
    );
  }

  Widget _buildStationCard(BuildContext context, EvStationModel station) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => EvStationDetailsScreen(station: station),
          ),
        );
      },
      child: _buildStationCardUI(station),
    );
  }

  Widget _buildStationCardUI(EvStationModel station) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.secondarySurface,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.ev_station, color: AppColors.brandContrast, size: 24),
              ),
              const SizedBox(height: 6),
              const Row(
                children: [
                  Icon(Icons.directions_car, size: 12, color: Colors.grey),
                  SizedBox(width: 4),
                  Icon(Icons.two_wheeler, size: 12, color: Colors.grey),
                ],
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        station.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.secondarySurface,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.star, size: 12, color: AppColors.brandContrast),
                          const SizedBox(width: 2),
                          Text(
                            station.rating.toString(),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  station.address,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${station.distance} km away',
                      style: const TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.secondarySurface,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${station.availableSlots}/${station.totalSlots} Slots',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
