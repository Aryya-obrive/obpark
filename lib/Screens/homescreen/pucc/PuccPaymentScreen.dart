import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'PuccSuccessScreen.dart';

class PuccPaymentScreen extends StatefulWidget {
  final String amount;
  final String vehicleNumber;

  const PuccPaymentScreen({
    super.key,
    required this.amount,
    required this.vehicleNumber,
  });

  @override
  State<PuccPaymentScreen> createState() => _PuccPaymentScreenState();
}

class _PuccPaymentScreenState extends State<PuccPaymentScreen> {
  String _selectedPaymentMethod = 'UPI';
  final GlobalKey _breakdownKey = GlobalKey();

  static const List<({String id, String subtitle, IconData icon})> _methods = [
    (id: 'UPI', subtitle: 'GPay, PhonePe, Paytm, BHIM', icon: Icons.qr_code_scanner_rounded),
    (id: 'Wallet', subtitle: 'OBPARK Wallet', icon: Icons.account_balance_wallet_outlined),
    (id: 'Card', subtitle: 'Credit or Debit Card', icon: Icons.credit_card_rounded),
    (id: 'Net Banking', subtitle: 'All major banks', icon: Icons.account_balance_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const UtilityAppBar(
              title: 'PUC Payment',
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
                        title: 'PUC Test Fee Summary',
                        body: 'Vehicle: ${widget.vehicleNumber.toUpperCase()}',
                        points: ['Testing Fee: ${widget.amount}'],
                      ),
                      child: Container(
                        key: _breakdownKey,
                        padding: const EdgeInsets.all(18),
                        decoration:
                            AppColors.neumorphicDecoration(borderRadius: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Amount Payable',
                                  style: TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 12.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  'Tap for summary',
                                  style: TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.brandContrast,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              widget.amount,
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
                label: 'Confirm Payment (${widget.amount})',
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PuccSuccessScreen(
                        vehicleNumber: widget.vehicleNumber,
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
