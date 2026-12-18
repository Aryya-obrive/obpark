import 'package:flutter/material.dart';
import 'package:ob_park/widgets/liquid_glass_bottom_sheet.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'BookDriverSelectDateTimeScreen.dart';
import 'BookDriverChooseLocationScreen.dart';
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

  String _nowEstimate = '~ 30 mins';
  DateTime? _scheduledDateTime;

  void _showNowEstimatePicker() {
    showLiquidGlassBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final options = ['~ 15 mins', '~ 30 mins', '~ 45 mins', '~ 60 mins'];
        return SafeArea(
        bottom: false,
        child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Select Arrival Estimate',
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: primaryDark,
                  ),
                ),
                const SizedBox(height: 16),
                ...options.map((opt) {
                  final isSel = _nowEstimate == opt;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      opt,
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 14,
                        fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                        color: isSel ? primaryDark : Colors.black87,
                      ),
                    ),
                    trailing: isSel
                        ? const Icon(Icons.check_circle, color: primaryDark)
                        : null,
                    onTap: () {
                      setState(() {
                        _nowEstimate = opt;
                      });
                      Navigator.pop(context);
                      _navigateToLocationScreen(isImmediate: true);
                    },
                  );
                }),
              ],
            ),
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
    required VoidCallback onPillTap,
    required VoidCallback onCardTap,
  }) {
    return Pressable(
      onTap: onCardTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: AppColors.frostedDecoration(borderRadius: 20),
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
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: accentGreen,
                    borderRadius: BorderRadius.circular(10),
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
