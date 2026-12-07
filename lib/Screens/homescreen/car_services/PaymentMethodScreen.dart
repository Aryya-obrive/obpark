import 'package:flutter/material.dart';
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
  String _selectedMethod = 'Wallet';

  final List<Map<String, dynamic>> _moreOptions = [
    {'name': 'PayPal', 'icon': Icons.payment, 'color': Colors.blue},
    {'name': 'Apple Pay', 'icon': Icons.apple, 'color': Colors.black},
    {'name': 'Google Pay', 'icon': Icons.g_mobiledata, 'color': Colors.blue},
    {'name': 'PhonePe', 'icon': Icons.phone_android, 'color': Colors.purple},
    {'name': 'Paytm', 'icon': Icons.account_balance_wallet, 'color': Colors.blueGrey},
  ];

  @override
  Widget build(BuildContext context) {
    String formattedTotal = '₹${widget.totalAmount.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 18),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        title: const Text(
          'Payment Method',
          style: TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 18,
            color: Color(0xFF00392F),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Wallet'),
                  const SizedBox(height: 12),
                  _buildPaymentOption(
                    title: 'Wallet',
                    icon: Icons.account_balance_wallet,
                    iconColor: const Color(0xFF006B56),
                    value: 'Wallet',
                  ),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Credit & Debit Card'),
                  const SizedBox(height: 12),
                  _buildPaymentOption(
                    title: 'Add Card',
                    icon: Icons.credit_card,
                    iconColor: const Color(0xFF006B56),
                    value: 'Add Card',
                  ),
                  const SizedBox(height: 24),
                  _buildSectionTitle('More Payment Option'),
                  const SizedBox(height: 12),
                  _buildMoreOptionsContainer(),
                ],
              ),
            ),
          ),
          _buildBottomAction(formattedTotal),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'Microgramma',
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: Color(0xFF00392F),
      ),
    );
  }

  Widget _buildPaymentOption({
    required String title,
    required IconData icon,
    required Color iconColor,
    required String value,
  }) {
    bool isSelected = _selectedMethod == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedMethod = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 14,
                  color: Color(0xFF424242),
                ),
              ),
            ),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? const Color(0xFF00A95D) : Colors.grey.shade300,
                  width: isSelected ? 6 : 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMoreOptionsContainer() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: _moreOptions.asMap().entries.map((entry) {
          int index = entry.key;
          var option = entry.value;
          bool isSelected = _selectedMethod == option['name'];

          return Column(
            children: [
              GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedMethod = option['name'];
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  color: Colors.transparent,
                  child: Row(
                    children: [
                      Icon(option['icon'], color: option['color'], size: 24),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          option['name'],
                          style: const TextStyle(
                            fontFamily: 'Microgramma',
                            fontSize: 14,
                            color: Color(0xFF424242),
                          ),
                        ),
                      ),
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? const Color(0xFF00A95D) : Colors.grey.shade300,
                            width: isSelected ? 6 : 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (index < _moreOptions.length - 1)
                Divider(height: 1, color: Colors.grey.shade100, indent: 16, endIndent: 16),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBottomAction(String formattedTotal) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.1),
              spreadRadius: 1,
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PaymentSuccessScreen(
                  shopTitle: widget.shopTitle,
                  selectedServices: widget.selectedServices,
                ),
              ),
            );
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1A817F), Color(0xFF59D0B5)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Center(
              child: Text(
                'Pay - $formattedTotal',
                style: const TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
