import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/liquid_glass_bottom_sheet.dart';

/// Shared vehicle maker → models catalog used by Profile & Book Mechanic flows.
const Map<String, List<String>> kObparkBrandCarModels = {
  'Maruti Suzuki': ['Swift', 'Baleno', 'Brezza', 'Fronx', 'Grand Vitara'],
  'Tata Motors': ['Punch', 'Nexon', 'Altroz', 'Harrier', 'Safari'],
  'Mahindra': ['Thar', 'Scorpio-N', 'XUV700', 'XUV 3XO', 'Bolero'],
  'Hyundai': ['Creta', 'Venue', 'i20', 'Verna', 'Alcazar'],
  'Kia': ['Seltos', 'Sonet', 'Carens', 'Carnival', 'EV6'],
  'Toyota': [
    'Innova Crysta',
    'Innova HyCross',
    'Fortuner',
    'Glanza',
    'Urban Cruiser Hyryder',
  ],
  'Honda': ['City', 'Amaze', 'Elevate', 'City e:HEV', 'WR-V'],
  'Renault': ['Kwid', 'Triber', 'Kiger', 'Duster', 'Arkana'],
  'Nissan': ['Magnite', 'X-Trail', 'Kicks', 'Terrano', 'Sunny'],
  'Volkswagen': ['Virtus', 'Taigun', 'Tiguan', 'Polo', 'Vento'],
  'Skoda': ['Slavia', 'Kushaq', 'Kodiaq', 'Superb', 'Octavia'],
  'MG Motor': ['Hector', 'Astor', 'Gloster', 'Comet EV', 'ZS EV'],
};

const List<String> kObparkFuelTypes = [
  'Petrol',
  'Diesel',
  'Electric (EV)',
  'CNG',
  'Hybrid',
];

/// Anchored, non-transparent Claymorphic picker blooming from [anchorKey]
/// with smooth search filtering and OBPARK highlight styling.
void showVehicleOptionPicker({
  required BuildContext context,
  required GlobalKey anchorKey,
  required String title,
  required List<String> items,
  required String currentValue,
  required ValueChanged<String> onSelected,
  bool showSearch = true,
  double maxHeight = 360,
}) {
  String query = '';
  showAnchoredGlassMenu<void>(
    context: context,
    anchorKey: anchorKey,
    maxHeight: maxHeight,
    horizontalInset: 20,
    useBlur: false,
    surfaceDecoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFE3E9E7), width: 1.1),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF1A2521).withValues(alpha: 0.14),
          blurRadius: 24,
          offset: const Offset(0, 12),
        ),
        BoxShadow(
          color: Colors.white.withValues(alpha: 0.9),
          blurRadius: 6,
          offset: const Offset(-2, -2),
        ),
      ],
    ),
    builder: (menuCtx) {
      return StatefulBuilder(
        builder: (context, setMenuState) {
          final filtered = query.trim().isEmpty
              ? items
              : items
                  .where(
                    (e) => e.toLowerCase().contains(query.trim().toLowerCase()),
                  )
                  .toList();

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(menuCtx),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: AppColors.brandContrast,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (showSearch)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                  child: Container(
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE3E9E7)),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 10),
                        const Icon(
                          Icons.search_rounded,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: TextField(
                            onChanged: (v) => setMenuState(() => query = v),
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 13,
                              color: AppColors.textPrimary,
                            ),
                            decoration: const InputDecoration(
                              hintText: 'Search...',
                              hintStyle: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              filled: false,
                              isCollapsed: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const Divider(height: 1, color: Color(0xFFEAEFEE)),
              Expanded(
                child: filtered.isEmpty
                    ? const Center(
                        child: Text(
                          'No matches found',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 4),
                        itemBuilder: (_, index) {
                          final item = filtered[index];
                          final isSelected = currentValue == item;
                          return InkWell(
                            onTap: () {
                              onSelected(item);
                              Navigator.pop(menuCtx);
                            },
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 11,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.brandPrimary
                                        .withValues(alpha: 0.20)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                                border: isSelected
                                    ? Border.all(
                                        color: AppColors.brandPrimary,
                                        width: 1,
                                      )
                                    : null,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item,
                                      style: TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 13.5,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: isSelected
                                            ? AppColors.brandContrast
                                            : AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  if (isSelected)
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      color: AppColors.brandContrast,
                                      size: 18,
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      );
    },
  );
}
