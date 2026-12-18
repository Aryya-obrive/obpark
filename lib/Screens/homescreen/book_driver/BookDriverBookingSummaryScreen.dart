import 'package:flutter/material.dart';
import 'package:ob_park/widgets/liquid_glass_bottom_sheet.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'BookDriverPreferenceScreen.dart';
import 'BookDriverPaymentScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class BookDriverBookingSummaryScreen extends StatefulWidget {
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

  const BookDriverBookingSummaryScreen({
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
  State<BookDriverBookingSummaryScreen> createState() =>
      _BookDriverBookingSummaryScreenState();
}

class _BookDriverBookingSummaryScreenState
    extends State<BookDriverBookingSummaryScreen> {
  static const Color primaryDark = AppColors.textPrimary;
  static const Color accentGreen = AppColors.secondarySurface;
  static const Color borderColor = AppColors.border;

  String get _formattedDateTime {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    if (widget.isImmediate) {
      return 'Today • Immediate (${widget.timeEstimate ?? "~30 mins"})';
    } else if (widget.scheduledDateTime != null) {
      final dt = widget.scheduledDateTime!;
      final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
      final min = dt.minute.toString().padLeft(2, '0');
      final ampm = dt.hour >= 12 ? 'PM' : 'AM';
      return '${dt.day} ${months[dt.month - 1]} ${dt.year}, ${hour.toString().padLeft(2, '0')}:$min $ampm';
    } else {
      return 'Today, Immediate';
    }
  }

  void _showFareDetailsSheet() {
    showLiquidGlassBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Fare Breakdown',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: primaryDark,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: primaryDark),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildFareRow('Base Fare (${widget.driverPreference.title})', widget.driverPreference.priceText),
              const SizedBox(height: 10),
              _buildFareRow('Platform Service Fee', '₹30'),
              const SizedBox(height: 10),
              _buildFareRow('Taxes & GST (18%)', 'Included'),
              const Divider(height: 24, color: borderColor),
              _buildFareRow('Total Amount', widget.driverPreference.priceText, isTotal: true),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFareRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: isTotal ? 13 : 12,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isTotal ? primaryDark : AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: isTotal ? 16 : 13,
            fontWeight: isTotal ? FontWeight.w900 : FontWeight.bold,
            color: primaryDark,
          ),
        ),
      ],
    );
  }

  void _onProceedToPayment() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookDriverPaymentScreen(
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
      backgroundColor: AppColors.brandPrimary,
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
                          'Booking Summary',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.brandContrast,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48), // Balance leading back button
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Please review your trip details',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 12,
                      color: AppColors.brandContrast,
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
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Trip Details Items
                      _buildSummaryItem(
                        icon: Icons.location_on_outlined,
                        title: 'Pickup Location',
                        value: widget.pickupLocation,
                      ),
                      const SizedBox(height: 18),

                      _buildSummaryItem(
                        icon: Icons.place_outlined,
                        title: 'Drop-off Location',
                        value: widget.dropoffLocation,
                      ),
                      const SizedBox(height: 18),

                      _buildSummaryItem(
                        icon: Icons.calendar_today_outlined,
                        title: 'Date & Time',
                        value: _formattedDateTime,
                      ),
                      const SizedBox(height: 18),

                      _buildSummaryItem(
                        icon: Icons.person_outline,
                        title: 'Driver Type',
                        value: widget.driverPreference.title,
                      ),

                      const SizedBox(height: 24),
                      const Divider(color: borderColor, height: 1),
                      const SizedBox(height: 20),

                      // 2. Driver Details / Assignment Section
                      Text(
                        (widget.driverName != null &&
                                widget.driverName!.trim().isNotEmpty)
                            ? 'Driver Details'
                            : 'Driver Assignment',
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: primaryDark,
                        ),
                      ),
                      const SizedBox(height: 14),

                      if (widget.driverName != null &&
                          widget.driverName!.trim().isNotEmpty)
                        Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.secondarySurface,
                                border: Border.all(color: borderColor, width: 1.5),
                              ),
                              child: const ClipOval(
                                child: Icon(Icons.person, size: 36, color: primaryDark),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.driverName!.trim(),
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: primaryDark,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    widget.driverPreference.title,
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (widget.driverRating != null)
                              Row(
                                children: [
                                  const Icon(Icons.star, color: primaryDark, size: 16),
                                  const SizedBox(width: 4),
                                  Text(
                                    widget.driverRating!.toStringAsFixed(1),
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: primaryDark,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        )
                      else
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: accentGreen,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: borderColor),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.verified_user_outlined, color: primaryDark, size: 22),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'A verified ${widget.driverPreference.title} will be assigned once you confirm.',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: primaryDark,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 24),
                      const Divider(color: borderColor, height: 1),
                      const SizedBox(height: 20),

                      // 3. Estimated Fare Section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Estimated Fare',
                                style: TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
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

                          // "View Fare Details" Button
                          InkWell(
                            onTap: _showFareDetailsSheet,
                            child: const Text(
                              'View Fare Details',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: primaryDark,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 28),

                      // 4. Proceed to Payment Button
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _onProceedToPayment,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.brandPrimary,
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Proceed to Payment',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.brandContrast,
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
      ),
    );
  }

  Widget _buildSummaryItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Circular Icon
        Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            color: accentGreen,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: primaryDark, size: 20),
        ),
        const SizedBox(width: 14),

        // Text Labels
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: primaryDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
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
    );
  }
}
