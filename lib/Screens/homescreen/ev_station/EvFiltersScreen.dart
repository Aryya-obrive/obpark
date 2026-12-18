import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'FilteredEvStationsScreen.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class EvFiltersScreen extends StatefulWidget {
  const EvFiltersScreen({super.key});

  @override
  State<EvFiltersScreen> createState() => _EvFiltersScreenState();
}

class _EvFiltersScreenState extends State<EvFiltersScreen> {
  // State for selections
  String? selectedQuickPlace;
  String? selectedConnectorType;
  String? selectedChargingSpeed;
  String? selectedAvailability;
  double priceRangeValue = 10; // Slider value up to 50

  void _clearAll() {
    setState(() {
      selectedQuickPlace = null;
      selectedConnectorType = null;
      selectedChargingSpeed = null;
      selectedAvailability = null;
      priceRangeValue = 10;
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
        backgroundColor: AppColors.background,
        body: Column(
        children: [
          // Header section
          Container(
            decoration: const BoxDecoration(
              color: AppColors.brandPrimary,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  _buildAppBar(context),
                  const SizedBox(height: 12),
                  _buildSearchBar(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  const Text(
                    'Quick Places',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildQuickPlacesGrid(),
                  
                  const SizedBox(height: 30),
                  const Text(
                    'Filters',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  _buildFilterSection(
                    title: 'Connector Type',
                    options: ['CCS 2', 'CHAdeMO', 'Type 2'],
                    selectedValue: selectedConnectorType,
                    onSelect: (val) => setState(() => selectedConnectorType = val),
                  ),
                  
                  const SizedBox(height: 20),
                  _buildFilterSection(
                    title: 'Charging Speed',
                    options: ['AC (3-22 kW)', 'DC Fast (23-99 kW)', 'Ultra Fast (100+ kW)'],
                    selectedValue: selectedChargingSpeed,
                    onSelect: (val) => setState(() => selectedChargingSpeed = val),
                  ),
                  
                  const SizedBox(height: 20),
                  _buildFilterSection(
                    title: 'Availability',
                    options: ['Available Now', 'Bookable'],
                    selectedValue: selectedAvailability,
                    onSelect: (val) => setState(() => selectedAvailability = val),
                  ),
                  
                  const SizedBox(height: 24),
                  const Text(
                    'Price Range (per kWh)',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildPriceSlider(),
                  
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
          
          // Bottom Buttons
          _buildBottomActions(context),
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
          CustomBackButton(),
          const Text(
            'Search & Filters',
            style: TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.brandContrast,
            ),
          ),
          const Icon(Icons.notifications_none, color: AppColors.brandContrast, size: 28),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Container(
        height: 50,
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
        child: const TextField(
          style: TextStyle(fontSize: 12, color: Colors.black87),
          textAlignVertical: TextAlignVertical.center,
          decoration: InputDecoration(
            hintText: 'Search location, mall, office, airport...',
            hintStyle: TextStyle(color: Colors.grey, fontSize: 12),
            prefixIcon: Padding(
              padding: EdgeInsets.only(top: 4.0),
              child: Icon(Icons.search, color: Colors.grey, size: 20),
            ),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            disabledBorder: InputBorder.none,
            filled: false,
            contentPadding: EdgeInsets.symmetric(horizontal: 16),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickPlacesGrid() {
    final places = [
      {'icon': Icons.storefront, 'label': 'Malls'},
      {'icon': Icons.business, 'label': 'Corporate Offices'},
      {'icon': Icons.flight_takeoff, 'label': 'Airports'},
      {'icon': Icons.local_hospital, 'label': 'Hospitals'},
      {'icon': Icons.hotel, 'label': 'Hotels'},
      {'icon': Icons.more_horiz, 'label': 'More'},
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: places.map((place) {
        final isSelected = selectedQuickPlace == place['label'];
        return GestureDetector(
          onTap: () {
            setState(() {
              selectedQuickPlace = isSelected ? null : place['label'] as String;
            });
          },
          child: Container(
            width: (MediaQuery.of(context).size.width - 64) / 3, // 3 columns
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.secondarySurface : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? AppColors.brandPrimary : Colors.grey.shade200,
              ),
            ),
            child: Column(
              children: [
                Icon(
                  place['icon'] as IconData,
                  color: AppColors.brandPrimary,
                  size: 24,
                ),
                const SizedBox(height: 8),
                Text(
                  place['label'] as String,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? AppColors.brandPrimary : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFilterSection({
    required String title,
    required List<String> options,
    required String? selectedValue,
    required Function(String) onSelect,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: options.map((option) {
            final isSelected = selectedValue == option;
            return GestureDetector(
              onTap: () => onSelect(isSelected ? '' : option), // Empty string if deselecting
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.secondarySurface : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? AppColors.brandPrimary : Colors.grey.shade300,
                  ),
                ),
                child: Text(
                  option,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? AppColors.brandPrimary : Colors.black87,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildPriceSlider() {
    return Column(
      children: [
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 4,
            activeTrackColor: AppColors.brandPrimary,
            inactiveTrackColor: AppColors.secondarySurface,
            thumbColor: Colors.white,
            overlayColor: AppColors.brandPrimary.withValues(alpha: 0.2),
            valueIndicatorColor: AppColors.brandPrimary,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10, elevation: 4),
          ),
          child: Slider(
            value: priceRangeValue,
            min: 10,
            max: 50,
            divisions: 8, // Gap of 5 (40 / 5 = 8)
            label: '₹${priceRangeValue.toInt()}', // Show current price
            onChanged: (value) {
              setState(() {
                priceRangeValue = value;
              });
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '₹10',
                style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              Text(
                'Current: ₹${priceRangeValue.toInt()}',
                style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              ),
              const Text(
                '₹50+',
                style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomActions(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
          Expanded(
            child: SizedBox(
              height: 50,
              child: OutlinedButton(
                onPressed: _clearAll,
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.grey.shade300),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Clear All',
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: SizedBox(
              height: 50,
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.brandPrimary, AppColors.brandPrimary],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ElevatedButton(
                  onPressed: () {
                    // Apply filters and go to results screen
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FilteredEvStationsScreen(
                          selectedQuickPlace: selectedQuickPlace,
                          selectedConnectorType: selectedConnectorType,
                          selectedChargingSpeed: selectedChargingSpeed,
                          selectedAvailability: selectedAvailability,
                          priceRangeValue: priceRangeValue,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Apply Filters',
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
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
