import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';

class PolicyReceiptScreen extends StatelessWidget {
  final String carNumber;
  final String planName;
  final double totalAmount;

  const PolicyReceiptScreen({
    super.key,
    required this.carNumber,
    required this.planName,
    required this.totalAmount,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const UtilityAppBar(
                title: 'Policy Receipt',
                badgeLabel: 'OFFICIAL SUMMARY • OBPARK',
              ),
              const SizedBox(height: 18),
              Expanded(
                child: SingleChildScrollView(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration:
                        AppColors.neumorphicDecoration(borderRadius: 14),
                    child: Column(
                      children: [
                        const Text(
                          'OBPARK',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.6,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Policy Transaction Summary',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const Divider(
                            color: AppColors.frostedDivider, height: 26),
                        _row('Vehicle No.', carNumber.toUpperCase()),
                        _row('Selected Plan', planName),
                        _row('Total Paid', '₹${totalAmount.toStringAsFixed(2)}'),
                        const SizedBox(height: 18),
                        QrImageView(
                          data:
                              'POLICY|VEHICLE:${carNumber.toUpperCase()}|PLAN:$planName|AMT:${totalAmount.toStringAsFixed(2)}',
                          size: 120,
                          backgroundColor: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              UtilityPrimaryButton(
                label: 'Back to Home',
                onPressed: () =>
                    Navigator.of(context).popUntil((route) => route.isFirst),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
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
