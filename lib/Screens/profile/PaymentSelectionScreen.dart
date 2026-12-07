import 'package:flutter/material.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'PaymentProcessingScreen.dart';

class PaymentSelectionScreen extends StatefulWidget {
  final double amount;
  const PaymentSelectionScreen({super.key, required this.amount});

  @override
  State<PaymentSelectionScreen> createState() => _PaymentSelectionScreenState();
}

class _PaymentSelectionScreenState extends State<PaymentSelectionScreen> {
  String _selectedMethod = 'card_1'; // Default selected method id

  final List<Map<String, dynamic>> _paymentMethods = [
    {
      'id': 'card_1',
      'title': 'FYI BANK CREDIT',
      'subtitle': '**** **** **** 8269',
      'icon': Icons.credit_card,
    },
    {
      'id': 'upi_1',
      'title': 'Google Pay',
      'subtitle': 'esther.howard@okicici',
      'icon': Icons.account_balance_wallet,
    },
    {
      'id': 'upi_2',
      'title': 'PhonePe',
      'subtitle': 'esther@ybl',
      'icon': Icons.phone_android,
    }
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: const CustomBackButton(),
        title: const Text(
          'Select Payment Method',
          style: TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF00392F),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Amount to Add',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '₹${widget.amount.toStringAsFixed(2)}',
              style: const TextStyle(
                fontFamily: 'Microgramma',
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF00392F),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Saved Methods',
              style: TextStyle(
                fontFamily: 'Microgramma',
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF00392F),
              ),
            ),
            const SizedBox(height: 16),
            ..._paymentMethods.map((method) => _buildPaymentMethodTile(method)),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                // Navigate to processing screen
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PaymentProcessingScreen(amount: widget.amount),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00392F),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: Text(
                'Pay ₹${widget.amount.toStringAsFixed(2)}',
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

  Widget _buildPaymentMethodTile(Map<String, dynamic> method) {
    final isSelected = _selectedMethod == method['id'];
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedMethod = method['id'];
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE8F5E9) : const Color(0xFFF9FDFB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF00392F) : Colors.grey.shade200,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(method['icon'], color: const Color(0xFF00392F)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    method['title'],
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF00392F),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    method['subtitle'],
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              color: isSelected ? const Color(0xFF00392F) : Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }
}
