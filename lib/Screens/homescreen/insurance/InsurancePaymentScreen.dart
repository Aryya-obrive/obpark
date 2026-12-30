import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'InsuranceSuccessScreen.dart';

class InsurancePaymentScreen extends StatefulWidget {
  final String planName;
  final String providerName;
  final int planAmount;
  final int addonsAmount;
  final String vehicleNumber;
  final String customerName;

  const InsurancePaymentScreen({
    super.key,
    required this.planName,
    required this.planAmount,
    required this.addonsAmount,
    this.providerName = '',
    this.vehicleNumber = '',
    this.customerName = '',
  });

  @override
  State<InsurancePaymentScreen> createState() => _InsurancePaymentScreenState();
}

class _InsurancePaymentScreenState extends State<InsurancePaymentScreen> {
  String _selectedPaymentMethod = 'UPI';
  final GlobalKey _breakdownKey = GlobalKey();

  double get gstAmount => (widget.planAmount + widget.addonsAmount) * 0.18;
  double get totalPayable => widget.planAmount + widget.addonsAmount + gstAmount;

  static const List<({String id, String subtitle, IconData icon})> _methods = [
    (id: 'UPI', subtitle: 'GPay, PhonePe, Paytm, BHIM', icon: Icons.qr_code_scanner_rounded),
    (id: 'Card', subtitle: 'Credit or Debit Card', icon: Icons.credit_card_rounded),
    (id: 'Net Banking', subtitle: 'All major banks', icon: Icons.account_balance_rounded),
    (id: 'Wallet', subtitle: 'OBPARK Wallet', icon: Icons.account_balance_wallet_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const UtilityAppBar(
              title: 'Insurance Payment',
              badgeLabel: 'SECURE CHECKOUT',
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
                        title: 'Premium Breakdown',
                        body: 'Plan: ${widget.planName}',
                        points: [
                          'Base Premium: ₹${widget.planAmount}',
                          'Add-ons: ₹${widget.addonsAmount}',
                          'GST (18%): ₹${gstAmount.toStringAsFixed(0)}',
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
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.planName,
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Tap for GST & premium breakdown',
                                  style: TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 12,
                                    color: AppColors.brandContrast,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              '₹${totalPayable.toStringAsFixed(0)}',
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
                label: 'Pay ₹${totalPayable.toStringAsFixed(0)}',
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => InsuranceSuccessScreen(
                        providerName: widget.providerName,
                        policyNumber: '',
                        vehicleNumber: widget.vehicleNumber,
                        name: widget.customerName,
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
