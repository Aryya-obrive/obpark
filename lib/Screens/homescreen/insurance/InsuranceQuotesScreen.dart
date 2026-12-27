import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'InsuranceAllPlansScreen.dart';
import 'InsuranceCustomerDetailsScreen.dart';

class InsuranceQuotesScreen extends StatefulWidget {
  final String carNumber;
  final String policyType;
  final List<PlanModel> plans;

  const InsuranceQuotesScreen({
    super.key,
    this.carNumber = '',
    this.policyType = 'Comprehensive Policy',
    this.plans = const [],
  });

  @override
  State<InsuranceQuotesScreen> createState() => _InsuranceQuotesScreenState();
}

class _InsuranceQuotesScreenState extends State<InsuranceQuotesScreen> {
  String _tenure = '1 Year';
  String? _selectedProvider;
  final GlobalKey _tenureKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (widget.plans.isNotEmpty) {
      _selectedProvider = widget.plans.first.providerName;
    }
  }

  @override
  Widget build(BuildContext context) {
    final plans = widget.plans;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const UtilityAppBar(
              title: 'Compare Quotes',
              badgeLabel: 'STEP 4 OF 6 • INSURER QUOTES',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Row(
                children: [
                  Pressable(
                    onTap: () async {
                      final chosen = await showAnchoredOptionMenu<String>(
                        context: context,
                        anchorKey: _tenureKey,
                        title: 'Policy Tenure',
                        selectedValue: _tenure,
                        options: const [
                          (
                            value: '1 Year',
                            label: '1 Year',
                            subtitle: 'Annual renewal plan',
                            icon: Icons.calendar_today_outlined
                          ),
                          (
                            value: '3 Years',
                            label: '3 Years',
                            subtitle: 'Long-term multi-year protection',
                            icon: Icons.calendar_month_outlined
                          ),
                        ],
                      );
                      if (chosen != null) setState(() => _tenure = chosen);
                    },
                    child: Container(
                      key: _tenureKey,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 9),
                      decoration:
                          AppColors.neumorphicDecoration(borderRadius: 10),
                      child: Row(
                        children: [
                          Text(
                            'Tenure: $_tenure',
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.keyboard_arrow_down_rounded,
                              size: 16, color: AppColors.brandContrast),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  Pressable(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => InsuranceAllPlansScreen(
                            plans: plans,
                            carNumber: widget.carNumber,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 9),
                      decoration:
                          AppColors.tactileTileDecoration(borderRadius: 10),
                      child: const Text(
                        'All Plans',
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brandContrast,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: plans.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: UtilityEmptyStateCard(
                          icon: Icons.request_quote_outlined,
                          title: 'No Live Insurer Quotes Available',
                          message:
                              'Real-time quotes for ${widget.carNumber.isNotEmpty ? widget.carNumber : 'your vehicle'} will appear once insurer partner APIs are connected.',
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: plans.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, index) {
                        final plan = plans[index];
                        final selected =
                            _selectedProvider == plan.providerName;
                        return Pressable(
                          onTap: () => setState(
                              () => _selectedProvider = plan.providerName),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: selected
                                ? AppColors.frostedDecoration(
                                    selected: true, borderRadius: 12)
                                : AppColors.neumorphicDecoration(
                                    borderRadius: 12),
                            child: Row(
                              children: [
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
                                    fontSize: 16,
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
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: UtilityPrimaryButton(
                label: 'Continue to Proposer Details',
                onPressed: () {
                  final selected = plans.isEmpty
                      ? null
                      : plans.firstWhere(
                          (p) => p.providerName == _selectedProvider,
                          orElse: () => plans.first,
                        );
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => InsuranceCustomerDetailsScreen(
                        carNumber: widget.carNumber,
                        selectedPlan: selected,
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
