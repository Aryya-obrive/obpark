import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'PaymentSuccessScreen.dart';

class PaymentMethodScreen extends StatefulWidget {
  final int totalAmount;
  final String shopTitle;
  final List<Map<String, dynamic>> selectedServices;

  const PaymentMethodScreen({
    super.key,
    required this.totalAmount,
    required this.shopTitle,
    required this.selectedServices,
  });

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  String _selectedMethod = 'UPI';
  final GlobalKey _breakdownKey = GlobalKey();

  static const List<({String name, String subtitle, IconData icon})> _methods =
      [
    (
      name: 'UPI',
      subtitle: 'GPay, PhonePe, Paytm, BHIM',
      icon: Icons.qr_code_scanner_rounded
    ),
    (
      name: 'Card',
      subtitle: 'Credit or Debit Card',
      icon: Icons.credit_card_rounded
    ),
    (
      name: 'Net Banking',
      subtitle: 'All major Indian banks',
      icon: Icons.account_balance_rounded
    ),
    (
      name: 'Wallet',
      subtitle: 'OBPARK Wallet',
      icon: Icons.account_balance_wallet_outlined
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final formattedTotal =
        '₹${widget.totalAmount.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const UtilityAppBar(
              title: 'Payment Method',
              supportTitle: 'Secure Payment',
              supportBody:
                  'Review your selected services and pick a payment method.',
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
                        title: 'Summary',
                        body:
                            '${widget.shopTitle} • ${widget.selectedServices.length} service(s)',
                        points: widget.selectedServices
                            .map((s) =>
                                '${s['title'] ?? 'Service'}: ${s['price'] ?? '—'}')
                            .toList(),
                      ),
                      child: Container(
                        key: _breakdownKey,
                        padding: const EdgeInsets.all(16),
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
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Tap for item breakdown',
                                  style: TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.brandContrast,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              formattedTotal,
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
                      'Choose Payment Method',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._methods.map((m) {
                      final selected = _selectedMethod == m.name;
                      return Pressable(
                        onTap: () => setState(() => _selectedMethod = m.name),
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
                                decoration: AppColors.claymorphicDecoration(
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
                                      m.name,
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
                label: 'Confirm Payment ($formattedTotal)',
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PaymentSuccessScreen(
                        shopTitle: widget.shopTitle,
                        selectedServices: widget.selectedServices,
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
