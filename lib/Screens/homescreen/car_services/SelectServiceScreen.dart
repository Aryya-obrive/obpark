import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'CarServiceBookingDetailsScreen.dart';

class SelectServiceScreen extends StatefulWidget {
  final String title;
  final List<Map<String, dynamic>> services;

  const SelectServiceScreen({
    super.key,
    required this.title,
    this.services = const [],
  });

  @override
  State<SelectServiceScreen> createState() => _SelectServiceScreenState();
}

class _SelectServiceScreenState extends State<SelectServiceScreen> {
  int _selectedCategoryIndex = 0;
  late List<Map<String, dynamic>> _services;

  final List<String> _categories = const [
    'All',
    'Service',
    'Repair',
    'AC',
    'Detailing',
  ];

  @override
  void initState() {
    super.initState();
    _services = widget.services
        .map((e) => {
              ...e,
              'isSelected': e['isSelected'] ?? false,
            })
        .toList();
  }

  List<Map<String, dynamic>> get _visibleServices {
    if (_selectedCategoryIndex == 0) return _services;
    final cat = _categories[_selectedCategoryIndex].toLowerCase();
    return _services
        .where((s) =>
            (s['category'] ?? s['title'] ?? '')
                .toString()
                .toLowerCase()
                .contains(cat))
        .toList();
  }

  List<Map<String, dynamic>> get _selectedServices =>
      _services.where((s) => s['isSelected'] == true).toList();

  @override
  Widget build(BuildContext context) {
    final visible = _visibleServices;
    final selected = _selectedServices;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            UtilityAppBar(
              title: 'Select Service',
              badgeLabel: widget.title.toUpperCase(),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 40,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, index) {
                  final active = _selectedCategoryIndex == index;
                  return Pressable(
                    onTap: () =>
                        setState(() => _selectedCategoryIndex = index),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: active
                          ? AppColors.frostedDecoration(
                              selected: true, borderRadius: 10)
                          : AppColors.tactileTileDecoration(borderRadius: 10),
                      child: Text(
                        _categories[index],
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: visible.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                        child: UtilityEmptyStateCard(
                          icon: Icons.miscellaneous_services_outlined,
                          title: 'No Services Available',
                          message:
                              'No selectable service packages are listed for this category yet.',
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: visible.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, index) {
                        final item = visible[index];
                        final isSelected = item['isSelected'] == true;
                        return Pressable(
                          onTap: () {
                            setState(() {
                              item['isSelected'] = !isSelected;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: isSelected
                                ? AppColors.frostedDecoration(
                                    selected: true, borderRadius: 12)
                                : AppColors.neumorphicDecoration(
                                    borderRadius: 12),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: AppColors.claymorphicDecoration(
                                      borderRadius: 10),
                                  child: Icon(
                                    (item['icon'] as IconData?) ??
                                        Icons.build_outlined,
                                    color: AppColors.brandContrast,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item['title']?.toString() ?? 'Service',
                                        style: const TextStyle(
                                          fontFamily: 'HelveticaNeue',
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      if ((item['subtitle'] ?? '')
                                          .toString()
                                          .isNotEmpty)
                                        Text(
                                          item['subtitle'].toString(),
                                          style: const TextStyle(
                                            fontFamily: 'HelveticaNeue',
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      item['price']?.toString() ?? '—',
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.brandContrast,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Icon(
                                      isSelected
                                          ? Icons.check_circle_rounded
                                          : Icons.radio_button_unchecked_rounded,
                                      size: 20,
                                      color: isSelected
                                          ? AppColors.brandContrast
                                          : AppColors.textSecondary,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: UtilityPrimaryButton(
                label: selected.isEmpty
                    ? 'Continue'
                    : 'Continue (${selected.length} selected)',
                enabled: selected.isNotEmpty,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CarServiceBookingDetailsScreen(
                        shopTitle: widget.title,
                        selectedServices: selected,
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
