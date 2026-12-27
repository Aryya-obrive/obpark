import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/obpark_loader.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'CarServiceDetailScreen.dart';
import 'CarServicesFilterScreen.dart';

class CarServicesScreen extends StatefulWidget {
  final List<Map<String, dynamic>> workshops;

  const CarServicesScreen({
    super.key,
    this.workshops = const [],
  });

  @override
  State<CarServicesScreen> createState() => _CarServicesScreenState();
}

class _CarServicesScreenState extends State<CarServicesScreen> {
  Position? _currentPosition;
  bool _isLoading = true;
  bool _isMapExpanded = false;
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All Services';
  String _query = '';

  static const List<({String name, IconData icon})> _categories = [
    (name: 'All Services', icon: Icons.grid_view_rounded),
    (name: 'Car Wash', icon: Icons.local_car_wash_outlined),
    (name: 'Service', icon: Icons.build_outlined),
    (name: 'Repair', icon: Icons.handyman_outlined),
    (name: 'Tyres', icon: Icons.tire_repair_outlined),
    (name: 'Battery', icon: Icons.battery_charging_full_rounded),
    (name: 'AC Service', icon: Icons.ac_unit_rounded),
    (name: 'Detailing', icon: Icons.cleaning_services_outlined),
  ];

  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _determinePosition() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings:
              const LocationSettings(accuracy: LocationAccuracy.high),
        );
        if (mounted) {
          setState(() {
            _currentPosition = pos;
            _isLoading = false;
          });
        }
      } else if (mounted) {
        setState(() => _isLoading = false);
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<Map<String, dynamic>> get _filteredWorkshops {
    return widget.workshops.where((w) {
      final title = (w['title'] ?? '').toString().toLowerCase();
      final location = (w['location'] ?? '').toString().toLowerCase();
      final tags = (w['tags'] as List?)?.map((e) => e.toString().toLowerCase()).toList() ?? [];
      final matchesQuery = _query.isEmpty ||
          title.contains(_query.toLowerCase()) ||
          location.contains(_query.toLowerCase());
      final matchesCategory = _selectedCategory == 'All Services' ||
          tags.any((t) => t.contains(_selectedCategory.toLowerCase()));
      return matchesQuery && matchesCategory;
    }).toList();
  }

  Set<Marker> get _markers {
    final Set<Marker> out = {};
    for (int i = 0; i < _filteredWorkshops.length; i++) {
      final w = _filteredWorkshops[i];
      final lat = (w['lat'] as num?)?.toDouble();
      final lng = (w['lng'] as num?)?.toDouble();
      if (lat == null || lng == null) continue;
      out.add(
        Marker(
          markerId: MarkerId('workshop_$i'),
          position: LatLng(lat, lng),
          infoWindow: InfoWindow(
            title: w['title']?.toString() ?? 'Workshop',
            snippet: w['openStatus']?.toString() ?? '',
          ),
        ),
      );
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final workshops = _filteredWorkshops;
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
                title: 'Car Services Near You',
                supportTitle: 'Car Services Help',
                supportBody:
                    'Browse verified nearby auto workshops synced to your current location.',
                supportPoints: const [
                  'Enable location access to center the map on your area.',
                  'Use filters to narrow workshops by service type or rating.',
                ],
                trailingWidget: Pressable(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CarServicesFilterScreen(
                          workshops: widget.workshops,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: AppColors.neumorphicDecoration(isCircle: true),
                    child: const Icon(
                      Icons.tune_rounded,
                      color: AppColors.brandContrast,
                      size: 19,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: AppColors.neumorphicDecoration(borderRadius: 10),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.search_rounded,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: (val) => setState(() => _query = val.trim()),
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 13.5,
                            color: AppColors.textPrimary,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Search service, workshop, location...',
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
                    ],
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildMapCard(),
                      const SizedBox(height: 20),
                      const Text(
                        'Service Categories',
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildServicesGrid(),
                      const SizedBox(height: 22),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Workshops Near You',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (workshops.isNotEmpty)
                            Text(
                              '${workshops.length} available',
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
                      if (workshops.isEmpty)
                        const UtilityEmptyStateCard(
                          icon: Icons.storefront_outlined,
                          title: 'No Partner Workshops Available',
                          message:
                              'Verified car service workshops near your location will appear here as they are onboarded.',
                        )
                      else
                        ...workshops.map(_buildWorkshopCard),
                    ],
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
        height: _isMapExpanded ? 260 : 175,
        width: double.infinity,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Stack(
            children: [
              _isLoading
                  ? const Center(child: ObparkLoader(size: 32))
                  : GoogleMap(
                      initialCameraPosition: CameraPosition(
                        target: _currentPosition != null
                            ? LatLng(
                                _currentPosition!.latitude,
                                _currentPosition!.longitude,
                              )
                            : const LatLng(20.5937, 78.9629),
                        zoom: _currentPosition != null ? 14 : 4,
                      ),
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

  Widget _buildServicesGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.92,
      ),
      itemCount: _categories.length,
      itemBuilder: (context, index) {
        final item = _categories[index];
        final isSelected = _selectedCategory == item.name;
        return Pressable(
          onTap: () => setState(() => _selectedCategory = item.name),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: isSelected
                ? AppColors.frostedDecoration(selected: true, borderRadius: 10)
                : AppColors.tactileTileDecoration(borderRadius: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  item.icon,
                  size: 22,
                  color: AppColors.brandContrast,
                ),
                const SizedBox(height: 6),
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildWorkshopCard(Map<String, dynamic> w) {
    final title = w['title']?.toString() ?? 'Workshop';
    final detail = w['openStatus']?.toString() ?? '';
    final rating = w['rating']?.toString() ?? '';
    final discount = w['discount']?.toString() ?? '';
    return Pressable(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CarServiceDetailScreen(
              title: title,
              rating: rating,
              openStatus: detail,
              discount: discount,
              address: w['location']?.toString() ?? '',
              services: (w['services'] as List?)?.cast<Map<String, dynamic>>() ??
                  const [],
              about: w['about']?.toString() ?? '',
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: AppColors.neumorphicDecoration(borderRadius: 12),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: AppColors.claymorphicDecoration(borderRadius: 10),
              child: const Icon(
                Icons.car_repair_rounded,
                color: AppColors.brandContrast,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (rating.isNotEmpty || detail.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      [rating, detail].where((e) => e.isNotEmpty).join(' • '),
                      style: const TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (discount.isNotEmpty)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.brandPrimary.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  discount,
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brandContrast,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
