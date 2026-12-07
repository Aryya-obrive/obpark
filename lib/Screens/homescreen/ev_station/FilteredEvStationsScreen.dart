import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import '../../../models/EvStationModel.dart';
import 'EvStationDetailsScreen.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';

class FilteredEvStationsScreen extends StatefulWidget {
  final String? selectedQuickPlace;
  final String? selectedConnectorType;
  final String? selectedChargingSpeed;
  final String? selectedAvailability;
  final double priceRangeValue;

  const FilteredEvStationsScreen({
    super.key,
    this.selectedQuickPlace,
    this.selectedConnectorType,
    this.selectedChargingSpeed,
    this.selectedAvailability,
    required this.priceRangeValue,
  });

  @override
  State<FilteredEvStationsScreen> createState() => _FilteredEvStationsScreenState();
}

class _FilteredEvStationsScreenState extends State<FilteredEvStationsScreen> {
  List<EvStationModel> _allStations = [];
  List<EvStationModel> _filteredStations = [];
  String _currentSort = 'Distance'; // Distance, Rating, Price

  @override
  void initState() {
    super.initState();
    _allStations = getRealEvStations();
    _applyFilters();
    _fetchLocationAndRefresh();
  }

  void _fetchLocationAndRefresh() async {
    try {
      final perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.whileInUse || perm == LocationPermission.always) {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
        );
        if (mounted) {
          setState(() {
            _allStations = getRealEvStations(userLat: pos.latitude, userLng: pos.longitude);
            _applyFilters();
          });
        }
      }
    } catch (_) {}
  }

  void _applyFilters() {
    _filteredStations = _allStations.where((station) {
      // Filter by Quick Place
      if (widget.selectedQuickPlace != null) {
        final selected = widget.selectedQuickPlace!.toLowerCase();
        final stationPlace = station.quickPlaceType.toLowerCase();
        final isCommercialMatch = (selected.contains('corporate') || selected.contains('commercial')) &&
            (stationPlace.contains('corporate') || stationPlace.contains('commercial'));
        if (!isCommercialMatch && selected != stationPlace) {
          return false;
        }
      }
      // Filter by Connector Type
      if (widget.selectedConnectorType != null && !station.connectorTypes.contains(widget.selectedConnectorType)) {
        return false;
      }
      // Filter by Charging Speed
      if (widget.selectedChargingSpeed != null && station.chargingSpeed != widget.selectedChargingSpeed) {
        return false;
      }
      // Filter by Availability
      if (widget.selectedAvailability != null && station.availability != widget.selectedAvailability) {
        return false;
      }
      // Filter by Price Range
      if (widget.priceRangeValue > 0 && station.pricePerKwh > widget.priceRangeValue) {
        return false;
      }
      return true;
    }).toList();

    _sortStations();
  }

  void _sortStations() {
    setState(() {
      if (_currentSort == 'Distance') {
        _filteredStations.sort((a, b) => a.distance.compareTo(b.distance));
      } else if (_currentSort == 'Rating') {
        _filteredStations.sort((a, b) => b.rating.compareTo(a.rating)); // Highest rating first
      } else if (_currentSort == 'Price') {
        _filteredStations.sort((a, b) => a.pricePerKwh.compareTo(b.pricePerKwh)); // Lowest price first
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFFAFAFA),
      body: Column(
        children: [
          _buildTopBar(context),
          Expanded(
            child: _filteredStations.isEmpty
                ? const Center(
                    child: Text(
                      'No stations found matching your criteria.',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(top: 10, bottom: 30),
                    itemCount: _filteredStations.length,
                    itemBuilder: (context, index) {
                      final station = _filteredStations[index];
                      return _buildStationCard(station);
                    },
                  ),
          ),
        ],
      ),
    ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Container(
      color: const Color(0xFF00392F),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomBackButton(),
                  const Text(
                    'EV Stations Near You',
                    style: TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Icon(Icons.notifications_none, color: Colors.white, size: 28),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_filteredStations.length} stations found',
                    style: const TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00392F),
                    ),
                  ),
                  Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _currentSort,
                        icon: const Icon(Icons.keyboard_arrow_down, size: 18, color: Color(0xFF00392F)),
                        elevation: 4,
                        dropdownColor: Colors.white,
                        style: const TextStyle(
                          color: Color(0xFF00392F), 
                          fontSize: 13, 
                          fontWeight: FontWeight.w600
                        ),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            _currentSort = newValue;
                            _sortStations();
                          }
                        },
                        items: <String>['Distance', 'Rating', 'Price']
                            .map<DropdownMenuItem<String>>((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text('Sort by: $value'),
                          );
                        }).toList(),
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

  Widget _buildStationCard(EvStationModel station) {
    // Parse charging speed for badge display
    String speedBadge = station.chargingSpeed.contains('DC') ? 'DC Fast' : (station.chargingSpeed.contains('Ultra') ? 'Ultra Fast' : 'AC');

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => EvStationDetailsScreen(station: station),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      station.name,
                      style: const TextStyle(
                        fontFamily: 'Microgramma',
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF00392F),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      station.address,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 14, color: Color(0xFFFFA000)), // Amber star
                        const SizedBox(width: 4),
                        Text(
                          station.rating.toString(),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${station.distance} km',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${station.availableSlots}/${station.totalSlots} available',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: station.availableSlots > 0 ? const Color(0xFF00392F) : Colors.red,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F3EF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Text(
                      speedBadge.split(' ')[0], // e.g. "DC"
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF00392F),
                      ),
                    ),
                    if (speedBadge.split(' ').length > 1) ...[
                      const SizedBox(width: 4),
                      Text(
                        speedBadge.split(' ').sublist(1).join(' '), // e.g. "Fast"
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF00392F),
                        ),
                      ),
                    ],
                    const Icon(
                      Icons.ev_station,
                      color: Color(0xFF00392F),
                      size: 20,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '₹${station.pricePerKwh.toInt()}/kWh',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.black54,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      ),
    );
  }
}
