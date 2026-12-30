import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'PaymentSuccessScreen.dart';

class PaymentSummaryScreen extends StatefulWidget {
  final String carNumber;
  final String planName;
  final double planPrice;

  const PaymentSummaryScreen({
    super.key,
    required this.carNumber,
    required this.planName,
    required this.planPrice,
  });

  @override
  State<PaymentSummaryScreen> createState() => _PaymentSummaryScreenState();
}

class _PaymentSummaryScreenState extends State<PaymentSummaryScreen> {
  int _selectedPaymentIndex = 0;
  final GlobalKey _summaryKey = GlobalKey();

  final List<Map<String, dynamic>> _paymentMethods = const [
    {'title': 'UPI', 'icon': Icons.qr_code_scanner_rounded},
    {'title': 'Credit / Debit Card', 'icon': Icons.credit_card_rounded},
    {'title': 'Net Banking', 'icon': Icons.account_balance_rounded},
    {'title': 'Wallet', 'icon': Icons.account_balance_wallet_outlined},
  ];

  @override
  Widget build(BuildContext context) {
    final gstAmount = widget.planPrice * 0.18;
    final totalAmount = widget.planPrice + gstAmount;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            UtilityAppBar(
              title: 'Payment Summary',
              badgeLabel: widget.carNumber.toUpperCase(),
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
                        anchorKey: _summaryKey,
                        title: 'Policy Price Breakdown',
                        body: 'Plan: ${widget.planName}',
                        points: [
                          'Base Plan: ₹${widget.planPrice.toStringAsFixed(2)}',
                          'GST (18%): ₹${gstAmount.toStringAsFixed(2)}',
                          'Total: ₹${totalAmount.toStringAsFixed(2)}',
                        ],
                      ),
                      child: Container(
                        key: _summaryKey,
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
                                    widget.planName,
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  const Text(
                                    'Tap to inspect GST breakdown',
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
                              '₹${totalAmount.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 19,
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
                      'Choose Payment Method',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...List.generate(_paymentMethods.length, (i) {
                      final m = _paymentMethods[i];
                      final selected = _selectedPaymentIndex == i;
                      return Pressable(
                        onTap: () => setState(() => _selectedPaymentIndex = i),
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
                                child: Icon(
                                  m['icon'] as IconData,
                                  color: AppColors.brandContrast,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  m['title'].toString(),
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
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
                label: 'Confirm Payment (₹${totalAmount.toStringAsFixed(2)})',
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PaymentSuccessScreen(
                        carNumber: widget.carNumber,
                        totalAmount: totalAmount,
                        planName: widget.planName,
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
