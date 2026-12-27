import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'CarServiceDetailScreen.dart';

class FilteredCarServicesScreen extends StatefulWidget {
  final List<Map<String, dynamic>> workshops;
  final String initialSortBy;
  final String initialCategory;
  final bool initialOpenNow;
  final bool initialOffersOnly;
  final String initialQuery;

  const FilteredCarServicesScreen({
    super.key,
    this.workshops = const [],
    this.initialSortBy = 'Recommended',
    this.initialCategory = 'All',
    this.initialOpenNow = false,
    this.initialOffersOnly = false,
    this.initialQuery = '',
  });

  @override
  State<FilteredCarServicesScreen> createState() =>
      _FilteredCarServicesScreenState();
}

class _FilteredCarServicesScreenState extends State<FilteredCarServicesScreen> {
  late bool _openNowSelected;
  late bool _offersOnly;
  late String _sortBy;
  final GlobalKey _sortKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _openNowSelected = widget.initialOpenNow;
    _offersOnly = widget.initialOffersOnly;
    _sortBy = widget.initialSortBy;
  }

  List<Map<String, dynamic>> get _filteredServices {
    var list = widget.workshops.toList();
    if (widget.initialQuery.isNotEmpty) {
      final q = widget.initialQuery.toLowerCase();
      list = list
          .where((s) =>
              (s['title'] ?? '').toString().toLowerCase().contains(q) ||
              (s['location'] ?? '').toString().toLowerCase().contains(q))
          .toList();
    }
    if (widget.initialCategory != 'All') {
      final cat = widget.initialCategory.toLowerCase();
      list = list
          .where((s) => ((s['tags'] as List?) ?? [])
              .any((t) => t.toString().toLowerCase().contains(cat)))
          .toList();
    }
    if (_openNowSelected) {
      list = list
          .where((s) =>
              (s['openStatus'] ?? '').toString().toLowerCase().contains('open'))
          .toList();
    }
    if (_offersOnly) {
      list = list
          .where((s) => (s['discount'] ?? '').toString().trim().isNotEmpty)
          .toList();
    }

    if (_sortBy == 'Rating') {
      list.sort((a, b) =>
          ((b['rating'] as num?)?.toDouble() ?? 0)
              .compareTo((a['rating'] as num?)?.toDouble() ?? 0));
    } else if (_sortBy == 'Price') {
      list.sort((a, b) =>
          ((a['price'] as num?)?.toDouble() ?? 0)
              .compareTo((b['price'] as num?)?.toDouble() ?? 0));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final results = _filteredServices;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const UtilityAppBar(
              title: 'Filtered Workshops',
              supportTitle: 'Results & Sorting',
              supportBody:
                  'Tap Sort to change workshop ordering via the Liquid Glass menu.',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildToggleChip(
                      'Open Now',
                      _openNowSelected,
                      () => setState(() => _openNowSelected = !_openNowSelected),
                    ),
                    const SizedBox(width: 8),
                    _buildToggleChip(
                      'With Offers',
                      _offersOnly,
                      () => setState(() => _offersOnly = !_offersOnly),
                    ),
                    const SizedBox(width: 8),
                    Pressable(
                      onTap: () async {
                        final chosen = await showAnchoredOptionMenu<String>(
                          context: context,
                          anchorKey: _sortKey,
                          title: 'Sort Workshops',
                          selectedValue: _sortBy,
                          options: const [
                            (
                              value: 'Recommended',
                              label: 'Recommended',
                              subtitle: null,
                              icon: Icons.recommend_outlined
                            ),
                            (
                              value: 'Distance',
                              label: 'Distance',
                              subtitle: null,
                              icon: Icons.near_me_outlined
                            ),
                            (
                              value: 'Rating',
                              label: 'Rating',
                              subtitle: null,
                              icon: Icons.star_outline_rounded
                            ),
                            (
                              value: 'Price',
                              label: 'Price',
                              subtitle: null,
                              icon: Icons.currency_rupee_rounded
                            ),
                          ],
                        );
                        if (chosen != null) setState(() => _sortBy = chosen);
                      },
                      child: Container(
                        key: _sortKey,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration:
                            AppColors.neumorphicDecoration(borderRadius: 10),
                        child: Row(
                          children: [
                            Text(
                              'Sort: $_sortBy',
                              style: const TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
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
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: results.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                        child: UtilityEmptyStateCard(
                          icon: Icons.search_off_rounded,
                          title: 'No Matching Workshops',
                          message:
                              'No partner car service centers match your selected filters right now.',
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: results.length,
                      itemBuilder: (_, index) {
                        final data = results[index];
                        return _buildServiceCard(context, data);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleChip(String label, bool active, VoidCallback onTap) {
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: active
            ? AppColors.frostedDecoration(selected: true, borderRadius: 10)
            : AppColors.tactileTileDecoration(borderRadius: 10),
        child: Text(
          label,
          style: const TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildServiceCard(BuildContext context, Map<String, dynamic> data) {
    final title = data['title']?.toString() ?? 'Workshop';
    final location = data['location']?.toString() ?? '';
    final rating = data['rating']?.toString() ?? '';
    final openStatus = data['openStatus']?.toString() ?? '';
    final discount = data['discount']?.toString() ?? '';
    return Pressable(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CarServiceDetailScreen(
              title: title,
              rating: rating,
              openStatus: openStatus,
              discount: discount,
              address: location,
              services: (data['services'] as List?)
                      ?.cast<Map<String, dynamic>>() ??
                  const [],
              about: data['about']?.toString() ?? '',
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
                  if (location.isNotEmpty)
                    Text(
                      location,
                      style: const TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  if (rating.isNotEmpty || openStatus.isNotEmpty)
                    Text(
                      [rating, openStatus].where((e) => e.isNotEmpty).join(' • '),
                      style: const TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
