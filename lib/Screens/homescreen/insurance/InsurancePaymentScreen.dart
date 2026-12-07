// lib/Screens/homescreen/insurance/InsurancePaymentScreen.dart
import 'package:flutter/material.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'InsuranceSuccessScreen.dart'; // Next step

class InsurancePaymentScreen extends StatefulWidget {
  final String planName;
  final int planAmount;
  final int addonsAmount;

  const InsurancePaymentScreen({
    super.key,
    required this.planName,
    required this.planAmount,
    required this.addonsAmount,
  });

  @override
  State<InsurancePaymentScreen> createState() => _InsurancePaymentScreenState();
}

class _InsurancePaymentScreenState extends State<InsurancePaymentScreen> {
  String _selectedPaymentMethod = 'UPI';

  double get gstAmount => (widget.planAmount + widget.addonsAmount) * 0.18;
  double get totalPayable => widget.planAmount + widget.addonsAmount + gstAmount;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: Stack(
        children: [
          // Dark green curved background
          Container(
            height: 220,
            decoration: const BoxDecoration(
              color: Color(0xFF00392F),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(context),
                const SizedBox(height: 16),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Select Payment Method',
                              style: TextStyle(
                                fontFamily: 'Microgramma',
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF00392F),
                              ),
                            ),
                            const SizedBox(height: 24),
                            _buildPaymentMethodOption(
                              title: 'UPI',
                              subtitle: 'Pay using any UPI app',
                              icon: Icons.account_balance_wallet_outlined,
                            ),
                            _buildPaymentMethodOption(
                              title: 'Credit / Debit Card',
                              subtitle: 'Visa, Mastercard, RuPay',
                              icon: Icons.credit_card,
                            ),
                            _buildPaymentMethodOption(
                              title: 'Net Banking',
                              subtitle: 'All major banks supported',
                              icon: Icons.account_balance,
                            ),
                            _buildPaymentMethodOption(
                              title: 'Wallets',
                              subtitle: 'Paytm, PhonePe, Amazon Pay',
                              icon: Icons.wallet,
                              isLast: true,
                            ),
                            const SizedBox(height: 32),
                            _buildPayableAmountSection(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                _buildBottomButton(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const CustomBackButton(),
          const Text(
            'Payment',
            style: TextStyle(
              fontFamily: 'Microgramma',
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 40), // For balance
        ],
      ),
    );
  }

  Widget _buildPaymentMethodOption({
    required String title,
    required String subtitle,
    required IconData icon,
    bool isLast = false,
  }) {
    final isSelected = _selectedPaymentMethod == title;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPaymentMethod = title;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        decoration: BoxDecoration(
          border: isLast ? null : const Border(bottom: BorderSide(color: Color(0xFFEEEEEE))),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFEEEEEE)),
              ),
              child: Icon(icon, color: const Color(0xFF00392F), size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF333333),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: Color(0xFF777777),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? const Color(0xFF00392F) : const Color(0xFFCCCCCC),
                  width: isSelected ? 6 : 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPayableAmountSection() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Payable Amount',
                style: TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                '(Inclusive of taxes)',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  color: Color(0xFF777777),
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹ ${totalPayable.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF00392F),
                ),
              ),
              const SizedBox(height: 4),
              GestureDetector(
                onTap: () {
                  _showPriceBreakup(context);
                },
                child: const Text(
                  'View Price Breakup',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF00392F),
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showPriceBreakup(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24.0),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Price Breakup',
                style: TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF00392F),
                ),
              ),
              const SizedBox(height: 24),
              _buildBreakupRow('Plan (${widget.planName})', widget.planAmount.toDouble()),
              _buildBreakupRow('Add-ons', widget.addonsAmount.toDouble()),
              _buildBreakupRow('GST (18%)', gstAmount),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12.0),
                child: Divider(color: Color(0xFFEEEEEE)),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Payable',
                    style: TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF333333),
                    ),
                  ),
                  Text(
                    '₹ ${totalPayable.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF00392F),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBreakupRow(String label, double amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: Color(0xFF555555),
            ),
          ),
          Text(
            '₹ ${amount.toStringAsFixed(0)}',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF333333),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16.0).copyWith(bottom: 48.0),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1A817F), Color(0xFF59D0B5)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const InsuranceSuccessScreen(),
                ));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
                minimumSize: const Size(double.infinity, 56),
                elevation: 0,
              ),
              child: const Text(
                'Pay Now',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.lock, size: 14, color: Color(0xFF00392F)),
              SizedBox(width: 8),
              Text(
                'Secure Payment',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF00392F),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
