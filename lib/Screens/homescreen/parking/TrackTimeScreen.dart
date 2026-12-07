import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'ExtendParkingScreen.dart';
import 'CancelParkingScreen.dart';

class TrackTimeScreen extends StatefulWidget {
  final int totalAmount;
  final String selectedSpot;
  final String floorLocation;
  final String startTime;
  final String currentDate;
  final int selectedHours;

  const TrackTimeScreen({
    super.key,
    required this.totalAmount,
    required this.selectedSpot,
    required this.floorLocation,
    required this.startTime,
    required this.currentDate,
    required this.selectedHours,
  });

  @override
  State<TrackTimeScreen> createState() => _TrackTimeScreenState();
}

class _TrackTimeScreenState extends State<TrackTimeScreen> {
  late Timer _timer;
  late int _remainingSeconds;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.selectedHours * 3600;
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        _timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String get _formattedTime {
    int h = _remainingSeconds ~/ 3600;
    int m = (_remainingSeconds % 3600) ~/ 60;
    int s = _remainingSeconds % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  String _calculateExitTime() {
    try {
      // Assuming startTime is "HH:mm"
      List<String> parts = widget.startTime.split(':');
      int hours = int.parse(parts[0].trim().split(' ')[0]);
      int mins = int.parse(parts[1].trim().split(' ')[0]);
      
      // Simple 24h addition
      hours += widget.selectedHours;
      hours = hours % 24;
      
      String amPm = hours >= 12 ? 'PM' : 'AM';
      int displayHour = hours > 12 ? hours - 12 : (hours == 0 ? 12 : hours);
      
      return '${displayHour.toString().padLeft(2, '0')}:${mins.toString().padLeft(2, '0')} $amPm';
    } catch (e) {
      return '${widget.startTime} + ${widget.selectedHours}h';
    }
  }

  String _formatArriveTime() {
    try {
      List<String> parts = widget.startTime.split(':');
      int hours = int.parse(parts[0].trim().split(' ')[0]);
      int mins = int.parse(parts[1].trim().split(' ')[0]);
      
      String amPm = hours >= 12 ? 'PM' : 'AM';
      int displayHour = hours > 12 ? hours - 12 : (hours == 0 ? 12 : hours);
      
      return '${displayHour.toString().padLeft(2, '0')}:${mins.toString().padLeft(2, '0')} $amPm';
    } catch (e) {
      return widget.startTime;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 16, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        title: const Text(
          'Track Time',
          style: TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: Color(0xFF074139),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: IconButton(
                icon: const Icon(Icons.search, size: 18, color: Colors.black),
                onPressed: () {},
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              children: [
                const SizedBox(height: 16),
                
                // Timer Ring
                SizedBox(
                  width: 150,
                  height: 150,
                  child: CustomPaint(
                    painter: TimerRingPainter(
                      progress: _remainingSeconds / (widget.selectedHours * 3600),
                    ),
                    child: Center(
                      child: Image.asset(
                        'assets/images/Car_straight.jpg',
                        height: 90,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Countdown Text
                Text(
                  _formattedTime,
                  style: const TextStyle(
                    fontFamily: 'Microgramma',
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF074139),
                  ),
                ),
                
                const SizedBox(height: 8),
                const Text(
                  'Remaining Parking Time',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Dotted Divider
                CustomPaint(
                  size: const Size(double.infinity, 1),
                  painter: DottedLinePainter(),
                ),
                
                const SizedBox(height: 16),
                
                // Details Grid
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDetailItem('Name', 'Esther Howard'),
                          const SizedBox(height: 24),
                          _buildDetailItem('Parking', 'Foram Mall'),
                          const SizedBox(height: 24),
                          _buildDetailItem('Arrive Time', _formatArriveTime()),
                          const SizedBox(height: 24),
                          _buildDetailItem('Date', widget.currentDate),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDetailItem('Vehicle Number', 'GR-456-EFGH'),
                          const SizedBox(height: 24),
                          _buildDetailItem('Parking Slot', '${widget.selectedSpot} (${widget.floorLocation})'),
                          const SizedBox(height: 24),
                          _buildDetailItem('Exit Time', _calculateExitTime()),
                          const SizedBox(height: 24),
                          _buildDetailItem('Total Payment', '₹${widget.totalAmount}'),
                        ],
                      ),
                    ),
                  ],
                ),
                
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(left: 24.0, right: 24.0, bottom: 16.0, top: 8.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: const BorderSide(color: Color(0xFF074139)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: const Text(
                    'Find My Vehicle',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF074139),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF1A817F), Color(0xFF59D0B5)],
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
                              builder: (context) => ExtendParkingScreen(
                                totalAmount: widget.totalAmount,
                                selectedSpot: widget.selectedSpot,
                                floorLocation: widget.floorLocation,
                                startTime: widget.startTime,
                                currentDate: widget.currentDate,
                                selectedHours: widget.selectedHours,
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
                          'Extend Parking',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            title: const Text('Cancel Parking', style: TextStyle(fontFamily: 'Microgramma', color: Color(0xFF074139))),
                            content: const Text('Are you sure you want to cancel before time?', style: TextStyle(fontFamily: 'Inter')),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('No', style: TextStyle(color: Colors.grey, fontFamily: 'Inter')),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(context); // Close dialog
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const CancelParkingScreen()),
                                  );
                                },
                                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF074139)),
                                child: const Text('Yes', style: TextStyle(color: Colors.white, fontFamily: 'Inter')),
                              ),
                            ],
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF4040),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: const Text(
                        'End Parking',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            color: Colors.grey,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 14,
            color: Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class TimerRingPainter extends CustomPainter {
  final double progress; // 0.0 to 1.0

  TimerRingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = size.width / 2;

    // Background circle (grey)
    final Paint bgPaint = Paint()
      ..color = Colors.grey.shade300
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14;
    canvas.drawCircle(center, radius, bgPaint);

    // Foreground arc (dark green)
    final Paint fgPaint = Paint()
      ..color = const Color(0xFF074139)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    final double startAngle = -math.pi / 2; // Start from top
    final double sweepAngle = 2 * math.pi * progress; // Clockwise
    
    // Draw arc starting from top, sweeping according to progress
    // Wait, the screenshot shows the remaining time is dark green. 
    // And it seems to end with a dot.
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      fgPaint,
    );

    // Draw the dot at the end of the arc
    // Position of the end of the arc
    double endAngle = startAngle + sweepAngle;
    double dotX = center.dx + radius * math.cos(endAngle);
    double dotY = center.dy + radius * math.sin(endAngle);

    final Paint dotPaint = Paint()
      ..color = const Color(0xFF074139)
      ..style = PaintingStyle.fill;
      
    // The dot might be slightly larger than the stroke width to match the design
    canvas.drawCircle(Offset(dotX, dotY), 10, dotPaint);
  }

  @override
  bool shouldRepaint(covariant TimerRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class DottedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;
      
    const double dashWidth = 4;
    const double dashSpace = 4;
    double startX = 0;
    
    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, 0),
        Offset(startX + dashWidth, 0),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
