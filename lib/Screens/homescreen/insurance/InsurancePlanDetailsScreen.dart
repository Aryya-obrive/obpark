import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'InsuranceAllPlansScreen.dart';
import 'InsuranceCustomerDetailsScreen.dart';

class InsurancePlanDetailsScreen extends StatelessWidget {
  final PlanModel plan;
  final String carNumber;

  const InsurancePlanDetailsScreen({
    super.key,
    required this.plan,
    this.carNumber = '',
  });

  @override
  Widget build(BuildContext context) {
    final inclusionsKey = GlobalKey();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const UtilityAppBar(
              title: 'Plan Details',
              badgeLabel: 'COVERAGE SUMMARY',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration:
                          AppColors.neumorphicDecoration(borderRadius: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: AppColors.flatIconBadgeDecoration(
                                    borderRadius: 10),
                                child: Icon(Icons.shield_outlined,
                                    color: plan.logoColor),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      plan.providerName,
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      plan.planName,
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 13,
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
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.brandContrast,
                                ),
                              ),
                            ],
                          ),
                          const Divider(
                              color: AppColors.frostedDivider, height: 24),
                          _row('IDV', plan.idv),
                          _row('Claim Ratio', plan.claimRatio),
                          _row('Customer Rating',
                              '${plan.rating} (${plan.reviews})'),
                          const SizedBox(height: 12),
                          Pressable(
                            onTap: () => showAnchoredSupportMenu(
                              context: context,
                              anchorKey: inclusionsKey,
                              title: 'Plan Inclusions & Exclusions',
                              body:
                                  'Detailed policy wording for ${plan.providerName} ${plan.planName} is furnished by the insurer upon quote confirmation.',
                              points: const [
                                'Accidental, fire, theft, and natural calamity cover (per plan type).',
                                'Mandatory third-party liability protection.',
                              ],
                            ),
                            child: Container(
                              key: inclusionsKey,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppColors.secondarySurface,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.article_outlined,
                                      size: 16,
                                      color: AppColors.brandContrast),
                                  SizedBox(width: 6),
                                  Text(
                                    'View Policy Inclusions',
                                    style: TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.brandContrast,
                                    ),
                                  ),
                                ],
                              ),
                            ),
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
              child: UtilityPrimaryButton(
                label: 'Select This Plan',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => InsuranceCustomerDetailsScreen(
                        carNumber: carNumber,
                        selectedPlan: plan,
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

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 12.5,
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
