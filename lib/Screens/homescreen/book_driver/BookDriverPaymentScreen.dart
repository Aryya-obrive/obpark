import 'package:flutter/material.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'BookDriverPreferenceScreen.dart';
import 'BookDriverConfirmedScreen.dart';
import '../HomeScreen.dart';

class PaymentMethodItem {
  final String id;
  final String title;
  final Widget trailingIcon;

  PaymentMethodItem({
    required this.id,
    required this.title,
    required this.trailingIcon,
  });
}

class BookDriverPaymentScreen extends StatefulWidget {
  final DriverPreferenceOption driverPreference;
  final String pickupLocation;
  final String dropoffLocation;
  final String tripType;
  final bool isImmediate;
  final String? timeEstimate;
  final DateTime? scheduledDateTime;
  final String? bookingId;
  final String? bookingCode;
  final String? startOtp;
  final String? driverName;
  final String? driverPhone;
  final double? driverRating;
  final String? driverPhotoUrl;
  final double? estimatedFare;
  final double? pickupLat;
  final double? pickupLng;
  final double? dropoffLat;
  final double? dropoffLng;

  const BookDriverPaymentScreen({
    super.key,
    required this.driverPreference,
    required this.pickupLocation,
    required this.dropoffLocation,
    required this.tripType,
    required this.isImmediate,
    this.timeEstimate,
    this.scheduledDateTime,
    this.bookingId,
    this.bookingCode,
    this.startOtp,
    this.driverName,
    this.driverPhone,
    this.driverRating,
    this.driverPhotoUrl,
    this.estimatedFare,
    this.pickupLat,
    this.pickupLng,
    this.dropoffLat,
    this.dropoffLng,
  });

  @override
  State<BookDriverPaymentScreen> createState() =>
      _BookDriverPaymentScreenState();
}

class _BookDriverPaymentScreenState extends State<BookDriverPaymentScreen> {
  static const Color primaryDark = Color(0xFF00392F);
  static const Color accentGreen = Color(0xFFE8F7F0);
  static const Color borderColor = Color(0xFFE5ECE9);

  String _selectedMethodId = 'upi';

  late final List<PaymentMethodItem> _methods;

  @override
  void initState() {
    super.initState();
    _methods = [
      PaymentMethodItem(
        id: 'upi',
        title: 'UPI',
        trailingIcon: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0xFFF2F4F7),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Text(
                'UPI',
                style: TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                  color: Color(0xFF00392F),
                ),
              ),
              SizedBox(width: 2),
              Icon(Icons.play_arrow, color: Colors.orange, size: 12),
              Icon(Icons.play_arrow, color: Colors.green, size: 12),
            ],
          ),
        ),
      ),
      PaymentMethodItem(
        id: 'card',
        title: 'Credit / Debit Card',
        trailingIcon: const Icon(Icons.credit_card_outlined, color: primaryDark, size: 24),
      ),
      PaymentMethodItem(
        id: 'netbanking',
        title: 'Net Banking',
        trailingIcon: const Icon(Icons.account_balance_outlined, color: primaryDark, size: 24),
      ),
      PaymentMethodItem(
        id: 'wallet',
        title: 'Wallet',
        trailingIcon: const Icon(Icons.account_balance_wallet_outlined, color: primaryDark, size: 24),
      ),
      PaymentMethodItem(
        id: 'cash',
        title: 'Cash',
        trailingIcon: const Icon(Icons.description_outlined, color: primaryDark, size: 24),
      ),
    ];
  }

  void _onPaySecurely() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => BookDriverConfirmedScreen(
          driverPreference: widget.driverPreference,
          pickupLocation: widget.pickupLocation,
          dropoffLocation: widget.dropoffLocation,
          tripType: widget.tripType,
          isImmediate: widget.isImmediate,
          timeEstimate: widget.timeEstimate,
          scheduledDateTime: widget.scheduledDateTime,
          bookingId: widget.bookingId,
          bookingCode: widget.bookingCode,
          startOtp: widget.startOtp,
          driverName: widget.driverName,
          driverPhone: widget.driverPhone,
          driverRating: widget.driverRating,
          driverPhotoUrl: widget.driverPhotoUrl,
          estimatedFare: widget.estimatedFare,
          pickupLat: widget.pickupLat,
          pickupLng: widget.pickupLng,
          dropoffLat: widget.dropoffLat,
          dropoffLng: widget.dropoffLng,
        ),
      ),
    );
  }

  String _selectedMethodTitle() {
    return _methods.firstWhere((m) => m.id == _selectedMethodId).title;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryDark,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Column(
                children: [
                  Row(
                    children: [
                      const CustomBackButton(color: Colors.white),
                      const Expanded(
                        child: Text(
                          'Payment',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Microgramma',
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48), // Balance leading back button
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Choose your preferred payment method',
                    style: TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            // White Rounded Body
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 16,
                      offset: Offset(0, -4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Total Payable Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Payable',
                          style: TextStyle(
                            fontFamily: 'Microgramma',
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: primaryDark,
                          ),
                        ),
                        Text(
                          widget.driverPreference.priceText,
                          style: const TextStyle(
                            fontFamily: 'Microgramma',
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: primaryDark,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                    const Divider(color: borderColor, height: 1),
                    const SizedBox(height: 20),

                    // 2. Payment Methods Header
                    const Text(
                      'Payment Methods',
                      style: TextStyle(
                        fontFamily: 'Microgramma',
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: primaryDark,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 3. Methods List
                    Expanded(
                      child: ListView.separated(
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _methods.length,
                        separatorBuilder: (context, i) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = _methods[index];
                          final isSelected = _selectedMethodId == item.id;
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedMethodId = item.id;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isSelected ? primaryDark : borderColor,
                                  width: isSelected ? 1.2 : 1.0,
                                ),
                              ),
                              child: Row(
                                children: [
                                  // Radio Circle
                                  Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isSelected ? primaryDark : const Color(0xFFB0BEC5),
                                        width: isSelected ? 5 : 1.5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),

                                  // Title
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      style: const TextStyle(
                                        fontFamily: 'Microgramma',
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: primaryDark,
                                      ),
                                    ),
                                  ),

                                  // Trailing Icon
                                  item.trailingIcon,
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // 4. Pay Button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _onPaySecurely,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryDark,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          'Pay ${widget.driverPreference.priceText} Securely',
                          style: const TextStyle(
                            fontFamily: 'Microgramma',
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // 5. 100% Secure Payment Badge
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.lock_outline, size: 14, color: primaryDark),
                        SizedBox(width: 6),
                        Text(
                          '100% Secure Payment',
                          style: TextStyle(
                            fontFamily: 'Microgramma',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: primaryDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
