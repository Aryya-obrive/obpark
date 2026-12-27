import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'InsuranceAllPlansScreen.dart';
import 'InsuranceCustomerDetailsScreen.dart';

class InsuranceCompareSelectedScreen extends StatefulWidget {
  final List<PlanModel> selectedPlans;
  final String carNumber;

  const InsuranceCompareSelectedScreen({
    super.key,
    required this.selectedPlans,
    this.carNumber = '',
  });

  @override
  State<InsuranceCompareSelectedScreen> createState() =>
      _InsuranceCompareSelectedScreenState();
}

class _InsuranceCompareSelectedScreenState
    extends State<InsuranceCompareSelectedScreen> {
  late List<PlanModel> _currentPlans;
  String? _selectedPlan;

  @override
  void initState() {
    super.initState();
    _currentPlans = List.from(widget.selectedPlans);
    if (_currentPlans.isNotEmpty) {
      _selectedPlan = _currentPlans.first.providerName;
    }
  }

  void _removePlan(PlanModel plan) {
    setState(() {
      _currentPlans.remove(plan);
      plan.isSelected = false;
      if (_selectedPlan == plan.providerName && _currentPlans.isNotEmpty) {
        _selectedPlan = _currentPlans.first.providerName;
      }
    });
    if (_currentPlans.length < 2) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const UtilityAppBar(
              title: 'Compare Selected Plans',
              badgeLabel: 'SIDE-BY-SIDE COMPARISON',
            ),
            Expanded(
              child: _currentPlans.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                        child: UtilityEmptyStateCard(
                          icon: Icons.compare_arrows_rounded,
                          title: 'No Plans Selected',
                          message:
                              'Select at least two insurer plans to compare coverage details side by side.',
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: _currentPlans.map((plan) {
                            final isChosen =
                                _selectedPlan == plan.providerName;
                            return Pressable(
                              onTap: () => setState(
                                  () => _selectedPlan = plan.providerName),
                              child: Container(
                                width: 175,
                                margin: const EdgeInsets.only(right: 12),
                                padding: const EdgeInsets.all(14),
                                decoration: isChosen
                                    ? AppColors.frostedDecoration(
                                        selected: true, borderRadius: 12)
                                    : AppColors.neumorphicDecoration(
                                        borderRadius: 12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            plan.providerName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontFamily: 'HelveticaNeue',
                                              fontSize: 14,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () => _removePlan(plan),
                                          child: const Icon(
                                            Icons.close_rounded,
                                            size: 17,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      plan.planName,
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      '₹${plan.price}',
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 17,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.brandContrast,
                                      ),
                                    ),
                                    const Divider(
                                        color: AppColors.frostedDivider,
                                        height: 20),
                                    _metricRow('IDV', plan.idv),
                                    _metricRow('Claim Ratio', plan.claimRatio),
                                    _metricRow('Rating',
                                        '${plan.rating} (${plan.reviews})'),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
            ),
            if (_currentPlans.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: UtilityPrimaryButton(
                  label: 'Proceed with ${_selectedPlan ?? 'Plan'}',
                  onPressed: () {
                    final chosen = _currentPlans.firstWhere(
                      (p) => p.providerName == _selectedPlan,
                      orElse: () => _currentPlans.first,
                    );
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => InsuranceCustomerDetailsScreen(
                          carNumber: widget.carNumber,
                          selectedPlan: chosen,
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

  Widget _metricRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
