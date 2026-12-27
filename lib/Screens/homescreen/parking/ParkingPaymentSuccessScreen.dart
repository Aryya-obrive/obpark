import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'ETicketScreen.dart';
import 'TrackTimeScreen.dart';

class ParkingPaymentSuccessScreen extends StatelessWidget {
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

  const ParkingPaymentSuccessScreen({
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: CustomBackButton(
          onPressed: () {
            Navigator.popUntil(context, (route) => route.isFirst);
          },
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Dual-ring 3D Neumorphic + Lime Emblem
                    Container(
                      width: 112,
                      height: 112,
                      decoration: AppColors.neumorphicDecoration(isCircle: true),
                      padding: const EdgeInsets.all(14),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryBannerGradient,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.brandPrimary.withValues(alpha: 0.40),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: AppColors.brandContrast,
                          size: 48,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    const Text(
                      'Payment Successful!',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Your parking slot is reserved and ready.\nView your E-Ticket or track your parking timer below.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 13,
                        height: 1.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Compact Reservation Chip
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration:
                          AppColors.neumorphicDecoration(borderRadius: 12),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _miniStat('Spot', selectedSpot),
                          _verticalDivider(),
                          _miniStat('Floor', floorLocation),
                          _verticalDivider(),
                          _miniStat('Hours', '${selectedHours}h'),
                          _verticalDivider(),
                          _miniStat('Paid', '₹$totalAmount'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Neumorphic Bottom Dock
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              border: Border(
                top: BorderSide(
                  color: Colors.white.withValues(alpha: 0.9),
                  width: 1.5,
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.textPrimary.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Pressable(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TrackTimeScreen(
                            totalAmount: totalAmount,
                            selectedSpot: selectedSpot,
                            floorLocation: floorLocation,
                            startTime: startTime,
                            currentDate: currentDate,
                            selectedHours: selectedHours,
                            parkingName: parkingName,
                            vehicleModel: vehicleModel,
                            vehicleNumber: vehicleNumber,
                            ratePerHour: ratePerHour,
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
                      child: const Center(
                        child: Text(
                          'Track Time',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brandContrast,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Pressable(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ETicketScreen(
                            totalAmount: totalAmount,
                            selectedSpot: selectedSpot,
                            floorLocation: floorLocation,
                            startTime: startTime,
                            currentDate: currentDate,
                            selectedHours: selectedHours,
                            parkingName: parkingName,
                            vehicleNumber: vehicleNumber,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      height: 50,
                      decoration:
                          AppColors.neumorphicDecoration(borderRadius: 10),
                      child: const Center(
                        child: Text(
                          'View E-Ticket',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 10.5,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _verticalDivider() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      width: 1,
      height: 26,
      color: AppColors.frostedDivider,
    );
  }
}
