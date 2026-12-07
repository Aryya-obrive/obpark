import 'package:flutter/material.dart';
import 'ParkingPaymentSuccessScreen.dart';

class ExtendParkingScreen extends StatefulWidget {
  final int totalAmount;
  final String selectedSpot;
  final String floorLocation;
  final String startTime;
  final String currentDate;
  final int selectedHours;

  const ExtendParkingScreen({
    super.key,
    required this.totalAmount,
    required this.selectedSpot,
    required this.floorLocation,
    required this.startTime,
    required this.currentDate,
    required this.selectedHours,
  });

  @override
  State<ExtendParkingScreen> createState() => _ExtendParkingScreenState();
}

class _ExtendParkingScreenState extends State<ExtendParkingScreen> {
  int _selectedDurationMinutes = 30;
  String _selectedMethod = 'Wallet';
  final int _ratePerHour = 50;

  int get _computedAmount {
    return (_selectedDurationMinutes / 60 * _ratePerHour).round();
  }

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
          'Extend Time',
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
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle('Extend Time'),
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: [
                      _buildTimeChip('30 Min', 30),
                      _buildTimeChip('1 hour', 60),
                      _buildTimeChip('2 hour', 120),
                      _buildTimeChip('3 hour', 180),
                      _buildTimeChip('4 hour', 240),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                
                _buildSectionTitle('Wallet'),
                const SizedBox(height: 16),
                _buildPaymentOption('Wallet', Icons.account_balance_wallet, const Color(0xFF074139)),
                
                const SizedBox(height: 32),
                
                _buildSectionTitle('Credit & Debit Card'),
                const SizedBox(height: 16),
                _buildPaymentOption('Add Card', Icons.credit_card, const Color(0xFF074139)),
                
                const SizedBox(height: 32),
                
                _buildSectionTitle('More Payment Option'),
                const SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    children: [
                      _buildPaymentListTile('PayPal', Icons.paypal, Colors.blue),
                      const Divider(height: 1),
                      _buildPaymentListTile('Apple Pay', Icons.apple, Colors.black),
                      const Divider(height: 1),
                      _buildPaymentListTile('Google Pay', Icons.g_mobiledata, Colors.green),
                      const Divider(height: 1),
                      _buildPaymentListTile('PhonePe', Icons.payments, Colors.purple),
                      const Divider(height: 1),
                      _buildPaymentListTile('Paytm', Icons.payment, Colors.blue.shade800),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(left: 24.0, right: 24.0, bottom: 16.0, top: 8.0),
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
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ParkingPaymentSuccessScreen(
                      totalAmount: widget.totalAmount + _computedAmount,
                      selectedSpot: widget.selectedSpot,
                      floorLocation: widget.floorLocation,
                      startTime: widget.startTime,
                      currentDate: widget.currentDate,
                      selectedHours: widget.selectedHours + (_selectedDurationMinutes ~/ 60),
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: Text(
                'Pay ₹$_computedAmount',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeChip(String label, int minutes) {
    bool isSelected = _selectedDurationMinutes == minutes;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedDurationMinutes = minutes;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF074139) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? const Color(0xFF074139) : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xFF074139),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'Microgramma', 
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Color(0xFF074139), 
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
