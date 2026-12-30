import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'ChallanHistoryScreen.dart';
import 'ChallanReceiptScreen.dart';

class ChallanSuccessScreen extends StatelessWidget {
  final String challanNo;
  final String vehicleNumber;
  final int amountPaid;

  const ChallanSuccessScreen({
    super.key,
    required this.challanNo,
    required this.vehicleNumber,
    required this.amountPaid,
  });

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    final day = date.day.toString().padLeft(2, '0');
    final month = months[date.month - 1];
    final ampm = date.hour >= 12 ? 'PM' : 'AM';
    var hour = date.hour % 12;
    if (hour == 0) hour = 12;
    final min = date.minute.toString().padLeft(2, '0');
    return '$day $month ${date.year}, $hour:$min $ampm';
  }

  @override
  Widget build(BuildContext context) {
    final paymentDate = _formatDate(DateTime.now());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const UtilityAppBar(
                title: 'E-Challan',
                badgeLabel: 'E-CHALLAN • PAYMENT STATUS',
              ),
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
                        Icons.check_circle_rounded,
                        color: AppColors.success,
                        size: 46,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Payment Submitted',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _row('Challan No.', challanNo),
                    _row('Vehicle No.', vehicleNumber.toUpperCase()),
                    _row('Amount', '₹$amountPaid'),
                    _row('Date', paymentDate),
                  ],
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: Pressable(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChallanHistoryScreen(
                              vehicleNumber: vehicleNumber,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        height: 52,
                        decoration:
                            AppColors.neumorphicDecoration(borderRadius: 10),
                        alignment: Alignment.center,
                        child: const Text(
                          'History',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: UtilityPrimaryButton(
                      label: 'View Receipt',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChallanReceiptScreen(
                              challanNo: challanNo,
                              vehicleNumber: vehicleNumber,
                              amountPaid: amountPaid,
                              paymentDate: paymentDate,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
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
