import 'package:flutter/material.dart';
import 'package:ob_park/data/services/driver_booking_service.dart';
import 'BookMechanicCompletedScreen.dart';
import 'BookMechanicServiceInProgressScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class BookMechanicConfirmedScreen extends StatelessWidget {
  final String bookingId;
  final String serviceTitle;
  final String locationType;
  final String address;
  final String selectedDate;
  final String selectedTimeSlot;
  final String mechanicName;
  final String mechanicRating;
  final String mechanicEta;

  const BookMechanicConfirmedScreen({
    super.key,
    this.bookingId = '',
    this.serviceTitle = 'Car Service',
    this.locationType = 'Home',
    this.address = '',
    this.selectedDate = '',
    this.selectedTimeSlot = '',
    this.mechanicName = 'Assigned Mechanic',
    this.mechanicRating = '—',
    this.mechanicEta = 'On the way',
  });

  static const Color primaryDark = AppColors.textPrimary;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            children: [
              const SizedBox(height: 24),

              // Success Checkmark Graphic
              Container(
                width: 90,
                height: 90,
                decoration: const BoxDecoration(
                  color: AppColors.brandPrimary,
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(
                    Icons.check_rounded,
                    color: AppColors.brandContrast,
                    size: 56,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Title Header
              const Text(
                'Booking Confirmed!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: primaryDark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'We\'ve sent the details to your mechanic',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 28),

              // Booking Details Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: AppColors.neumorphicDecoration(borderRadius: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Date & Time Header Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          selectedDate,
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: primaryDark,
                          ),
                        ),
                        Text(
                          selectedTimeSlot,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                    Divider(color: Colors.grey.shade200, height: 24),

                    // Booking ID Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Booking ID',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          bookingId,
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: primaryDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Service Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Service',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          serviceTitle,
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: primaryDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Location Section
                    Text(
                      'Location',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      address,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Mechanic Profile Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: AppColors.neumorphicDecoration(borderRadius: 12),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.grey.shade200,
                        border: Border.all(
                          color: primaryDark.withValues(alpha: 0.15),
                          width: 1.5,
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.engineering_rounded,
                          size: 32,
                          color: primaryDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mechanicName,
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: primaryDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                color: Colors.amber,
                                size: 16,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                mechanicRating,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            mechanicEta,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        _buildCircleIcon(
                          icon: Icons.phone_outlined,
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Calling $mechanicName...')),
                            );
                          },
                        ),
                        const SizedBox(width: 8),
                        _buildCircleIcon(
                          icon: Icons.chat_bubble_outline_rounded,
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Opening chat with $mechanicName...')),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // View Booking Button Pinned at Bottom
              GestureDetector(
                onTap: () async {
                  if (bookingId.trim().isNotEmpty) {
                    try {
                      final latest = await DriverBookingService()
                          .getBookingById(bookingId);
                      if (!context.mounted) return;
                      final status = latest.status.toUpperCase();
                      if (status == 'IN_PROGRESS') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                BookMechanicServiceInProgressScreen(
                              bookingId: bookingId,
                              mechanicName: latest.crewName ?? mechanicName,
                              mechanicRating: mechanicRating,
                              serviceTitle: serviceTitle,
                            ),
                          ),
                        );
                        return;
                      }
                      if (status == 'COMPLETED') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BookMechanicCompletedScreen(
                              bookingId: bookingId,
                              serviceTitle: serviceTitle,
                            ),
                          ),
                        );
                        return;
                      }
                    } catch (_) {
                      // Fall through to waiting notice below.
                    }
                  }
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Waiting for your mechanic to enter the start OTP and begin work.',
                      ),
                    ),
                  );
                },
                child: Container(
                  width: double.infinity,
                  height: 52,
                  decoration: AppColors.skeuomorphicCtaDecoration(
                    borderRadius: 10,
                  ),
                  child: const Center(
                    child: Text(
                      'View Booking',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.brandContrast,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCircleIcon({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: primaryDark.withValues(alpha: 0.08),
          ),
          child: Icon(
            icon,
            size: 20,
            color: primaryDark,
          ),
        ),
      ),
    );
  }
}
