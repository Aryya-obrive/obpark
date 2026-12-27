import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'InsuranceCompareSelectedScreen.dart';
import 'InsurancePlanDetailsScreen.dart';

class PlanModel {
  final String providerName;
  final String planName;
  final String rating;
  final String reviews;
  final String price;
  final int priceValue;
  final Color logoColor;
  bool isSelected;
  final bool isPopular;
  final bool isHighCoverage;
  final String idv;
  final String claimRatio;

  PlanModel({
    required this.providerName,
    required this.planName,
    required this.rating,
    required this.reviews,
    required this.price,
    required this.priceValue,
    required this.logoColor,
    this.isSelected = false,
    this.isPopular = false,
    this.isHighCoverage = false,
    this.idv = '—',
    this.claimRatio = '—',
  });
}

class InsuranceAllPlansScreen extends StatefulWidget {
  final List<PlanModel> plans;
  final String carNumber;

  const InsuranceAllPlansScreen({
    super.key,
    this.plans = const [],
    this.carNumber = '',
  });

  @override
  State<InsuranceAllPlansScreen> createState() =>
      _InsuranceAllPlansScreenState();
}

class _InsuranceAllPlansScreenState extends State<InsuranceAllPlansScreen> {
  String _selectedFilter = 'All';
  late List<PlanModel> _plans;
  final GlobalKey _filterKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _plans = List<PlanModel>.from(widget.plans);
  }

  List<PlanModel> get _filteredPlans {
    final list = List<PlanModel>.from(_plans);
    if (_selectedFilter == 'Popular') {
      return list.where((p) => p.isPopular).toList();
    }
    if (_selectedFilter == 'High Coverage') {
      return list.where((p) => p.isHighCoverage).toList();
    }
    if (_selectedFilter == 'Low Price') {
      list.sort((a, b) => a.priceValue.compareTo(b.priceValue));
    }
    return list;
  }

  int get _selectedCount => _plans.where((p) => p.isSelected).length;

  @override
  Widget build(BuildContext context) {
    final visible = _filteredPlans;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            UtilityAppBar(
              title: 'All Insurance Plans',
              trailingWidget: Pressable(
                onTap: () async {
                  final chosen = await showAnchoredOptionMenu<String>(
                    context: context,
                    anchorKey: _filterKey,
                    title: 'Filter Plans',
                    selectedValue: _selectedFilter,
                    options: const [
                      (value: 'All', label: 'All Plans', subtitle: null, icon: Icons.grid_view_rounded),
                      (value: 'Popular', label: 'Popular', subtitle: null, icon: Icons.star_outline_rounded),
                      (value: 'Low Price', label: 'Lowest Price', subtitle: null, icon: Icons.currency_rupee_rounded),
                      (value: 'High Coverage', label: 'High Coverage', subtitle: null, icon: Icons.shield_outlined),
                    ],
                  );
                  if (chosen != null) setState(() => _selectedFilter = chosen);
                },
                child: Container(
                  key: _filterKey,
                  width: 40,
                  height: 40,
                  decoration: AppColors.neumorphicDecoration(isCircle: true),
                  child: const Icon(
                    Icons.tune_rounded,
                    size: 19,
                    color: AppColors.brandContrast,
                  ),
                ),
              ),
            ),
            Expanded(
              child: visible.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                        child: UtilityEmptyStateCard(
                          icon: Icons.policy_outlined,
                          title: 'No Insurance Plans Available',
                          message:
                              'Live plans from partner insurers will appear here once quote integration is enabled.',
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: visible.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, index) {
                        final plan = visible[index];
                        return Pressable(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => InsurancePlanDetailsScreen(
                                  plan: plan,
                                  carNumber: widget.carNumber,
                                ),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: plan.isSelected
                                ? AppColors.frostedDecoration(
                                    selected: true, borderRadius: 12)
                                : AppColors.neumorphicDecoration(
                                    borderRadius: 12),
                            child: Row(
                              children: [
                                Checkbox(
                                  value: plan.isSelected,
                                  activeColor: AppColors.brandContrast,
                                  onChanged: (v) => setState(
                                      () => plan.isSelected = v ?? false),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        plan.providerName,
                                        style: const TextStyle(
                                          fontFamily: 'HelveticaNeue',
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        plan.planName,
                                        style: const TextStyle(
                                          fontFamily: 'HelveticaNeue',
                                          fontSize: 12.5,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '₹${plan.price}',
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.brandContrast,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            if (_plans.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: UtilityPrimaryButton(
                  label: 'Compare Selected ($_selectedCount)',
                  enabled: _selectedCount >= 2,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => InsuranceCompareSelectedScreen(
                          selectedPlans:
                              _plans.where((p) => p.isSelected).toList(),
                          carNumber: widget.carNumber,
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
