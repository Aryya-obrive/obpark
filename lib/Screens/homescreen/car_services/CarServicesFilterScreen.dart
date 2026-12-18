import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'FilteredCarServicesScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class CarServicesFilterScreen extends StatefulWidget {
  const CarServicesFilterScreen({super.key});

  @override
  State<CarServicesFilterScreen> createState() => _CarServicesFilterScreenState();
}

class _CarServicesFilterScreenState extends State<CarServicesFilterScreen> {
  bool _openNow = true;
  bool _offers = true;

  String _distance = 'Within 5 km';
  String _ratings = '4.0+';
  String _sortBy = 'Recommended';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.brandPrimary,
        elevation: 0,
        leading: const CustomBackButton(),
        systemOverlayStyle: SystemUiOverlayStyle.light,
        title: const Text(
          'Search & Filters',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 18,
            color: AppColors.brandContrast,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Background Header Card (Matches EvStationFinderScreen style)
          Container(
            height: 140,
            decoration: const BoxDecoration(
              color: AppColors.brandPrimary,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
          ),
          Column(
            children: [
              const SizedBox(height: 16),
              _buildSearchBar(),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Quick Filters',
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildQuickFiltersGrid(),
                      const SizedBox(height: 32),
                      const Text(
                        'Filters',
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildFiltersList(),
                    ],
                  ),
                ),
              ),
              _buildBottomButtons(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          children: [
            const Icon(Icons.search, color: AppColors.textSecondary, size: 20),
            const SizedBox(width: 8),
            const Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Car service, repair, wash...',
                  hintStyle: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  filled: false,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickFiltersGrid() {
    final filters = [
      {'name': 'Car Wash', 'icon': Icons.local_car_wash},
      {'name': 'Service', 'icon': Icons.build},
      {'name': 'Repairs', 'icon': Icons.handyman},
      {'name': 'AC Service', 'icon': Icons.ac_unit},
      {'name': 'Tyres', 'icon': Icons.tire_repair},
      {'name': 'Battery', 'icon': Icons.battery_charging_full},
      {'name': 'Detailing', 'icon': Icons.cleaning_services},
      {'name': 'More', 'icon': Icons.more_horiz},
    ];

    Widget buildCard(Map<String, dynamic> filter) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.01),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              filter['icon'] as IconData,
              color: AppColors.brandPrimary,
              size: 24,
            ),
            const SizedBox(height: 8),
            Text(
              filter['name'] as String,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: buildCard(filters[0])),
            const SizedBox(width: 8),
            Expanded(child: buildCard(filters[1])),
            const SizedBox(width: 8),
            Expanded(child: buildCard(filters[2])),
            const SizedBox(width: 8),
            Expanded(child: buildCard(filters[3])),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: buildCard(filters[4])),
            const SizedBox(width: 8),
            Expanded(child: buildCard(filters[5])),
            const SizedBox(width: 8),
            Expanded(child: buildCard(filters[6])),
            const SizedBox(width: 8),
            Expanded(child: buildCard(filters[7])),
          ],
        ),
      ],
    );
  }

  Widget _buildFiltersList() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.05),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildFilterRowDropdown(
            'Distance', 
            _distance, 
            ['Within 5 km', 'Within 10 km', 'Within 20 km', 'Any'],
            (val) => setState(() => _distance = val!),
          ),
          _buildDivider(),
          _buildFilterRowDropdown(
            'Ratings', 
            _ratings, 
            ['4.0+', '4.5+', '3.0+', 'Any'],
            (val) => setState(() => _ratings = val!),
            icon: Icons.star,
          ),
          _buildDivider(),
          _buildFilterRowDropdown(
            'Sort By', 
            _sortBy, 
            ['Recommended', 'Distance', 'Rating', 'Price'],
            (val) => setState(() => _sortBy = val!),
          ),
          _buildDivider(),
          _buildFilterRowSwitch('Open Now', _openNow, (val) {
            setState(() {
              _openNow = val;
            });
          }),
          _buildDivider(),
          _buildFilterRowSwitch('Offers', _offers, (val) {
            setState(() {
              _offers = val;
            });
          }),
        ],
      ),
    );
  }

  Widget _buildFilterRowDropdown(String title, String value, List<String> items, ValueChanged<String?> onChanged, {IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: AppColors.success, size: 14),
                const SizedBox(width: 4),
              ],
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: value,
                  icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.brandContrast, size: 16),
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  onChanged: onChanged,
                  items: items.map<DropdownMenuItem<String>>((String item) {
                    return DropdownMenuItem<String>(
                      value: item,
                      child: Text(item),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterRowSwitch(String title, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: AppColors.brandPrimary,
            inactiveThumbColor: Colors.grey.shade400,
            inactiveTrackColor: Colors.grey.shade200,
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 1,
      color: Colors.grey.shade200,
    );
  }

  Widget _buildBottomButtons() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.1),
              spreadRadius: 1,
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () {
                  // Clear action
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Text(
                      'Clear All',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: GestureDetector(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const FilteredCarServicesScreen()),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: AppColors.brandPrimary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Text(
                      'Apply Filters',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.brandContrast,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
