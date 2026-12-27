import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';

class ChallanReceiptScreen extends StatelessWidget {
  final String challanNo;
  final String vehicleNumber;
  final int amountPaid;
  final String paymentDate;

  const ChallanReceiptScreen({
    super.key,
    required this.challanNo,
    required this.vehicleNumber,
    required this.amountPaid,
    required this.paymentDate,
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
                title: 'Challan Receipt',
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
                          'E-Challan Transaction Summary',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const Divider(
                            color: AppColors.frostedDivider, height: 26),
                        _row('Challan No.', challanNo),
                        _row('Vehicle No.', vehicleNumber.toUpperCase()),
                        _row('Amount', '₹$amountPaid'),
                        _row('Date & Time', paymentDate),
                        const SizedBox(height: 18),
                        QrImageView(
                          data:
                              'CHALLAN:$challanNo|VEHICLE:${vehicleNumber.toUpperCase()}|AMT:$amountPaid',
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
