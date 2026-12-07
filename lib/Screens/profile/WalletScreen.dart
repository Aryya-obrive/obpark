import 'package:flutter/material.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'PaymentSelectionScreen.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  double _balance = 120.00;
  
  final List<Map<String, dynamic>> _transactions = [
    {
      'title': 'Money Added to Wallet',
      'date': '04 July | 7:30 AM',
      'amount': 500.00,
      'isAddition': true,
      'balanceAfter': 120.00 // Assuming previous balance before this transaction
    },
    {
      'title': 'Money Added to Wallet',
      'date': '04 July | 7:30 AM',
      'amount': 500.00,
      'isAddition': true,
      'balanceAfter': 120.00
    },
  ];

  void _addMoney(double amount) async {
    // Navigate to payment processing flow
    final result = await Navigator.push(
      context, 
      MaterialPageRoute(
        builder: (context) => PaymentSelectionScreen(amount: amount)
      )
    );

    if (result == true) {
      setState(() {
        _balance += amount;
        _transactions.insert(0, {
          'title': 'Money Added to Wallet',
          'date': 'Just Now',
          'amount': amount,
          'isAddition': true,
          'balanceAfter': _balance,
        });
      });
    }
  }

  void _showAddMoneyBottomSheet() {
    final TextEditingController amountController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24.0, right: 24.0, top: 24.0,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24.0,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Enter Amount',
                style: TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00392F),
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  prefixText: '₹ ',
                  prefixStyle: const TextStyle(
                    fontFamily: 'Microgramma',
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF00392F),
                  ),
                  hintText: '0.00',
                  hintStyle: TextStyle(
                    fontFamily: 'Microgramma',
                    color: Colors.grey.shade400,
                    fontSize: 24,
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF9FDFB),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                ),
                style: const TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00392F),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final amountText = amountController.text;
                    if (amountText.isNotEmpty) {
                      final amount = double.tryParse(amountText) ?? 0.0;
                      if (amount > 0) {
                        Navigator.pop(context);
                        _addMoney(amount);
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00392F),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: const Text(
                    'Proceed to Add Money',
                    style: TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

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
          'Wallet',
          style: TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF000000),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Balance Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Wallet Balance',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          color: Color(0xFF00392F),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.account_balance_wallet, color: Color(0xFF00392F), size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '₹${_balance.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF000000),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _showAddMoneyBottomSheet,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00392F),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: const Text(
                        'Add Money',
                        style: TextStyle(
                          fontFamily: 'Microgramma',
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Today',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 16),
            ..._transactions.map((tx) => _buildTransactionCard(tx)),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionCard(Map<String, dynamic> tx) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                tx['title'],
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF757575),
                ),
              ),
              Text(
                '${tx['isAddition'] ? '+' : '-'} ₹${tx['amount'].toStringAsFixed(2)}',
                style: const TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF008000),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                tx['date'],
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              Text(
                'Balance ₹${tx['balanceAfter'].toStringAsFixed(2)}',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
