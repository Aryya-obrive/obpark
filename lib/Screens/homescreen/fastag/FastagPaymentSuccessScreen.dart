import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';

class FastagPaymentSuccessScreen extends StatelessWidget {
  final double amount;
  final String vehicleNo;

  const FastagPaymentSuccessScreen({
    super.key,
    this.amount = 0,
    this.vehicleNo = '',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const UtilityAppBar(title: 'Recharge Status'),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: AppColors.neumorphicDecoration(borderRadius: 14),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: AppColors.flatIconBadgeDecoration(
                            isCircle: true,
                            color: AppColors.brandPrimary.withValues(alpha: 0.22),
                            borderColor: AppColors.brandPrimary,
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            color: AppColors.brandContrast,
                            size: 38,
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Recharge Successful',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          amount > 0
                              ? '₹${amount.toStringAsFixed(0)} recharge submitted${vehicleNo.isNotEmpty ? ' for $vehicleNo' : ''}.'
                              : 'Your FASTag wallet recharge has been submitted.',
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              child: UtilityPrimaryButton(
                label: 'Back to FASTag',
                onPressed: () => Navigator.pop(context, true),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
