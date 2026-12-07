import 'package:flutter/material.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'BookDriverSelectDateTimeScreen.dart';
import 'BookDriverChooseLocationScreen.dart';

class BookDriverTripTypeScreen extends StatefulWidget {
  const BookDriverTripTypeScreen({super.key});

  @override
  State<BookDriverTripTypeScreen> createState() => _BookDriverTripTypeScreenState();
}

class _BookDriverTripTypeScreenState extends State<BookDriverTripTypeScreen> {
  static const Color primaryDark = Color(0xFF00392F);
  static const Color accentGreen = Color(0xFFE8F7F0);
  static const Color borderColor = Color(0xFFE5ECE9);

  String _nowEstimate = '~ 30 mins';
  DateTime? _scheduledDateTime;

  void _showNowEstimatePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final options = ['~ 15 mins', '~ 30 mins', '~ 45 mins', '~ 60 mins'];
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Select Arrival Estimate',
                  style: TextStyle(
                    fontFamily: 'Microgramma',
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
                        fontFamily: 'Microgramma',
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
      backgroundColor: primaryDark,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top Header with Back button and Titles
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Column(
                children: [
                  Row(
                    children: [
                      const CustomBackButton(color: Colors.white),
                      const Expanded(
                        child: Text(
                          'Choose Trip Type',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Microgramma',
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48), // Balance leading back button
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Select how you need a driver',
                    style: TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 13,
                      color: Colors.white70,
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
                  color: Color(0xFFF9FBFB),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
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
          ],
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
    return GestureDetector(
      onTap: onCardTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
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
                          fontFamily: 'Microgramma',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: primaryDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontFamily: 'Microgramma',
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
                          fontFamily: 'Microgramma',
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
