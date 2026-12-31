import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'BookMechanicCompletedScreen.dart';
import 'BookMechanicVehicleDetailsScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/widgets/pressable.dart';

class ServiceItemData {
  final String title;
  final String price;
  final IconData icon;

  const ServiceItemData({
    required this.title,
    required this.price,
    required this.icon,
  });
}

class BookMechanicScreen extends StatefulWidget {
  final String? initialLocationAddress;
  final double? initialLat;
  final double? initialLng;

  const BookMechanicScreen({
    super.key,
    this.initialLocationAddress,
    this.initialLat,
    this.initialLng,
  });

  @override
  State<BookMechanicScreen> createState() => _BookMechanicScreenState();
}

class _BookMechanicScreenState extends State<BookMechanicScreen> {
  final TextEditingController _searchController = TextEditingController();

  final List<ServiceItemData> _popularServices = const [
    ServiceItemData(
      title: 'General Service',
      price: 'Starting ₹999',
      icon: Icons.directions_car_filled_outlined,
    ),
    ServiceItemData(
      title: 'Full Car Service',
      price: 'Starting ₹1,999',
      icon: Icons.oil_barrel_outlined,
    ),
    ServiceItemData(
      title: 'AC Service',
      price: 'Starting ₹1,299',
      icon: Icons.ac_unit_rounded,
    ),
    ServiceItemData(
      title: 'Battery Service',
      price: 'Starting ₹799',
      icon: Icons.battery_charging_full_rounded,
    ),
    ServiceItemData(
      title: 'Brake Service',
      price: 'Starting ₹1,199',
      icon: Icons.disc_full_rounded,
    ),
    ServiceItemData(
      title: 'Car Inspection',
      price: 'Starting ₹699',
      icon: Icons.fact_check_outlined,
    ),
  ];

  final List<ServiceItemData> _moreServices = const [
    ServiceItemData(
      title: 'Tyre\nService',
      price: '',
      icon: Icons.tire_repair_rounded,
    ),
    ServiceItemData(
      title: 'Denting &\nPainting',
      price: '',
      icon: Icons.car_repair_rounded,
    ),
    ServiceItemData(
      title: 'Detailing &\nCleaning',
      price: '',
      icon: Icons.cleaning_services_rounded,
    ),
    ServiceItemData(
      title: 'More',
      price: '',
      icon: Icons.more_horiz_rounded,
    ),
  ];

  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredPopular = _popularServices.where((service) {
      return service.title.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const CustomBackButton(),
        centerTitle: true,
        title: const Text(
          'Select Service',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          const Center(
            child: Text(
              'What does your car need?',
              style: TextStyle(
                fontFamily: 'HelveticaNeue',
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Search Bar
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFE9EEEC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.8),
                width: 1.0,
              ),
            ),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 15,
                color: AppColors.textPrimary,
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: const InputDecoration(
                hintText: 'Search for a service',
                hintStyle: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  color: AppColors.textSecondary,
                  fontSize: 15,
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: AppColors.brandContrast,
                  size: 22,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Popular Services Heading
          const Text(
            'Popular Services',
            style: TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 14),

          // Popular Services Grid (2 Columns)
          filteredPopular.isEmpty
              ? Container(
                  padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
                  decoration: AppColors.neumorphicDecoration(borderRadius: 12),
                  child: Center(
                    child: Text(
                      'No services found for "$_searchQuery"',
                      style: const TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 14,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                )
              : GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 1.05,
                  ),
                  itemCount: filteredPopular.length,
                  itemBuilder: (context, index) {
                    final service = filteredPopular[index];
                    return _buildPopularCard(service);
                  },
                ),

          const SizedBox(height: 28),

          // More Services Heading
          const Text(
            'More Services',
            style: TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 14),

          // More Services 4-Column Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _moreServices.map((service) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: _buildMoreCard(service),
                ),
              );
            }).toList(),
          ),

          if (kDebugMode) ...[
            const SizedBox(height: 18),
            Pressable(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const BookMechanicCompletedScreen(
                      serviceTitle: 'Full Car Service',
                      paymentMethod: 'Razorpay (Online)',
                      totalPaid: 1999,
                    ),
                  ),
                );
              },
              child: Container(
                width: double.infinity,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.formCard,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFD5E1DC)),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'Bypass to Job Complete (Debug)',
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandContrast,
                  ),
                ),
              ),
            ),
          ],

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildPopularCard(ServiceItemData service) {
    return Pressable(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BookMechanicVehicleDetailsScreen(
              serviceTitle: service.title,
              initialLocationAddress: widget.initialLocationAddress,
              initialLat: widget.initialLat,
              initialLng: widget.initialLng,
            ),
          ),
        );
      },
      child: Container(
        decoration: AppColors.neumorphicDecoration(borderRadius: 12),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: AppColors.secondarySurfaceBadge,
                shape: BoxShape.circle,
              ),
              child: Icon(
                service.icon,
                size: 24,
                color: AppColors.brandContrast,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              service.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              service.price,
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 12,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMoreCard(ServiceItemData service) {
    return Pressable(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BookMechanicVehicleDetailsScreen(
              serviceTitle: service.title.replaceAll('\n', ' '),
              initialLocationAddress: widget.initialLocationAddress,
              initialLat: widget.initialLat,
              initialLng: widget.initialLng,
            ),
          ),
        );
      },
      child: Container(
        decoration: AppColors.neumorphicDecoration(borderRadius: 12),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: const BoxDecoration(
                color: AppColors.secondarySurfaceBadge,
                shape: BoxShape.circle,
              ),
              child: Icon(
                service.icon,
                size: 20,
                color: AppColors.brandContrast,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              service.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
