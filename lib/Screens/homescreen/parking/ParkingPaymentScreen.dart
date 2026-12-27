import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'ParkingPaymentSuccessScreen.dart';

class ParkingPaymentScreen extends StatefulWidget {
  final int totalAmount;
  final String selectedSpot;
  final String floorLocation;
  final String startTime;
  final String currentDate;
  final int selectedHours;
  final String parkingName;
  final String vehicleModel;
  final String vehicleNumber;
  final int ratePerHour;

  const ParkingPaymentScreen({
    super.key,
    required this.totalAmount,
    required this.selectedSpot,
    required this.floorLocation,
    required this.startTime,
    required this.currentDate,
    required this.selectedHours,
    this.parkingName = 'Phoenix Marketcity',
    this.vehicleModel = 'BMW X3',
    this.vehicleNumber = 'KA 05 AB 1234',
    this.ratePerHour = 50,
  });

  @override
  State<ParkingPaymentScreen> createState() => _ParkingPaymentScreenState();
}

class _ParkingPaymentScreenState extends State<ParkingPaymentScreen> {
  String _selectedMethod = 'Wallet';

  final List<Map<String, dynamic>> _moreOptions = [
    {'name': 'Google Pay', 'icon': Icons.g_mobiledata_rounded, 'color': AppColors.brandContrast},
    {'name': 'PhonePe', 'icon': Icons.phone_android_rounded, 'color': const Color(0xFF5F259F)},
    {'name': 'Paytm', 'icon': Icons.account_balance_wallet_outlined, 'color': const Color(0xFF002E6E)},
    {'name': 'PayPal', 'icon': Icons.payment_rounded, 'color': const Color(0xFF0070BA)},
    {'name': 'Apple Pay', 'icon': Icons.apple_rounded, 'color': Colors.black},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: const CustomBackButton(),
        title: const Text(
          'Payment Method',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Compact Neumorphic Booking Summary Pill
              Container(
                padding: const EdgeInsets.all(16),
                decoration: AppColors.neumorphicDecoration(borderRadius: 12),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE9EEEC),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.local_parking_rounded,
                        color: AppColors.brandContrast,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.parkingName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Slot ${widget.selectedSpot} • ${widget.floorLocation} • ${widget.selectedHours}h',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.brandPrimary.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '₹${widget.totalAmount}',
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: AppColors.brandContrast,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle('Wallet'),
                      const SizedBox(height: 10),
                      _buildPaymentOption(
                        'Wallet',
                        Icons.account_balance_wallet_rounded,
                        AppColors.brandContrast,
                      ),

                      const SizedBox(height: 20),
                      _buildSectionTitle('Credit & Debit Card'),
                      const SizedBox(height: 10),
                      _buildPaymentOption(
                        'Credit / Debit Card',
                        Icons.credit_card_rounded,
                        AppColors.brandContrast,
                      ),

                      const SizedBox(height: 20),
                      _buildSectionTitle('More Payment Options'),
                      const SizedBox(height: 10),
                      Container(
                        decoration:
                            AppColors.neumorphicDecoration(borderRadius: 12),
                        child: Column(
                          children: List.generate(_moreOptions.length, (index) {
                            final option = _moreOptions[index];
                            return Column(
                              children: [
                                _buildPaymentListTile(
                                  option['name'],
                                  option['icon'],
                                  option['color'],
                                  isFirst: index == 0,
                                  isLast: index == _moreOptions.length - 1,
                                ),
                                if (index < _moreOptions.length - 1)
                                  const Divider(
                                    color: AppColors.frostedDivider,
                                    height: 1,
                                    indent: 16,
                                    endIndent: 16,
                                  ),
                              ],
                            );
                          }),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),
              Pressable(
                onTap: () {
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
                        parkingName: widget.parkingName,
                        vehicleModel: widget.vehicleModel,
                        vehicleNumber: widget.vehicleNumber,
                        ratePerHour: widget.ratePerHour,
                      ),
                    ),
                  );
                },
                child: Container(
                  width: double.infinity,
                  height: 54,
                  decoration: AppColors.skeuomorphicCtaDecoration(
                    borderRadius: 10,
                  ),
                  child: Center(
                    child: Text(
                      'Pay ₹${widget.totalAmount}',
                      style: const TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.brandContrast,
                      ),
                    ),
                  ),
                ),
              ),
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
        fontFamily: 'HelveticaNeue',
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildPaymentOption(String name, IconData icon, Color iconColor) {
    final bool isSelected = _selectedMethod == name;
    return Pressable(
      onTap: () => setState(() => _selectedMethod = name),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: isSelected
            ? AppColors.neumorphicDecoration(borderRadius: 12).copyWith(
                border: Border.all(color: AppColors.brandContrast, width: 1.4),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.brandPrimary.withValues(alpha: 0.22),
                    const Color(0xFFF3F6F4),
                  ],
                ),
              )
            : AppColors.neumorphicDecoration(borderRadius: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.brandPrimary
                    : const Color(0xFFE9EEEC),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 19),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                name,
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 14.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.brandContrast : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? AppColors.brandContrast
                      : AppColors.textSecondary,
                  width: 1.6,
                ),
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check,
                      size: 13,
                      color: AppColors.brandPrimary,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentListTile(
    String name,
    IconData icon,
    Color iconColor, {
    required bool isFirst,
    required bool isLast,
  }) {
    final bool isSelected = _selectedMethod == name;
    return InkWell(
      borderRadius: BorderRadius.vertical(
        top: isFirst ? const Radius.circular(12) : Radius.zero,
        bottom: isLast ? const Radius.circular(12) : Radius.zero,
      ),
      onTap: () => setState(() => _selectedMethod = name),
      child: Container(
        color: isSelected
            ? AppColors.brandPrimary.withValues(alpha: 0.14)
            : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFFE9EEEC),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, color: iconColor, size: 19),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                name,
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.brandContrast : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? AppColors.brandContrast
                      : AppColors.textSecondary,
                  width: 1.6,
                ),
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check,
                      size: 13,
                      color: AppColors.brandPrimary,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
