import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'ParkingPaymentScreen.dart';

class BookingDurationScreen extends StatefulWidget {
  final String selectedSpot;
  final String floorLocation;
  final String startTime;
  final String currentDate;

  const BookingDurationScreen({
    super.key,
    required this.selectedSpot,
    required this.floorLocation,
    required this.startTime,
    required this.currentDate,
  });

  @override
  State<BookingDurationScreen> createState() => _BookingDurationScreenState();
}

class _BookingDurationScreenState extends State<BookingDurationScreen> {
  double _ringAngleOffset = 0.0;
  final int _ratePerHour = 50; // Rs 50 per hour

  int get _selectedHours {
    int rawHour = (3 + _ringAngleOffset / 30).round();
    return ((rawHour - 1) % 12 + 12) % 12 + 1;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFBFC),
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
              icon: const Icon(Icons.arrow_back_ios_new,
                  size: 16, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        title: const Text(
          'Booking',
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
        child: Column(
          children: [
            const SizedBox(height: 16),
            const Text(
              'How Long Do you Stay?',
              style: TextStyle(
                fontFamily: 'Microgramma',
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: Color(0xFF074139),
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Stack(
                children: [
                  // Right side: The Dial
                  Positioned(
                    top: 16,
                    bottom: 40,
                    left: 0,
                    right: 0,
                    child: _buildDial(),
                  ),

                  Positioned(
                    left: 24,
                    top: 0,
                    bottom: 0,
                    width: MediaQuery.of(context).size.width * 0.45,
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Parking Details',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 16,
                              color: Color(0xFF333333),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildDetailCard('Car Type', 'Automobile'),
                          _buildDetailCard('Car Model', 'BMW X3'),
                          _buildDetailCard('Select Site', widget.selectedSpot),
                          _buildDetailCard('Floor Location', widget.floorLocation),
                          _buildDetailCard('Date', widget.currentDate),
                          _buildDetailCard('Time', widget.startTime),
                          _buildTotalCard(),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),

                  // Floating Next Button
                  Positioned(
                    right: 24,
                    bottom: 24,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ParkingPaymentScreen(
                              totalAmount: _selectedHours * _ratePerHour,
                              selectedSpot: widget.selectedSpot,
                              floorLocation: widget.floorLocation,
                              startTime: widget.startTime,
                              currentDate: widget.currentDate,
                              selectedHours: _selectedHours,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1A817F), Color(0xFF59D0B5)],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Next',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward, color: Colors.white),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailCard(String title, String value) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: Color(0xFF333333),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF074139),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '₹${_selectedHours * _ratePerHour}',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 22,
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  // DIAL LOGIC
  Widget _buildDial() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double radius = constraints.maxHeight * 0.65;
        // Place center far to the right so only the left edge of the circle is visible.
        // We want the left edge of the ring to start at 55% of the screen width.
        // The ring has a stroke width of 100, so its inner boundary is at radius - 50.
        final double cx = constraints.maxWidth * 0.58 + 50 + radius;
        final Offset center = Offset(cx, constraints.maxHeight / 2);

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanUpdate: (details) {
            // Dragging UP (negative dy) should rotate the wheel so lower numbers come up.
            // This means ringAngleOffset should increase.
            double deltaDegrees = -(details.delta.dy / radius) * (180 / math.pi) * 1.5;
            
            setState(() {
              _ringAngleOffset += deltaDegrees;
            });
          },
          child: CustomPaint(
            size: Size(constraints.maxWidth, constraints.maxHeight),
            painter: DialPainter(ringAngleOffset: _ringAngleOffset, centerOffset: center, radius: radius),
          ),
        );
      },
    );
  }
}

class DialPainter extends CustomPainter {
  final double ringAngleOffset;
  final Offset centerOffset;
  final double radius;

  DialPainter({required this.ringAngleOffset, required this.centerOffset, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    // Draw the thick light green ring using evenOdd path to avoid GPU strokeWidth issues on Android
    final Paint bgPaint = Paint()
      ..color = const Color(0xFFCBECE0) // Saturated light pastel green/teal for mobile visibility
      ..style = PaintingStyle.fill;

    final Path ringPath = Path()
      ..addOval(Rect.fromCircle(center: centerOffset, radius: radius + 50))
      ..addOval(Rect.fromCircle(center: centerOffset, radius: radius - 50));
    ringPath.fillType = PathFillType.evenOdd;

    canvas.drawPath(ringPath, bgPaint);

    final TextPainter textPainter = TextPainter(textDirection: TextDirection.ltr);

    // Calculate which hour is currently closest to 180 degrees
    int rawHour = (3 + ringAngleOffset / 30).round();
    int selectedHour = ((rawHour - 1) % 12 + 12) % 12 + 1;

    // Draw all 12 hours evenly spaced around the 360 circle (30 degrees apart)
    for (int i = 1; i <= 12; i++) {
      // Hour 3 is based at 180 degrees.
      double baseDegrees = 180 - (i - 3) * 30;
      double currentDegrees = baseDegrees + ringAngleOffset;
      double radians = currentDegrees * math.pi / 180;
      
      // Position the text exactly on the radius (center of the stroke)
      double x = centerOffset.dx + radius * math.cos(radians);
      double y = centerOffset.dy + radius * math.sin(radians);
      
      bool isSelected = i == selectedHour;
      
      // Number Text
      textPainter.text = TextSpan(
        text: '$i',
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: isSelected ? 24 : 16,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          color: isSelected ? const Color(0xFF074139) : Colors.grey.shade600,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, y - textPainter.height / 2 - (isSelected ? 10 : 0)),
      );

      // "Hours" text below the number
      textPainter.text = TextSpan(
        text: i == 1 ? 'Hour' : 'Hours',
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 11,
          fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
          color: isSelected ? const Color(0xFF074139) : Colors.grey.shade400,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, y + (isSelected ? 15 : 10)),
      );
    }

    // Draw the fixed dark green arrow pointing at the selected hour
    final Paint arrowPaint = Paint()
      ..color = const Color(0xFF074139)
      ..style = PaintingStyle.fill;
      
    double arrowRadians = math.pi; // 180 degrees (center left)
    // The inner edge of the ring is at radius - 50. 
    double arrowRadius = radius - 50; 
    double arrowX = centerOffset.dx + arrowRadius * math.cos(arrowRadians);
    double arrowY = centerOffset.dy + arrowRadius * math.sin(arrowRadians);
    
    canvas.save();
    canvas.translate(arrowX, arrowY);
    
    final Path arrowPath = Path();
    arrowPath.moveTo(0, -12); // top right (base of triangle)
    arrowPath.lineTo(-15, 0); // Tip pointing left (away from ring, towards cards)
    arrowPath.lineTo(0, 12);  // bottom right
    arrowPath.close();
    
    canvas.drawPath(arrowPath, arrowPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant DialPainter oldDelegate) {
    return oldDelegate.ringAngleOffset != ringAngleOffset;
  }
}
