import 'package:flutter/material.dart';
import 'ParkingPaymentSuccessScreen.dart';

class ParkingPaymentScreen extends StatefulWidget {
  final int totalAmount;
  final String selectedSpot;
  final String floorLocation;
  final String startTime;
  final String currentDate;
  final int selectedHours;

  const ParkingPaymentScreen({
    super.key,
    required this.totalAmount,
    required this.selectedSpot,
    required this.floorLocation,
    required this.startTime,
    required this.currentDate,
    required this.selectedHours,
  });

  @override
  State<ParkingPaymentScreen> createState() => _ParkingPaymentScreenState();
}

class _ParkingPaymentScreenState extends State<ParkingPaymentScreen> {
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
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 16, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        title: const Text(
          'Payment Method',
          style: TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: Color(0xFF074139),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: IconButton(
                icon: const Icon(Icons.search, size: 18, color: Colors.black),
                onPressed: () {},
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              _buildSectionTitle('Wallet'),
              const SizedBox(height: 12),
              _buildPaymentOption('Wallet', Icons.account_balance_wallet, const Color(0xFF074139)),

              const SizedBox(height: 24),
              _buildSectionTitle('Credit & Debit Card'),
              const SizedBox(height: 12),
              _buildPaymentOption('Add Card', Icons.credit_card, const Color(0xFF074139)),

              const SizedBox(height: 24),
              _buildSectionTitle('More Payment Option'),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: List.generate(_moreOptions.length, (index) {
                    final option = _moreOptions[index];
                    return Column(
                      children: [
                        _buildPaymentListTile(
                          option['name'],
                          option['icon'],
                          option['color'],
                        ),
                        if (index < _moreOptions.length - 1)
                          Divider(color: Colors.grey.shade200, height: 1),
                      ],
                    );
                  }),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ParkingPaymentSuccessScreen(
                          totalAmount: widget.totalAmount,
                          selectedSpot: widget.selectedSpot,
                          floorLocation: widget.floorLocation,
                          startTime: widget.startTime,
                          currentDate: widget.currentDate,
                          selectedHours: widget.selectedHours,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF074139),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: Text(
                    'Pay ₹${widget.totalAmount}',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'Microgramma', // Or 'Inter' based on the screenshot, it looks like a clean sans-serif like Microgramma
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Color(0xFF074139), // Dark green color matching screenshot
      ),
    );
  }

  Widget _buildPaymentOption(String name, IconData icon, Color iconColor) {
    bool isSelected = _selectedMethod == name;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedMethod = name;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                name,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey,
                ),
              ),
            ),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? const Color(0xFF074139) : Colors.grey.shade300,
                  width: isSelected ? 6 : 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentListTile(String name, IconData icon, Color iconColor) {
    bool isSelected = _selectedMethod == name;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedMethod = name;
        });
      },
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                name,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey,
                ),
              ),
            ),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? const Color(0xFF074139) : Colors.grey.shade300,
                  width: isSelected ? 6 : 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
