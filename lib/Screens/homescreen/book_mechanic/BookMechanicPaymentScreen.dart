import 'package:flutter/material.dart';
import 'package:ob_park/data/services/mechanic_service.dart';
import 'BookMechanicFindingScreen.dart';

class BookMechanicPaymentScreen extends StatefulWidget {
  final String serviceTitle;
  final String registrationNumber;
  final String locationType;
  final int totalAmount;
  final String? pickupAddress;
  final double? pickupLat;
  final double? pickupLng;
  final MechanicIssueSymptom? issueSymptom;
  final String? customerProblemDesc;

  const BookMechanicPaymentScreen({
    super.key,
    this.serviceTitle = 'Full Car Service',
    this.registrationNumber = 'KA 05 AB 1234',
    this.locationType = 'Home',
    this.totalAmount = 2179,
    this.pickupAddress,
    this.pickupLat,
    this.pickupLng,
    this.issueSymptom,
    this.customerProblemDesc,
  });

  @override
  State<BookMechanicPaymentScreen> createState() =>
      _BookMechanicPaymentScreenState();
}

class _BookMechanicPaymentScreenState
    extends State<BookMechanicPaymentScreen> {
  static const Color primaryDark = Color(0xFF074139);

  String _selectedMethod = 'UPI'; // 'UPI', 'Card', 'NetBanking', 'Wallets', 'PayLater'

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryDark,
      body: SafeArea(
        child: Column(
          children: [
            // Top Header Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const Expanded(
                        child: Center(
                          child: Text(
                            'Payment',
                            style: TextStyle(
                              fontFamily: 'Microgramma',
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 48), // Balance back button
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Choose a payment method',
                    style: TextStyle(
                      fontFamily: 'Microgramma',
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),

            // White Card Content Body
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(28),
                    topRight: Radius.circular(28),
                  ),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Total Payable Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total Payable',
                                  style: TextStyle(
                                    fontFamily: 'Microgramma',
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: primaryDark,
                                  ),
                                ),
                                Text(
                                  '₹${widget.totalAmount}',
                                  style: const TextStyle(
                                    fontFamily: 'Microgramma',
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: primaryDark,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 24),

                            // Recommended Section Heading
                            const Text(
                              'Recommended',
                              style: TextStyle(
                                fontFamily: 'Microgramma',
                                fontSize: 14.5,
                                fontWeight: FontWeight.bold,
                                color: primaryDark,
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Recommended Card: UPI
                            InkWell(
                              onTap: () {
                                setState(() {
                                  _selectedMethod = 'UPI';
                                });
                              },
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF7FAFA),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: _selectedMethod == 'UPI'
                                        ? primaryDark
                                        : Colors.grey.shade200,
                                    width: _selectedMethod == 'UPI' ? 1.5 : 1.0,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: primaryDark.withOpacity(0.08),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(
                                        Icons.account_balance_wallet_outlined,
                                        color: primaryDark,
                                        size: 22,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: const [
                                          Text(
                                            'UPI',
                                            style: TextStyle(
                                              fontFamily: 'Microgramma',
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                              color: primaryDark,
                                            ),
                                          ),
                                          SizedBox(height: 2),
                                          Text(
                                            'Pay securely using any UPI app',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      _selectedMethod == 'UPI'
                                          ? Icons.check_circle_rounded
                                          : Icons.radio_button_unchecked_rounded,
                                      color: _selectedMethod == 'UPI'
                                          ? primaryDark
                                          : Colors.grey.shade400,
                                      size: 22,
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 24),

                            // Other Payment Methods Heading
                            const Text(
                              'Other Payment Methods',
                              style: TextStyle(
                                fontFamily: 'Microgramma',
                                fontSize: 14.5,
                                fontWeight: FontWeight.bold,
                                color: primaryDark,
                              ),
                            ),
                            const SizedBox(height: 12),

                            // List of Other Payment Options Card Container
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Column(
                                children: [
                                  _buildPaymentOption(
                                    id: 'Card',
                                    title: 'Credit / Debit Card',
                                    icon: Icons.credit_card_rounded,
                                    isFirst: true,
                                  ),
                                  Divider(color: Colors.grey.shade200, height: 1),
                                  _buildPaymentOption(
                                    id: 'NetBanking',
                                    title: 'Net Banking',
                                    icon: Icons.account_balance_rounded,
                                  ),
                                  Divider(color: Colors.grey.shade200, height: 1),
                                  _buildPaymentOption(
                                    id: 'Wallets',
                                    title: 'Wallets',
                                    icon: Icons.account_balance_wallet_rounded,
                                  ),
                                  Divider(color: Colors.grey.shade200, height: 1),
                                  _buildPaymentOption(
                                    id: 'PayLater',
                                    title: 'Pay Later (Simpl)',
                                    icon: Icons.schedule_rounded,
                                    isLast: true,
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),

                    // Pay Button & 100% Secure Payments Footer
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => BookMechanicFindingScreen(
                                    serviceTitle: widget.serviceTitle,
                                    registrationNumber: widget.registrationNumber,
                                    locationType: widget.locationType,
                                    pickupAddress: widget.pickupAddress,
                                    pickupLat: widget.pickupLat,
                                    pickupLng: widget.pickupLng,
                                    issueSymptom: widget.issueSymptom,
                                    customerProblemDesc: widget.customerProblemDesc,
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              width: double.infinity,
                              height: 52,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF1A817F), Color(0xFF59D0B5)],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF1A817F).withOpacity(0.3),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  'Pay ₹${widget.totalAmount} Securely',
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
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(
                                Icons.lock_outline_rounded,
                                size: 16,
                                color: primaryDark,
                              ),
                              SizedBox(width: 6),
                              Text(
                                '100% Secure Payments',
                                style: TextStyle(
                                  fontFamily: 'Microgramma',
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: primaryDark,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentOption({
    required String id,
    required String title,
    required IconData icon,
    bool isFirst = false,
    bool isLast = false,
  }) {
    final isSelected = _selectedMethod == id;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedMethod = id;
        });
      },
      borderRadius: BorderRadius.vertical(
        top: isFirst ? const Radius.circular(16) : Radius.zero,
        bottom: isLast ? const Radius.circular(16) : Radius.zero,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
        child: Row(
          children: [
            Icon(
              isSelected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: isSelected ? primaryDark : Colors.grey.shade400,
              size: 22,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 14.5,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? primaryDark : Colors.black87,
                ),
              ),
            ),
            Icon(
              icon,
              color: primaryDark,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}
