import 'package:flutter/material.dart';
import 'FastagPaymentSuccessScreen.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';

class FastagPaymentGatewayScreen extends StatefulWidget {
  final double amount;
  final String vehicleNo;

  const FastagPaymentGatewayScreen({
    super.key,
    required this.amount,
    required this.vehicleNo,
  });

  @override
  State<FastagPaymentGatewayScreen> createState() => _FastagPaymentGatewayScreenState();
}

class _FastagPaymentGatewayScreenState extends State<FastagPaymentGatewayScreen> {
  String _selectedPaymentMethod = 'Wallet';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: _buildAppBar(context),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),
                    _buildDisabledDropdown('Vehicle No.', widget.vehicleNo),
                    const SizedBox(height: 16),
                    _buildAmountField('Amount', '₹ ${widget.amount.toInt()}'),
                    const SizedBox(height: 24),
                    
                    _buildSectionTitle('Wallet'),
                    _buildPaymentOption('Wallet', 'Wallet', Icons.account_balance_wallet, isIcon: true),
                    const SizedBox(height: 24),
                    
                    _buildSectionTitle('Credit & Debit Card'),
                    _buildPaymentOption('Add Card', 'Add Card', Icons.credit_card, isIcon: true),
                    const SizedBox(height: 24),
                    
                    _buildSectionTitle('More Payment Option'),
                    _buildMorePaymentOptions(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 48.0),
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1A817F), Color(0xFF59D0B5)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: ElevatedButton(
                  onPressed: () async {
                    final success = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const FastagPaymentSuccessScreen(),
                      ),
                    );
                    if (success == true) {
                      if (!context.mounted) return;
                      Navigator.pop(context, true);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    elevation: 0,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: const Text(
                    'Next',
                    style: TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Row(
      children: [
        CustomBackButton(),
        const Expanded(
          child: Center(
            child: Text(
              'FasTAG',
              style: TextStyle(
                fontFamily: 'Microgramma',
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: Colors.black,
              ),
            ),
          ),
        ),
        const SizedBox(width: 40), // Spacer to balance back button
      ],
    );
  }

  Widget _buildDisabledDropdown(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Microgramma',
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: Color(0xFF00392F),
            ),
          ),
          Row(
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFFAAAAAA),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.keyboard_arrow_down, color: Color(0xFFAAAAAA), size: 20),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAmountField(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Microgramma',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF333333),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Microgramma',
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: Color(0xFF333333),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Microgramma',
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Color(0xFF2E6554),
        ),
      ),
    );
  }

  Widget _buildPaymentOption(String title, String value, IconData iconData, {bool isIcon = false, Color iconColor = const Color(0xFF00392F)}) {
    final isSelected = _selectedPaymentMethod == value;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPaymentMethod = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFEEEEEE)),
        ),
        child: Row(
          children: [
            Icon(iconData, color: iconColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF888888),
                ),
              ),
            ),
            Container(
              height: 20,
              width: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? const Color(0xFF00392F) : const Color(0xFFDDDDDD),
                  width: isSelected ? 5 : 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMorePaymentOptions() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Column(
        children: [
          _buildListItemOption('PayPal', 'PayPal', Icons.paypal, Colors.blue),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          _buildListItemOption('Apple Pay', 'Apple Pay', Icons.apple, Colors.black),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          _buildListItemOption('Google Pay', 'Google Pay', Icons.g_mobiledata, Colors.blue), // Placeholder
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          _buildListItemOption('PhonePe', 'PhonePe', Icons.payment, Colors.purple), // Placeholder
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          _buildListItemOption('Paytm', 'Paytm', Icons.payment, const Color(0xFF002970)), // Placeholder
        ],
      ),
    );
  }

  Widget _buildListItemOption(String title, String value, IconData iconData, Color iconColor) {
    final isSelected = _selectedPaymentMethod == value;
    
    return InkWell(
      onTap: () {
        setState(() {
          _selectedPaymentMethod = value;
        });
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Icon(iconData, color: iconColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF888888),
                ),
              ),
            ),
            Container(
              height: 20,
              width: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? const Color(0xFF00392F) : const Color(0xFFDDDDDD),
                  width: isSelected ? 5 : 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
