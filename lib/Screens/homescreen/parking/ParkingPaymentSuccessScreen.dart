import 'package:flutter/material.dart';
import 'ETicketScreen.dart';
import 'TrackTimeScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class ParkingPaymentSuccessScreen extends StatelessWidget {
  final int totalAmount;
  final String selectedSpot;
  final String floorLocation;
  final String startTime;
  final String currentDate;
  final int selectedHours;

  const ParkingPaymentSuccessScreen({
    super.key,
    required this.totalAmount,
    required this.selectedSpot,
    required this.floorLocation,
    required this.startTime,
    required this.currentDate,
    required this.selectedHours,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.brandContrast, size: 24),
              onPressed: () {
                Navigator.popUntil(context, (route) => route.isFirst);
              },
            ),
        ),
      ),
      body: Stack(
        children: [
          // Main content
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: const BoxDecoration(
                      color: AppColors.brandPrimary,
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.check,
                        color: AppColors.brandContrast,
                        size: 60,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'Payment Successful!',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Your Parking Slot Successfully Booked.\nYou can can check your booking on Home Menu',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 13,
                      height: 1.5,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 100), // Push up slightly to leave room for bottom container
                ],
              ),
            ),
          ),

          // Bottom container with buttons
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(32),
                  topRight: Radius.circular(32),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.1),
                    blurRadius: 20,
                    offset: const Offset(0, -10),
                  ),
                ],
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                  SizedBox(
                    width: double.infinity,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.brandPrimary, AppColors.brandPrimary],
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
                              builder: (context) => TrackTimeScreen(
                                totalAmount: totalAmount,
                                selectedSpot: selectedSpot,
                                floorLocation: floorLocation,
                                startTime: startTime,
                                currentDate: currentDate,
                                selectedHours: selectedHours,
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
                        child: const Text(
                          'Track Time',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: AppColors.brandContrast,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () {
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
                            ),
                          ),
                        );
                      },
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: const Text(
                        'View E-Ticket',
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        ],
      ),
    );
  }
}
