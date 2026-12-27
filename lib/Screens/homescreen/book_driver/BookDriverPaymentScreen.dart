import 'package:flutter/material.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'BookDriverPreferenceScreen.dart';
import 'BookDriverConfirmedScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';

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
  static const Color primaryDark = AppColors.textPrimary;
  static const Color borderColor = AppColors.border;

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
            color: AppColors.background,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Text(
                'UPI',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                  color: AppColors.textPrimary,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const CustomBackButton(),
        centerTitle: true,
        title: const Text(
          'Payment',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Text(
                  'Choose your preferred payment method',
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: AppColors.neumorphicDecoration(borderRadius: 12),
                  padding: const EdgeInsets.all(20),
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
                            fontFamily: 'HelveticaNeue',
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: primaryDark,
                          ),
                        ),
                        Text(
                          widget.driverPreference.priceText,
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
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
                        fontFamily: 'HelveticaNeue',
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
                              decoration: isSelected
                                  ? BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: AppColors.brandContrast,
                                        width: 1.4,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.brandPrimary
                                              .withValues(alpha: 0.20),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    )
                                  : BoxDecoration(
                                      color: const Color(0xFFE9EEEC),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: Colors.white
                                            .withValues(alpha: 0.8),
                                        width: 1.0,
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
                                        color: isSelected ? primaryDark : AppColors.border,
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
                                        fontFamily: 'HelveticaNeue',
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
                    Pressable(
                      onTap: _onPaySecurely,
                      child: Container(
                        width: double.infinity,
                        height: 54,
                        decoration: AppColors.skeuomorphicCtaDecoration(
                          borderRadius: 10,
                        ),
                        child: Center(
                          child: Text(
                            'Pay ${widget.driverPreference.priceText} Securely',
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.brandContrast,
                            ),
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
                            fontFamily: 'HelveticaNeue',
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
      ),
    );
  }
}
