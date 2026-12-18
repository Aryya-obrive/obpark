import 'package:flutter/material.dart';
import 'BookMechanicVehicleDetailsScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';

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
  const BookMechanicScreen({super.key});

  @override
  State<BookMechanicScreen> createState() => _BookMechanicScreenState();
}

class _BookMechanicScreenState extends State<BookMechanicScreen> {
  final TextEditingController _searchController = TextEditingController();

  static const Color primaryDark = AppColors.textPrimary;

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
      backgroundColor: AppColors.brandPrimary,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top Header Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.arrow_back,
                          color: AppColors.brandContrast,
                          size: 24,
                        ),
                      ),
                      const Expanded(
                        child: Center(
                          child: Text(
                            'Select Service',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              color: AppColors.brandContrast,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 48), // Balance back button
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'What does your car need?',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      color: AppColors.brandContrast.withOpacity(0.85),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),

            // White Content Body Card
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(28),
                    topRight: Radius.circular(28),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(28),
                    topRight: Radius.circular(28),
                  ),
                  child: ListView(
                    padding: const EdgeInsets.all(20.0),
                    children: [
                      // Search Bar
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.grey.shade300, width: 1),
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (value) {
                            setState(() {
                              _searchQuery = value;
                            });
                          },
                          decoration: const InputDecoration(
                            hintText: 'Search for a service',
                            hintStyle: TextStyle(
                              color: Colors.grey,
                              fontSize: 15,
                            ),
                            prefixIcon: Icon(
                              Icons.search,
                              color: primaryDark,
                              size: 24,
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
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: primaryDark,
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Popular Services Grid (2 Columns)
                      filteredPopular.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.symmetric(vertical: 24.0),
                              child: Center(
                                child: Text(
                                  'No services found for "$_searchQuery"',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            )
                          : GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 14,
                                mainAxisSpacing: 14,
                                childAspectRatio: 1.1,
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
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: primaryDark,
                        ),
                      ),

                      const SizedBox(height: 16),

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

                      const SizedBox(height: 20),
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

  Widget _buildPopularCard(ServiceItemData service) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BookMechanicVehicleDetailsScreen(
                serviceTitle: service.title,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                service.icon,
                size: 32,
                color: primaryDark,
              ),
              const SizedBox(height: 10),
              Text(
                service.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: primaryDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                service.price,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMoreCard(ServiceItemData service) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BookMechanicVehicleDetailsScreen(
                serviceTitle: service.title.replaceAll('\n', ' '),
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: primaryDark.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  service.icon,
                  size: 22,
                  color: primaryDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                service.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: primaryDark,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
