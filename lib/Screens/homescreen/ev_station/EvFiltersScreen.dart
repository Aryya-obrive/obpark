import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/models/EvStationModel.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'FilteredEvStationsScreen.dart';

class EvFiltersScreen extends StatefulWidget {
  final List<EvStationModel> initialStations;
  final LatLng? centerLocation;

  const EvFiltersScreen({
    super.key,
    this.initialStations = const [],
    this.centerLocation,
  });

  @override
  State<EvFiltersScreen> createState() => _EvFiltersScreenState();
}

class _EvFiltersScreenState extends State<EvFiltersScreen> {
  final TextEditingController _queryController = TextEditingController();
  String? selectedQuickPlace;
  String? selectedConnectorType;
  String? selectedChargingSpeed;
  bool onlyOpenNow = false;

  final GlobalKey _connectorKey = GlobalKey();
  final GlobalKey _speedKey = GlobalKey();

  static const List<({String name, IconData icon})> _quickPlaces = [
    (name: 'Malls', icon: Icons.local_mall_outlined),
    (name: 'Commercial', icon: Icons.business_outlined),
    (name: 'Airports', icon: Icons.flight_takeoff_rounded),
    (name: 'Hospitals', icon: Icons.local_hospital_outlined),
    (name: 'Hotels', icon: Icons.hotel_outlined),
    (name: 'Highways', icon: Icons.add_road_rounded),
  ];

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  void _clearAll() {
    setState(() {
      _queryController.clear();
      selectedQuickPlace = null;
      selectedConnectorType = null;
      selectedChargingSpeed = null;
      onlyOpenNow = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const UtilityAppBar(
              title: 'Filter EV Stations',
              badgeLabel: 'REAL-TIME FILTERS',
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
                            size: 20,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _queryController,
                              decoration: const InputDecoration(
                                hintText: 'Filter by area, hub, or station...',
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
                      'Quick Places',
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
                        crossAxisCount: 3,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 1.25,
                      ),
                      itemCount: _quickPlaces.length,
                      itemBuilder: (_, index) {
                        final p = _quickPlaces[index];
                        final selected = selectedQuickPlace == p.name;
                        return Pressable(
                          onTap: () => setState(() {
                            selectedQuickPlace =
                                selected ? null : p.name;
                          }),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: selected
                                ? AppColors.frostedDecoration(
                                    selected: true, borderRadius: 10)
                                : AppColors.tactileTileDecoration(
                                    borderRadius: 10),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(p.icon,
                                    size: 22, color: AppColors.brandContrast),
                                const SizedBox(height: 6),
                                Text(
                                  p.name,
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 11.5,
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
                    const SizedBox(height: 22),
                    const Text(
                      'Charger Specifications',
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
                          _glassDropdownRow(
                            keyRef: _connectorKey,
                            title: 'Connector Type',
                            value: selectedConnectorType ?? 'Any',
                            options: const [
                              'Any',
                              'CCS 2',
                              'Type 2',
                              'CHAdeMO',
                              'Tesla',
                            ],
                            onPicked: (v) => setState(
                              () => selectedConnectorType =
                                  v == 'Any' ? null : v,
                            ),
                          ),
                          const Divider(color: AppColors.frostedDivider),
                          _glassDropdownRow(
                            keyRef: _speedKey,
                            title: 'Charging Speed',
                            value: selectedChargingSpeed ?? 'Any',
                            options: const [
                              'Any',
                              'AC (3-22 kW)',
                              'DC Fast (23-99 kW)',
                              'Ultra Fast (100+ kW)',
                            ],
                            onPicked: (v) => setState(
                              () => selectedChargingSpeed =
                                  v == 'Any' ? null : v,
                            ),
                          ),
                          const Divider(color: AppColors.frostedDivider),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Open Now Only',
                                style: TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Switch.adaptive(
                                value: onlyOpenNow,
                                onChanged: (v) =>
                                    setState(() => onlyOpenNow = v),
                                activeThumbColor: AppColors.brandContrast,
                                activeTrackColor: AppColors.brandPrimary,
                              ),
                            ],
                          ),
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
                      onTap: _clearAll,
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
                            builder: (_) => FilteredEvStationsScreen(
                              initialStations: widget.initialStations,
                              centerLocation: widget.centerLocation,
                              selectedQuickPlace: selectedQuickPlace,
                              selectedConnectorType: selectedConnectorType,
                              selectedChargingSpeed: selectedChargingSpeed,
                              selectedAvailability:
                                  onlyOpenNow ? 'Available Now' : null,
                              searchKeyword: _queryController.text.trim(),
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

  Widget _glassDropdownRow({
    required GlobalKey keyRef,
    required String title,
    required String value,
    required List<String> options,
    required ValueChanged<String> onPicked,
  }) {
    return Pressable(
      onTap: () async {
        final chosen = await showAnchoredOptionMenu<String>(
          context: context,
          anchorKey: keyRef,
          title: title,
          selectedValue: value,
          options: options
              .map((o) => (value: o, label: o, subtitle: null, icon: null))
              .toList(),
        );
        if (chosen != null) onPicked(chosen);
      },
      child: Padding(
        key: keyRef,
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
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
