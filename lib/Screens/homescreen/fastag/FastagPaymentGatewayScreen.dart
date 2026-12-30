import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'FastagPaymentSuccessScreen.dart';

class FastagPaymentGatewayScreen extends StatefulWidget {
  final double amount;
  final String vehicleNo;

  const FastagPaymentGatewayScreen({
    super.key,
    required this.amount,
    required this.vehicleNo,
  });

  @override
  State<FastagPaymentGatewayScreen> createState() =>
      _FastagPaymentGatewayScreenState();
}

class _FastagPaymentGatewayScreenState
    extends State<FastagPaymentGatewayScreen> {
  String _selectedMethod = 'UPI & QR Code';

  static const _methods = [
    ('UPI & QR Code', 'Google Pay, PhonePe, Paytm, BHIM', Icons.qr_code_2_rounded),
    ('Credit / Debit Card', 'Visa, MasterCard, RuPay', Icons.credit_card_rounded),
    ('Netbanking', 'HDFC, ICICI, SBI, Axis & more', Icons.account_balance_rounded),
    ('Wallet', 'OBPARK & partner wallets', Icons.account_balance_wallet_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const UtilityAppBar(
              title: 'FASTag Checkout',
              badgeLabel: 'SECURE RECHARGE',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: AppColors.neumorphicDecoration(borderRadius: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: AppColors.flatIconBadgeDecoration(
                              borderRadius: 10,
                            ),
                            child: const Icon(
                              Icons.directions_car_filled_outlined,
                              color: AppColors.brandContrast,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'FASTAG RECHARGE',
                                  style: TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.7,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  widget.vehicleNo,
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '₹${widget.amount.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.brandContrast,
                            ),
                          ),
                        ],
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
                      final selected = _selectedMethod == m.$1;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Pressable(
                          onTap: () => setState(() => _selectedMethod = m.$1),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: selected
                                ? AppColors.frostedDecoration(
                                    selected: true,
                                    borderRadius: 12,
                                  )
                                : AppColors.neumorphicDecoration(
                                    borderRadius: 12,
                                  ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: AppColors.flatIconBadgeDecoration(
                                    borderRadius: 10,
                                    color: selected
                                        ? AppColors.brandPrimary
                                            .withValues(alpha: 0.25)
                                        : null,
                                    borderColor: selected
                                        ? AppColors.brandPrimary
                                        : null,
                                  ),
                                  child: Icon(
                                    m.$3,
                                    size: 20,
                                    color: AppColors.brandContrast,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        m.$1,
                                        style: const TextStyle(
                                          fontFamily: 'HelveticaNeue',
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        m.$2,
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
                                      ? Icons.radio_button_checked_rounded
                                      : Icons.radio_button_off_rounded,
                                  color: selected
                                      ? AppColors.brandContrast
                                      : AppColors.textSecondary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              child: UtilityPrimaryButton(
                label: 'Pay ₹${widget.amount.toStringAsFixed(0)}',
                onPressed: () async {
                  final success = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FastagPaymentSuccessScreen(
                        amount: widget.amount,
                        vehicleNo: widget.vehicleNo,
                      ),
                    ),
                  );
                  if (success == true && context.mounted) {
                    Navigator.pop(context, true);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
