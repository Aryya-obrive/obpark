import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';

class InsuranceSuccessScreen extends StatelessWidget {
  final String providerName;
  final String policyNumber;
  final String vehicleNumber;
  final String name;

  const InsuranceSuccessScreen({
    super.key,
    this.providerName = '',
    this.policyNumber = '',
    this.vehicleNumber = '',
    this.name = '',
  });

  String _orDash(String v) => v.trim().isEmpty ? '—' : v.trim();

  @override
  Widget build(BuildContext context) {
    final detailsKey = GlobalKey();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: AppColors.neumorphicDecoration(borderRadius: 14),
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: AppColors.flatIconBadgeDecoration(isCircle: true),
                      child: const Icon(
                        Icons.verified_rounded,
                        color: AppColors.success,
                        size: 44,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Policy Request Submitted',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _row('Insurer', _orDash(providerName)),
                    _row('Policyholder', _orDash(name)),
                    _row('Vehicle No.', _orDash(vehicleNumber)),
                    _row('Policy No.', _orDash(policyNumber)),
                    if (policyNumber.trim().isNotEmpty) ...[
                      const SizedBox(height: 16),
                      QrImageView(
                        data: policyNumber,
                        size: 110,
                        backgroundColor: Colors.white,
                      ),
                    ],
                    const SizedBox(height: 12),
                    Pressable(
                      onTap: () => showAnchoredSupportMenu(
                        context: context,
                        anchorKey: detailsKey,
                        title: 'Policy Issuance Info',
                        body:
                            'Your policy summary and verification reference are recorded under your vehicle profile.',
                      ),
                      child: Container(
                        key: detailsKey,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: AppColors.secondarySurface,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'View Issuance Details',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brandContrast,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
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
