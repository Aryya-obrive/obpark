import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'ChallanSuccessScreen.dart';

class ChallanPaymentScreen extends StatefulWidget {
  final int challanAmount;
  final String vehicleNumber;
  final String challanNo;

  const ChallanPaymentScreen({
    super.key,
    required this.challanAmount,
    required this.vehicleNumber,
    required this.challanNo,
  });

  @override
  State<ChallanPaymentScreen> createState() => _ChallanPaymentScreenState();
}

class _ChallanPaymentScreenState extends State<ChallanPaymentScreen> {
  String _selectedPaymentMethod = 'UPI';
  final GlobalKey _breakdownKey = GlobalKey();

  static const List<({String id, String subtitle, IconData icon})> _methods = [
    (id: 'UPI', subtitle: 'GPay, PhonePe, Paytm, BHIM', icon: Icons.qr_code_scanner_rounded),
    (id: 'Card', subtitle: 'Credit / Debit Card', icon: Icons.credit_card_rounded),
    (id: 'Net Banking', subtitle: 'All major Indian banks', icon: Icons.account_balance_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final totalAmount = widget.challanAmount;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const UtilityAppBar(
              title: 'Challan Payment',
              badgeLabel: 'E-CHALLAN CHECKOUT',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Pressable(
                      onTap: () => showAnchoredSupportMenu(
                        context: context,
                        anchorKey: _breakdownKey,
                        title: 'Challan Summary',
                        body: 'Vehicle: ${widget.vehicleNumber.toUpperCase()}',
                        points: [
                          'Challan No.: ${widget.challanNo}',
                          'Challan Fine: ₹${widget.challanAmount}',
                        ],
                      ),
                      child: Container(
                        key: _breakdownKey,
                        padding: const EdgeInsets.all(18),
                        decoration:
                            AppColors.neumorphicDecoration(borderRadius: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Challan ${widget.challanNo}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  const Text(
                                    'Tap to view breakdown',
                                    style: TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.brandContrast,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '₹$totalAmount',
                              style: const TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Select Payment Method',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._methods.map((m) {
                      final selected = _selectedPaymentMethod == m.id;
                      return Pressable(
                        onTap: () =>
                            setState(() => _selectedPaymentMethod = m.id),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: selected
                              ? AppColors.frostedDecoration(
                                  selected: true, borderRadius: 12)
                              : AppColors.neumorphicDecoration(
                                  borderRadius: 12),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: AppColors.flatIconBadgeDecoration(
                                    borderRadius: 10),
                                child: Icon(m.icon,
                                    color: AppColors.brandContrast, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      m.id,
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      m.subtitle,
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 11.5,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                selected
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                color: selected
                                    ? AppColors.brandContrast
                                    : AppColors.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: UtilityPrimaryButton(
                label: 'Confirm Payment (₹$totalAmount)',
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChallanSuccessScreen(
                        challanNo: widget.challanNo,
                        vehicleNumber: widget.vehicleNumber,
                        amountPaid: totalAmount,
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
