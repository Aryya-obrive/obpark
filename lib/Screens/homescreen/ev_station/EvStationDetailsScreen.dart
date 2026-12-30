import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:ob_park/Screens/navigation/ActiveNavigationScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/models/EvStationModel.dart';
import 'package:ob_park/services/google_maps_service.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'package:url_launcher/url_launcher.dart';
import 'EvBookingScreen.dart';

class EvStationDetailsScreen extends StatefulWidget {
  final EvStationModel station;

  const EvStationDetailsScreen({super.key, required this.station});

  @override
  State<EvStationDetailsScreen> createState() => _EvStationDetailsScreenState();
}

class _EvStationDetailsScreenState extends State<EvStationDetailsScreen> {
  bool _loadingRoute = false;
  final GlobalKey _infoKey = GlobalKey();

  Future<void> _startDirections() async {
    if (_loadingRoute) return;
    setState(() => _loadingRoute = true);

    final station = widget.station;
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.whileInUse ||
          perm == LocationPermission.always) {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 8),
          ),
        );
        final origin = LatLng(pos.latitude, pos.longitude);
        final envKey = dotenv.isInitialized
            ? (dotenv.maybeGet('MAPS_API_KEY')?.trim() ?? '')
            : '';
        final mapsService = GoogleMapsService(
          envKey.isNotEmpty
              ? envKey
              : const String.fromEnvironment('MAPS_API_KEY'),
        );
        final route = await mapsService.getRoute(
          origin: origin,
          destination: LatLng(station.latitude, station.longitude),
          includeSteps: true,
        );
        if (!mounted) return;
        if (route != null && route.polylinePoints.length >= 2) {
          setState(() => _loadingRoute = false);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ActiveNavigationScreen(
                destination: station.toNearbyPlace(),
                routeInfo: route,
                startLocation: origin,
              ),
            ),
          );
          return;
        }
      }
    } catch (_) {}

    if (!mounted) return;
    setState(() => _loadingRoute = false);
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${station.latitude},${station.longitude}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.station;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const UtilityAppBar(
              title: 'Station Details',
              badgeLabel: 'LIVE STATION PROFILE',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration:
                          AppColors.neumorphicDecoration(borderRadius: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: AppColors.flatIconBadgeDecoration(
                                    borderRadius: 10),
                                child: const Icon(
                                  Icons.ev_station_rounded,
                                  size: 28,
                                  color: AppColors.brandContrast,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s.name,
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 16.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      s.address,
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 12.5,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _badge(
                                s.isOpen ? 'OPEN NOW' : 'CLOSED',
                                s.isOpen ? AppColors.success : AppColors.error,
                              ),
                              _badge(
                                '${s.distance.toStringAsFixed(1)} km away',
                                AppColors.brandContrast,
                              ),
                              if (s.rating > 0)
                                _badge(
                                  '${s.rating.toStringAsFixed(1)} ★ Google',
                                  AppColors.brandContrast,
                                ),
                              _badge(s.tariffLabel, AppColors.brandContrast),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Pressable(
                            onTap: () => showAnchoredSupportMenu(
                              context: context,
                              anchorKey: _infoKey,
                              title: s.name,
                              body: s.address,
                              points: [
                                'Status: ${s.slotsLabel}',
                                'Charger Speed: ${s.powerSummaryLabel}',
                                'Tariff: ${s.tariffLabel}',
                                'Coordinates: ${s.latitude.toStringAsFixed(5)}, ${s.longitude.toStringAsFixed(5)}',
                              ],
                            ),
                            child: Container(
                              key: _infoKey,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppColors.secondarySurface,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.info_outline_rounded,
                                      size: 16,
                                      color: AppColors.brandContrast),
                                  SizedBox(width: 6),
                                  Text(
                                    'Station & Tariff Details',
                                    style: TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.brandContrast,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Connectors & Power',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (s.evConnectors.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(15),
                        decoration:
                            AppColors.tactileTileDecoration(borderRadius: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                s.powerSummaryLabel,
                                style: const TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Text(
                              s.slotsLabel,
                              style: const TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.brandContrast,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ...s.evConnectors.map((c) {
                        final countLabel = c.availableCount != null &&
                                c.count != null
                            ? '${c.availableCount}/${c.count} Free'
                            : (c.count != null
                                ? '${c.count} Port(s)'
                                : 'Available');
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration:
                              AppColors.tactileTileDecoration(borderRadius: 10),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: AppColors.flatIconBadgeDecoration(
                                    borderRadius: 8),
                                child: const Icon(
                                  Icons.electrical_services_rounded,
                                  size: 19,
                                  color: AppColors.brandContrast,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      c.displayType,
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      c.maxChargeRateKw != null
                                          ? 'Up to ${c.maxChargeRateKw!.toStringAsFixed(0)} kW'
                                          : s.chargingSpeed,
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                countLabel,
                                style: const TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.success,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    const SizedBox(height: 18),
                    const Text(
                      'Location Map',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      height: 170,
                      padding: const EdgeInsets.all(6),
                      decoration:
                          AppColors.neumorphicDecoration(borderRadius: 12),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: GoogleMap(
                          initialCameraPosition: CameraPosition(
                            target: LatLng(s.latitude, s.longitude),
                            zoom: 15,
                          ),
                          markers: {
                            Marker(
                              markerId: const MarkerId('selected_ev_station'),
                              position: LatLng(s.latitude, s.longitude),
                              infoWindow: InfoWindow(title: s.name),
                            ),
                          },
                          zoomControlsEnabled: false,
                          liteModeEnabled: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: Pressable(
                      onTap: _startDirections,
                      child: Container(
                        height: 52,
                        decoration:
                            AppColors.neumorphicDecoration(borderRadius: 10),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.directions_rounded,
                              size: 18,
                              color: AppColors.brandContrast,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _loadingRoute ? 'Loading...' : 'Directions',
                              style: const TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: UtilityPrimaryButton(
                      label: 'Book Charging Slot',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EvBookingScreen(station: s),
                          ),
                        );
                      },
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

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'HelveticaNeue',
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}
