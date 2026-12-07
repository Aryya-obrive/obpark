import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../bookings/MyBookingsScreen.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';

class LiveTrackingScreen extends StatelessWidget {
  final String shopTitle;
  final List<Map<String, dynamic>> selectedServices;

  const LiveTrackingScreen({
    super.key,
    required this.shopTitle,
    required this.selectedServices,
  });

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
        children: [
          // Custom App Bar with curved bottom
          Container(
            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 16, bottom: 24, left: 16, right: 16),
            decoration: const BoxDecoration(
              color: Color(0xFF00392F),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomBackButton(
                  onPressed: () {
                    // Navigate to home screen
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                ),
                const Text(
                  'Live Tracking',
                  style: TextStyle(
                    fontFamily: 'Microgramma',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MyBookingsScreen(showNewBooking: true),
                      ),
                    );
                  },
                  child: const Icon(Icons.history, color: Colors.white, size: 24),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Status Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE3F2FD),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.person, color: Colors.blue, size: 32),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your Car is Being Serviced',
                              style: TextStyle(
                                fontFamily: 'Microgramma',
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF00392F),
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Estimated completion 12:00 PM',
                              style: TextStyle(
                                fontFamily: 'Microgramma',
                                fontSize: 12,
                                color: Color(0xFF757575),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Horizontal Timeline
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildTimelineStep('Received', '10:00 AM', Icons.check_circle, const Color(0xFF00A95D), true),
                      _buildTimelineLine(const Color(0xFF00A95D)),
                      _buildTimelineStep('In Progress', '10:20 AM', Icons.camera_alt, const Color(0xFF00392F), true),
                      _buildTimelineLine(Colors.grey.shade300),
                      _buildTimelineStep('Quality\nCheck', '', Icons.receipt_long, Colors.grey.shade400, false),
                      _buildTimelineLine(Colors.grey.shade300),
                      _buildTimelineStep('Ready', '', Icons.workspace_premium, Colors.grey.shade400, false),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Map Placeholder Container
                  Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F4F8),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Align(
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                                  ),
                                  child: const Icon(Icons.directions_car, color: Color(0xFF00392F), size: 20),
                                ),
                                Container(
                                  height: 4,
                                  width: 100,
                                  color: Colors.blue,
                                ),
                                const Icon(Icons.location_on, color: Color(0xFF00A95D), size: 30),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Details Block
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          shopTitle,
                          style: const TextStyle(
                            fontFamily: 'Microgramma',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF00392F),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          selectedServices.isNotEmpty ? selectedServices.map((e) => e['title'] ?? 'Car Service').join(', ') : 'Car Service',
                          style: const TextStyle(
                            fontFamily: 'Microgramma',
                            fontSize: 14,
                            color: Color(0xFF006B56),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Our technician is working on your car',
                          style: TextStyle(
                            fontFamily: 'Microgramma',
                            fontSize: 12,
                            color: Color(0xFF757575),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.1),
                    spreadRadius: 1,
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: GestureDetector(
                onTap: () {},
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1A817F), Color(0xFF59D0B5)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Text(
                      'Call Service Center',
                      style: TextStyle(
                        fontFamily: 'Microgramma',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }

  Widget _buildTimelineStep(String label, String time, IconData icon, Color iconColor, bool active) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: iconColor, width: 2),
            color: Colors.white,
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 12,
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
            color: active ? const Color(0xFF00392F) : Colors.grey.shade600,
          ),
        ),
        if (time.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            time,
            style: const TextStyle(
              fontFamily: 'Microgramma',
              fontSize: 10,
              color: Color(0xFF757575),
            ),
          ),
        ] else ...[
          const SizedBox(height: 14), 
        ],
      ],
    );
  }

  Widget _buildTimelineLine(Color color) {
    return Expanded(
      child: Container(
        height: 2,
        color: color,
        margin: const EdgeInsets.only(bottom: 30),
      ),
    );
  }
}
