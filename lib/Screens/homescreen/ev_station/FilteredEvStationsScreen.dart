import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/models/EvStationModel.dart';
import 'package:ob_park/services/google_maps_service.dart';
import 'package:ob_park/widgets/obpark_loader.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'EvStationDetailsScreen.dart';

class FilteredEvStationsScreen extends StatefulWidget {
  final List<EvStationModel> initialStations;
  final LatLng? centerLocation;
  final String? selectedQuickPlace;
  final String? selectedConnectorType;
  final String? selectedChargingSpeed;
  final String? selectedAvailability;
  final String? searchKeyword;

  const FilteredEvStationsScreen({
    super.key,
    this.initialStations = const [],
    this.centerLocation,
    this.selectedQuickPlace,
    this.selectedConnectorType,
    this.selectedChargingSpeed,
    this.selectedAvailability,
    this.searchKeyword,
  });

  @override
  State<FilteredEvStationsScreen> createState() =>
      _FilteredEvStationsScreenState();
}

class _FilteredEvStationsScreenState extends State<FilteredEvStationsScreen> {
  late final GoogleMapsService _mapsService;
  List<EvStationModel> _allStations = [];
  bool _isLoading = false;
  String _currentSort = 'Distance';
  final GlobalKey _sortKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    final envKey = dotenv.isInitialized
        ? (dotenv.maybeGet('MAPS_API_KEY')?.trim() ?? '')
        : '';
    _mapsService = GoogleMapsService(
      envKey.isNotEmpty ? envKey : const String.fromEnvironment('MAPS_API_KEY'),
    );
    if (widget.initialStations.isNotEmpty &&
        (widget.selectedQuickPlace == null ||
            widget.selectedQuickPlace!.isEmpty) &&
        (widget.searchKeyword == null || widget.searchKeyword!.isEmpty)) {
      _allStations = List<EvStationModel>.from(widget.initialStations);
    } else {
      _fetchFilteredLive();
    }
  }

  Future<void> _fetchFilteredLive() async {
    setState(() => _isLoading = true);
    LatLng target = widget.centerLocation ?? const LatLng(12.9716, 77.5946);
    try {
      if (widget.centerLocation == null) {
        final perm = await Geolocator.checkPermission();
        if (perm == LocationPermission.whileInUse ||
            perm == LocationPermission.always) {
          final pos = await Geolocator.getCurrentPosition(
            locationSettings:
                const LocationSettings(accuracy: LocationAccuracy.high),
          );
          target = LatLng(pos.latitude, pos.longitude);
        }
      }
    } catch (_) {}

    final kw = [
      if (widget.searchKeyword != null && widget.searchKeyword!.isNotEmpty)
        widget.searchKeyword!,
      if (widget.selectedQuickPlace != null &&
          widget.selectedQuickPlace!.isNotEmpty)
        widget.selectedQuickPlace!,
    ].join(' ').trim();

    final places = await _mapsService.searchEvStations(
      location: target,
      radius: 15000,
      keyword: kw.isEmpty ? null : kw,
    );
    if (!mounted) return;
    setState(() {
      _allStations = places
          .map(
            (p) => EvStationModel.fromNearbyPlace(
              p,
              userLat: target.latitude,
              userLng: target.longitude,
              quickPlaceType: widget.selectedQuickPlace ?? 'All',
            ),
          )
          .toList();
      _isLoading = false;
    });
  }

  List<EvStationModel> get _filteredStations {
    final list = _allStations.where((station) {
      if (widget.selectedConnectorType != null &&
          station.connectorTypes.isNotEmpty &&
          !station.connectorTypes.contains(widget.selectedConnectorType)) {
        return false;
      }
      if (widget.selectedChargingSpeed != null &&
          station.chargingSpeed != widget.selectedChargingSpeed) {
        return false;
      }
      if (widget.selectedAvailability == 'Available Now' && !station.isOpen) {
        return false;
      }
      return true;
    }).toList();

    if (_currentSort == 'Distance') {
      list.sort((a, b) => a.distance.compareTo(b.distance));
    } else if (_currentSort == 'Rating') {
      list.sort((a, b) => b.rating.compareTo(a.rating));
    } else if (_currentSort == 'Power') {
      list.sort((a, b) => (b.maxPowerKw ?? 0).compareTo(a.maxPowerKw ?? 0));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final stations = _filteredStations;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            UtilityAppBar(
              title: 'Filtered EV Stations',
              trailingWidget: Pressable(
                onTap: () async {
                  final chosen = await showAnchoredOptionMenu<String>(
                    context: context,
                    anchorKey: _sortKey,
                    title: 'Sort EV Stations',
                    selectedValue: _currentSort,
                    options: const [
                      (
                        value: 'Distance',
                        label: 'Nearest First',
                        subtitle: null,
                        icon: Icons.near_me_outlined
                      ),
                      (
                        value: 'Rating',
                        label: 'Highest Rated',
                        subtitle: null,
                        icon: Icons.star_outline_rounded
                      ),
                      (
                        value: 'Power',
                        label: 'Fastest Charger (kW)',
                        subtitle: null,
                        icon: Icons.bolt_rounded
                      ),
                    ],
                  );
                  if (chosen != null) setState(() => _currentSort = chosen);
                },
                child: Container(
                  key: _sortKey,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: AppColors.neumorphicDecoration(borderRadius: 10),
                  child: Row(
                    children: [
                      Text(
                        _currentSort,
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brandContrast,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: AppColors.brandContrast,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: ObparkLoader(size: 36))
                  : stations.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(16),
                          child: Center(
                            child: UtilityEmptyStateCard(
                              icon: Icons.ev_station_outlined,
                              title: 'No Matching EV Stations',
                              message:
                                  'No real EV charging stations matched all selected filters.',
                              actionLabel: 'Refresh Results',
                              onAction: _fetchFilteredLive,
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: stations.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (_, index) {
                            final s = stations[index];
                            return Pressable(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        EvStationDetailsScreen(station: s),
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.all(15),
                                decoration: AppColors.neumorphicDecoration(
                                    borderRadius: 12),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 46,
                                      height: 46,
                                      decoration:
                                          AppColors.flatIconBadgeDecoration(
                                              borderRadius: 10),
                                      child: const Icon(
                                        Icons.ev_station_rounded,
                                        color: AppColors.brandContrast,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            s.name,
                                            maxLines: 1,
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
                                            s.address,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontFamily: 'HelveticaNeue',
                                              fontSize: 12,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${s.distance} km • ${s.powerSummaryLabel}',
                                            style: const TextStyle(
                                              fontFamily: 'HelveticaNeue',
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.brandContrast,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      color: AppColors.textSecondary,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
