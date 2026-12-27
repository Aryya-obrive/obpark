import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'FilteredCarServicesScreen.dart';

class CarServicesFilterScreen extends StatefulWidget {
  final List<Map<String, dynamic>> workshops;

  const CarServicesFilterScreen({
    super.key,
    this.workshops = const [],
  });

  @override
  State<CarServicesFilterScreen> createState() =>
      _CarServicesFilterScreenState();
}

class _CarServicesFilterScreenState extends State<CarServicesFilterScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _openNow = false;
  bool _offers = false;
  String _selectedCategory = 'All';
  String _distance = 'Within 5 km';
  String _ratings = '4.0+';
  String _sortBy = 'Recommended';

  final GlobalKey _distanceKey = GlobalKey();
  final GlobalKey _ratingKey = GlobalKey();
  final GlobalKey _sortKey = GlobalKey();

  static const List<({String name, IconData icon})> _quickFilters = [
    (name: 'All', icon: Icons.grid_view_rounded),
    (name: 'Car Wash', icon: Icons.local_car_wash_outlined),
    (name: 'Service', icon: Icons.build_outlined),
    (name: 'Repair', icon: Icons.handyman_outlined),
    (name: 'AC Service', icon: Icons.ac_unit_rounded),
    (name: 'Tyres', icon: Icons.tire_repair_outlined),
    (name: 'Battery', icon: Icons.battery_charging_full_rounded),
    (name: 'Detailing', icon: Icons.cleaning_services_outlined),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const UtilityAppBar(
              title: 'Search & Filters',
              supportTitle: 'Filter Workshops',
              supportBody:
                  'Choose service category, distance radius, and sort preference to narrow workshop results.',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration:
                          AppColors.neumorphicDecoration(borderRadius: 10),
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
                              decoration: const InputDecoration(
                                hintText: 'Search service or keyword...',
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
                    const SizedBox(height: 22),
                    const Text(
                      'Service Category',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 0.92,
                      ),
                      itemCount: _quickFilters.length,
                      itemBuilder: (_, index) {
                        final f = _quickFilters[index];
                        final selected = _selectedCategory == f.name;
                        return Pressable(
                          onTap: () =>
                              setState(() => _selectedCategory = f.name),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: selected
                                ? AppColors.frostedDecoration(
                                    selected: true, borderRadius: 10)
                                : AppColors.tactileTileDecoration(
                                    borderRadius: 10),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(f.icon,
                                    size: 20, color: AppColors.brandContrast),
                                const SizedBox(height: 6),
                                Text(
                                  f.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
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
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Refinements',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration:
                          AppColors.neumorphicDecoration(borderRadius: 12),
                      child: Column(
                        children: [
                          _buildSwitchRow('Open Now', _openNow,
                              (v) => setState(() => _openNow = v)),
                          const Divider(color: AppColors.frostedDivider),
                          _buildGlassSelectRow(
                            keyRef: _distanceKey,
                            label: 'Distance',
                            value: _distance,
                            options: const [
                              'Within 2 km',
                              'Within 5 km',
                              'Within 10 km',
                              'Within 25 km',
                            ],
                            onSelected: (v) => setState(() => _distance = v),
                          ),
                          const Divider(color: AppColors.frostedDivider),
                          _buildGlassSelectRow(
                            keyRef: _ratingKey,
                            label: 'Minimum Rating',
                            value: _ratings,
                            options: const ['Any', '3.5+', '4.0+', '4.5+'],
                            onSelected: (v) => setState(() => _ratings = v),
                          ),
                          const Divider(color: AppColors.frostedDivider),
                          _buildGlassSelectRow(
                            keyRef: _sortKey,
                            label: 'Sort By',
                            value: _sortBy,
                            options: const [
                              'Recommended',
                              'Distance',
                              'Rating',
                              'Price',
                            ],
                            onSelected: (v) => setState(() => _sortBy = v),
                          ),
                          const Divider(color: AppColors.frostedDivider),
                          _buildSwitchRow('Offers Only', _offers,
                              (v) => setState(() => _offers = v)),
                        ],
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
                      onTap: () => setState(() {
                        _searchController.clear();
                        _openNow = false;
                        _offers = false;
                        _selectedCategory = 'All';
                        _distance = 'Within 5 km';
                        _ratings = '4.0+';
                        _sortBy = 'Recommended';
                      }),
                      child: Container(
                        height: 50,
                        decoration:
                            AppColors.neumorphicDecoration(borderRadius: 10),
                        alignment: Alignment.center,
                        child: const Text(
                          'Reset',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: UtilityPrimaryButton(
                      label: 'Apply Filters',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => FilteredCarServicesScreen(
                              workshops: widget.workshops,
                              initialSortBy: _sortBy,
                              initialCategory: _selectedCategory,
                              initialOpenNow: _openNow,
                              initialOffersOnly: _offers,
                              initialQuery: _searchController.text.trim(),
                            ),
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

  Widget _buildSwitchRow(
      String title, bool value, ValueChanged<bool> onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        Switch.adaptive(
          value: value,
          onChanged: onChanged,
          activeThumbColor: AppColors.brandContrast,
          activeTrackColor: AppColors.brandPrimary,
        ),
      ],
    );
  }

  Widget _buildGlassSelectRow({
    required GlobalKey keyRef,
    required String label,
    required String value,
    required List<String> options,
    required ValueChanged<String> onSelected,
  }) {
    return Pressable(
      onTap: () async {
        final chosen = await showAnchoredOptionMenu<String>(
          context: context,
          anchorKey: keyRef,
          title: label,
          selectedValue: value,
          options: options
              .map((o) => (value: o, label: o, subtitle: null, icon: null))
              .toList(),
        );
        if (chosen != null) onSelected(chosen);
      },
      child: Padding(
        key: keyRef,
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.secondarySurface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandContrast,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 16,
                    color: AppColors.brandContrast,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
