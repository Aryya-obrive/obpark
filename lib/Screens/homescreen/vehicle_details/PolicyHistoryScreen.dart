import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/providers/vehicle_provider.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import '../challan/ChallanInfo.dart';
import 'PlanSelectionScreen.dart';

class PolicyHistoryScreen extends ConsumerWidget {
  final String carNumber;

  const PolicyHistoryScreen({
    super.key,
    this.carNumber = '',
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rc = ref.watch(vehicleProvider).rcDetails;
    final policyNo = rc?.insurancePolicyNumber.trim() ?? '';
    final insurer = rc?.insuranceCompany.trim() ?? '';
    final validTill = rc?.insuranceValidTill.trim() ?? '';
    final isInsured = rc?.isInsured ?? false;
    final plate = rc?.rcNumber.isNotEmpty == true ? rc!.rcNumber : carNumber;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            UtilityAppBar(
              title: 'Policy History',
              badgeLabel: plate.isEmpty ? null : plate.toUpperCase(),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                child: policyNo.isEmpty && insurer.isEmpty && validTill.isEmpty
                    ? Center(
                        child: UtilityEmptyStateCard(
                          icon: Icons.history_edu_outlined,
                          title: 'No Recorded Policy Found',
                          message:
                              'Look up a vehicle registration first or no insurer policy details were returned in the RC record.',
                          actionLabel: 'Explore Coverage Plans',
                          onAction: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PlanSelectionScreen(
                                  carNumber: plate,
                                ),
                              ),
                            );
                          },
                        ),
                      )
                    : SingleChildScrollView(
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(18),
                              decoration: AppColors.neumorphicDecoration(
                                  borderRadius: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 5),
                                        decoration: BoxDecoration(
                                          color: (isInsured
                                                  ? AppColors.success
                                                  : AppColors.error)
                                              .withValues(alpha: 0.14),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          isInsured ? 'ACTIVE' : 'EXPIRED',
                                          style: TextStyle(
                                            fontFamily: 'HelveticaNeue',
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                            color: isInsured
                                                ? AppColors.success
                                                : AppColors.error,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        validTill.isNotEmpty
                                            ? 'Valid till ${formatDate(validTill).isNotEmpty ? formatDate(validTill) : validTill}'
                                            : 'Validity unavailable',
                                        style: const TextStyle(
                                          fontFamily: 'HelveticaNeue',
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    insurer.isNotEmpty
                                        ? insurer
                                        : 'Recorded Insurer',
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Policy No.: ${policyNo.isNotEmpty ? policyNo : '—'}',
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (!isInsured) ...[
                              const SizedBox(height: 16),
                              UtilityPrimaryButton(
                                label: 'View Renewal Plans',
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => PlanSelectionScreen(
                                        carNumber: plate,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ],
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
