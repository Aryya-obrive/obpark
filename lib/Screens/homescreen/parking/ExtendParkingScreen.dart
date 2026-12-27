import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'ParkingPaymentSuccessScreen.dart';

class ExtendParkingScreen extends StatefulWidget {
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

  const ExtendParkingScreen({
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
  State<ExtendParkingScreen> createState() => _ExtendParkingScreenState();
}

class _ExtendParkingScreenState extends State<ExtendParkingScreen> {
  int _selectedDurationMinutes = 30;
  String _selectedMethod = 'Wallet';

  int get _computedAmount {
    return (_selectedDurationMinutes / 60 * widget.ratePerHour).round();
  }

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
          'Extend Time',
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
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Compact Neumorphic Extension Summary Pill
              Container(
                padding: const EdgeInsets.all(14),
                decoration: AppColors.neumorphicDecoration(borderRadius: 12),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE9EEEC),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.more_time_rounded,
                        color: AppColors.brandContrast,
                        size: 20,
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
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Slot ${widget.selectedSpot} • ${widget.floorLocation} • ₹${widget.ratePerHour}/hr',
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
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _buildSectionTitle('Extend Duration'),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    _buildTimeChip('30 Min', 30),
                    _buildTimeChip('1 Hour', 60),
                    _buildTimeChip('2 Hours', 120),
                    _buildTimeChip('3 Hours', 180),
                    _buildTimeChip('4 Hours', 240),
                  ],
                ),
              ),
              const SizedBox(height: 24),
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
                decoration: AppColors.neumorphicDecoration(borderRadius: 12),
                child: Column(
                  children: [
                    _buildPaymentListTile(
                      'Google Pay',
                      Icons.g_mobiledata_rounded,
                      AppColors.brandContrast,
                      isFirst: true,
                      isLast: false,
                    ),
                    const Divider(
                      color: AppColors.frostedDivider,
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                    ),
                    _buildPaymentListTile(
                      'PhonePe',
                      Icons.payments_rounded,
                      const Color(0xFF5F259F),
                      isFirst: false,
                      isLast: false,
                    ),
                    const Divider(
                      color: AppColors.frostedDivider,
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                    ),
                    _buildPaymentListTile(
                      'Paytm',
                      Icons.payment_rounded,
                      const Color(0xFF002E6E),
                      isFirst: false,
                      isLast: false,
                    ),
                    const Divider(
                      color: AppColors.frostedDivider,
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                    ),
                    _buildPaymentListTile(
                      'PayPal',
                      Icons.paypal_rounded,
                      const Color(0xFF0070BA),
                      isFirst: false,
                      isLast: false,
                    ),
                    const Divider(
                      color: AppColors.frostedDivider,
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                    ),
                    _buildPaymentListTile(
                      'Apple Pay',
                      Icons.apple_rounded,
                      Colors.black,
                      isFirst: false,
                      isLast: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Pressable(
            onTap: () {
              final extraHours = (_selectedDurationMinutes / 60).ceil();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ParkingPaymentSuccessScreen(
                    totalAmount: widget.totalAmount + _computedAmount,
                    selectedSpot: widget.selectedSpot,
                    floorLocation: widget.floorLocation,
                    startTime: widget.startTime,
                    currentDate: widget.currentDate,
                    selectedHours: widget.selectedHours + extraHours,
                    parkingName: widget.parkingName,
                    vehicleModel: widget.vehicleModel,
                    vehicleNumber: widget.vehicleNumber,
                    ratePerHour: widget.ratePerHour,
                  ),
                ),
              );
            },
            child: Container(
              height: 54,
              decoration: AppColors.skeuomorphicCtaDecoration(borderRadius: 10),
              child: Center(
                child: Text(
                  'Pay ₹$_computedAmount',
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
        ),
      ),
    );
  }

  Widget _buildTimeChip(String label, int minutes) {
    final bool isSelected = _selectedDurationMinutes == minutes;
    return Pressable(
      onTap: () => setState(() => _selectedDurationMinutes = minutes),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: isSelected
            ? AppColors.skeuomorphicCtaDecoration(borderRadius: 10)
            : AppColors.neumorphicDecoration(borderRadius: 10),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 13.5,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? AppColors.brandContrast : AppColors.textPrimary,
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
