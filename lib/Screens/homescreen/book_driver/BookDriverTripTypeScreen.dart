import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:ob_park/widgets/liquid_glass_bottom_sheet.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'BookDriverPreferenceScreen.dart';
import 'BookDriverSelectDateTimeScreen.dart';
import 'BookDriverChooseLocationScreen.dart';
import 'BookDriverTripCompletedScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';

class BookDriverTripTypeScreen extends StatefulWidget {
  const BookDriverTripTypeScreen({super.key});

  @override
  State<BookDriverTripTypeScreen> createState() => _BookDriverTripTypeScreenState();
}

class _BookDriverTripTypeScreenState extends State<BookDriverTripTypeScreen> {
  static const Color primaryDark = AppColors.textPrimary;
  static const Color accentGreen = AppColors.secondarySurfaceBadge;

  final GlobalKey _nowPillKey = GlobalKey();
  String _nowEstimate = '~ 30 mins';
  DateTime? _scheduledDateTime;

  void _showNowEstimatePicker() {
    showAnchoredGlassMenu(
      context: context,
      anchorKey: _nowPillKey,
      minWidth: 220,
      maxHeight: 280,
      builder: (context) {
        final options = ['~ 15 mins', '~ 30 mins', '~ 45 mins', '~ 60 mins'];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Arrival Estimate',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: primaryDark,
                ),
              ),
              const SizedBox(height: 10),
              ...options.map((opt) {
                final isSel = _nowEstimate == opt;
                return InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () {
                    setState(() {
                      _nowEstimate = opt;
                    });
                    Navigator.pop(context);
                    _navigateToLocationScreen(isImmediate: true);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isSel
                          ? AppColors.brandPrimary.withValues(alpha: 0.24)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            opt,
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 13.5,
                              fontWeight: isSel
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: primaryDark,
                            ),
                          ),
                        ),
                        if (isSel)
                          const Icon(
                            Icons.check_circle,
                            color: primaryDark,
                            size: 18,
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _navigateToLocationScreen({required bool isImmediate}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookDriverChooseLocationScreen(
          isImmediate: isImmediate,
          timeEstimate: _nowEstimate,
          scheduledDateTime: _scheduledDateTime,
        ),
      ),
    );
  }

  void _openSchedulePicker() async {
    final result = await Navigator.push<DateTime>(
      context,
      MaterialPageRoute(
        builder: (context) => BookDriverSelectDateTimeScreen(
          initialDateTime: _scheduledDateTime,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        _scheduledDateTime = result;
      });
      _navigateToLocationScreen(isImmediate: false);
    }
  }

  String _formatScheduledDate(DateTime dt) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '${dt.day} ${months[dt.month - 1]}, ${hour.toString().padLeft(2, '0')}:$min $ampm';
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
          'Choose Trip Type',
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
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            children: [
              const Text(
                'Select how you need a driver',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 22),

              // 1. "Now" Card
              _buildTripCard(
                icon: Icons.timer_outlined,
                title: 'Now',
                subtitle: 'Book a driver for immediate trip',
                pillText: _nowEstimate,
                hasDropdown: true,
                pillKey: _nowPillKey,
                onPillTap: _showNowEstimatePicker,
                onCardTap: () {
                  _navigateToLocationScreen(isImmediate: true);
                },
              ),

              const SizedBox(height: 18),

              // 2. "Schedule" Card
              _buildTripCard(
                icon: Icons.calendar_today_outlined,
                title: 'Schedule',
                subtitle: 'Book a driver for later',
                pillText: _scheduledDateTime != null
                    ? _formatScheduledDate(_scheduledDateTime!)
                    : 'Pick date & time',
                hasDropdown: false,
                onPillTap: _openSchedulePicker,
                onCardTap: _openSchedulePicker,
              ),

              if (kDebugMode) ...[
                const SizedBox(height: 22),
                Pressable(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BookDriverTripCompletedScreen(
                          driverPreference: DriverPreferenceOption(
                            id: 'standard',
                            title: 'Experienced Driver',
                            subtitle: 'Manual & Automatic',
                            priceText: '₹549',
                            icon: Icons.directions_car_rounded,
                          ),
                          pickupLocation: 'MG Road, Bengaluru',
                          dropoffLocation: 'Indiranagar, Bengaluru',
                          tripType: 'One Way',
                          bookingCode: 'OBD-PREVIEW',
                          driverName: 'Ramesh Kumar',
                          estimatedFare: 549.0,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.formCard,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFD5E1DC)),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'Bypass to Job Complete (Debug)',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandContrast,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTripCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String pillText,
    required bool hasDropdown,
    Key? pillKey,
    required VoidCallback onPillTap,
    required VoidCallback onCardTap,
  }) {
    return Pressable(
      onTap: onCardTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: AppColors.neumorphicDecoration(borderRadius: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon in light green circular background
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: accentGreen,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    color: primaryDark,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                // Title and Subtitle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: primaryDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 12,
                          color: Color(0xFF6E7E79),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // Pill Selector Button
            Padding(
              padding: const EdgeInsets.only(left: 60),
              child: GestureDetector(
                onTap: onPillTap,
                child: Container(
                  key: pillKey,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9EEEC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.8),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icon,
                        size: 14,
                        color: primaryDark,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        pillText,
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: primaryDark,
                        ),
                      ),
                      if (hasDropdown) ...[
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_drop_down,
                          size: 16,
                          color: primaryDark,
                        ),
                      ],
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
}
