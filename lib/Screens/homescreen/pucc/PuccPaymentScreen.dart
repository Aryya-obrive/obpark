import 'package:flutter/material.dart';
import 'PuccSuccessScreen.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class PuccPaymentScreen extends StatefulWidget {
  final String amount;
  final String vehicleNumber;

  const PuccPaymentScreen({super.key, required this.amount, required this.vehicleNumber});

  @override
  State<PuccPaymentScreen> createState() => _PuccPaymentScreenState();
}

class _PuccPaymentScreenState extends State<PuccPaymentScreen> {
  String _selectedPaymentMethod = 'Wallet';

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: 'HelveticaNeue',
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildPaymentOption({
    required String value,
    required String title,
    required Widget icon,
    bool showBorder = true,
  }) {
    return InkWell(
      onTap: () {
        setState(() {
          _selectedPaymentMethod = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          border: showBorder ? Border.all(color: Colors.grey.shade300) : null,
          borderRadius: showBorder ? BorderRadius.circular(16) : null,
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              child: icon,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 16,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Radio<String>(
              value: value,
              groupValue: _selectedPaymentMethod,
              activeColor: AppColors.brandPrimary,
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() {
                    _selectedPaymentMethod = newValue;
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const CustomBackButton(),
        title: const Text(
          'Payment Method',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Wallet'),
              _buildPaymentOption(
                value: 'Wallet',
                title: 'Wallet',
                icon: const Icon(Icons.account_balance_wallet, color: AppColors.brandContrast),
              ),
              
              _buildSectionTitle('Credit & Debit Card'),
              _buildPaymentOption(
                value: 'Card',
                title: 'Add Card',
                icon: const Icon(Icons.credit_card, color: AppColors.brandContrast),
              ),

              _buildSectionTitle('More Payment Option'),
              Expanded(
                child: SingleChildScrollView(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        _buildPaymentOption(
                          value: 'PayPal',
                          title: 'PayPal',
                          icon: const Icon(Icons.payment, color: Colors.blue),
                          showBorder: false,
                        ),
                        Divider(height: 1, color: Colors.grey.shade200, indent: 16, endIndent: 16),
                        _buildPaymentOption(
                          value: 'Apple Pay',
                          title: 'Apple Pay',
                          icon: const Icon(Icons.apple, color: Colors.black),
                          showBorder: false,
                        ),
                        Divider(height: 1, color: Colors.grey.shade200, indent: 16, endIndent: 16),
                        _buildPaymentOption(
                          value: 'Google Pay',
                          title: 'Google Pay',
                          icon: const Icon(Icons.g_mobiledata, color: Colors.red, size: 36),
                          showBorder: false,
                        ),
                        Divider(height: 1, color: Colors.grey.shade200, indent: 16, endIndent: 16),
                        _buildPaymentOption(
                          value: 'PhonePe',
                          title: 'PhonePe',
                          icon: const Icon(Icons.mobile_friendly, color: Colors.purple),
                          showBorder: false,
                        ),
                        Divider(height: 1, color: Colors.grey.shade200, indent: 16, endIndent: 16),
                        _buildPaymentOption(
                          value: 'Paytm',
                          title: 'Paytm',
                          icon: const Icon(Icons.account_balance_wallet_outlined, color: Colors.blueAccent),
                          showBorder: false,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.brandPrimary, AppColors.brandPrimary],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Payment Successful! Paid ${widget.amount} via $_selectedPaymentMethod'),
                        backgroundColor: Colors.green,
                      ),
                    );
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => PuccSuccessScreen(vehicleNumber: widget.vehicleNumber)),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: Text(
                    'Confirm Payment - ${widget.amount}',
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      color: AppColors.brandContrast,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }
}
