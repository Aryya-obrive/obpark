import 'package:flutter/material.dart';
import 'package:ob_park/widgets/DriverAvatar.dart';
import 'package:url_launcher/url_launcher.dart';
import 'BookDriverPreferenceScreen.dart';
import 'BookDriverTrackDriverScreen.dart';
import 'BookDriverBookingSummaryScreen.dart';
import '../HomeScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class BookDriverConfirmedScreen extends StatelessWidget {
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

  const BookDriverConfirmedScreen({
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

  static const Color primaryDark = AppColors.textPrimary;
  static const Color accentGreen = AppColors.secondarySurface;
  static const Color borderColor = AppColors.border;

  String get _displayDriverName =>
      (driverName != null && driverName!.trim().isNotEmpty)
          ? driverName!.trim()
          : 'OBCREW Driver';

  String get _displayDriverPhone =>
      (driverPhone != null && driverPhone!.trim().isNotEmpty)
          ? driverPhone!.trim()
          : '';

  void _makePhoneCall(BuildContext context) async {
    final phone = _displayDriverPhone;
    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Phone number unavailable')),
      );
      return;
    }
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Calling $_displayDriverName ($phone)...')),
        );
      }
    }
  }

  void _openChat(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening live chat with driver $_displayDriverName...'),
        backgroundColor: AppColors.darkBackground,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasRealBooking = bookingId != null && bookingId!.trim().isNotEmpty;
    return PopScope(
      canPop: !hasRealBooking,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && hasRealBooking) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const ObparkHomeScreen()),
            (route) => false,
          );
        }
      },
      child: Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),

              // 1. Big Animated/Clean Success Checkmark Icon
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.secondarySurface.withValues(alpha: 0.5),
                ),
                child: Center(
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.success,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 42,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Title & Subtitle
              const Text(
                'Payment Done!',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: primaryDark,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Booking confirmed • Rate your driver after the trip',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: 28),

              // 2. ETA Card ("Driver will arrive in 25 mins")
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderColor, width: 1.2),
                ),
                child: Column(
                  children: const [
                    Text(
                      'Driver will arrive in',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '25 mins',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: primaryDark,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '(Approx.)',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // 3. Driver Info Card with Call & Message Buttons
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderColor, width: 1.2),
                ),
                child: Row(
                  children: [
                    // Driver Avatar
                    DriverAvatar(
                      photoUrl: driverPhotoUrl,
                      driverName: driverName,
                      size: 54,
                      backgroundColor: accentGreen,
                      borderColor: borderColor,
                      borderWidth: 1.5,
                    ),
                    const SizedBox(width: 14),

                    // Name, Rating, Plate
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _displayDriverName,
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: primaryDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.star, color: Colors.amber, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                (driverRating ?? 4.8).toStringAsFixed(1),
                                style: const TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            startOtp != null
                                ? 'OTP: $startOtp${bookingCode != null ? ' • $bookingCode' : ''}'
                                : (bookingCode ?? 'Verified Partner'),
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: primaryDark,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Call Button
                    InkWell(
                      onTap: () => _makePhoneCall(context),
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: const BoxDecoration(
                          color: accentGreen,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.call, color: primaryDark, size: 18),
                      ),
                    ),
                    const SizedBox(width: 10),

                    // Chat Button
                    InkWell(
                      onTap: () => _openChat(context),
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: const BoxDecoration(
                          color: accentGreen,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.chat_bubble_outline, color: primaryDark, size: 18),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // 4. Track Driver Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BookDriverTrackDriverScreen(
                          driverPreference: driverPreference,
                          pickupLocation: pickupLocation,
                          dropoffLocation: dropoffLocation,
                          tripType: tripType,
                          isImmediate: isImmediate,
                          timeEstimate: timeEstimate,
                          scheduledDateTime: scheduledDateTime,
                          bookingId: bookingId,
                          bookingCode: bookingCode,
                          startOtp: startOtp,
                          driverName: driverName,
                          driverPhone: driverPhone,
                          driverRating: driverRating,
                          driverPhotoUrl: driverPhotoUrl,
                          estimatedFare: estimatedFare,
                          pickupLat: pickupLat,
                          pickupLng: pickupLng,
                          dropoffLat: dropoffLat,
                          dropoffLng: dropoffLng,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandPrimary,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Track Driver',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.brandContrast,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // 5. View Booking Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BookDriverBookingSummaryScreen(
                          driverPreference: driverPreference,
                          pickupLocation: pickupLocation,
                          dropoffLocation: dropoffLocation,
                          tripType: tripType,
                          isImmediate: isImmediate,
                          timeEstimate: timeEstimate,
                          scheduledDateTime: scheduledDateTime,
                          bookingId: bookingId,
                          bookingCode: bookingCode,
                          startOtp: startOtp,
                          driverName: driverName,
                          driverPhone: driverPhone,
                          driverRating: driverRating,
                          driverPhotoUrl: driverPhotoUrl,
                          estimatedFare: estimatedFare,
                          pickupLat: pickupLat,
                          pickupLng: pickupLng,
                          dropoffLat: dropoffLat,
                          dropoffLng: dropoffLng,
                        ),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: borderColor, width: 1.2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'View Booking',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: primaryDark,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    ),
    );
  }
}
