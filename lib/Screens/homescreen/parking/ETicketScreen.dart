import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:screenshot/screenshot.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ETicketScreen extends StatefulWidget {
  final int totalAmount;
  final String selectedSpot;
  final String floorLocation;
  final String startTime;
  final String currentDate;
  final int selectedHours;
  final bool isPreviousBooking;

  const ETicketScreen({
    super.key,
    required this.totalAmount,
    required this.selectedSpot,
    required this.floorLocation,
    required this.startTime,
    required this.currentDate,
    required this.selectedHours,
    this.isPreviousBooking = false,
  });

  @override
  State<ETicketScreen> createState() => _ETicketScreenState();
}

class _ETicketScreenState extends State<ETicketScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();
  bool _isDownloading = false;

  String _calculateExitTime() {
    try {
      List<String> parts = widget.startTime.split(':');
      int hours = int.parse(parts[0].trim().split(' ')[0]);
      int mins = int.parse(parts[1].trim().split(' ')[0]);
      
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
          'E-Ticket',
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
              child: _isDownloading
                  ? const Padding(
                      padding: EdgeInsets.all(4.0),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                      ),
                    )
                  : IconButton(
                      icon: const Icon(Icons.download, size: 18, color: Colors.black),
                      onPressed: () async {
                        setState(() { _isDownloading = true; });
                        try {
                          final Uint8List? image = await _screenshotController.capture();
                          if (image != null) {
                            final directory = await getTemporaryDirectory();
                            final imagePath = await File('${directory.path}/ticket.png').create();
                            await imagePath.writeAsBytes(image);
                            await Share.shareXFiles([XFile(imagePath.path)], text: 'My OBPARK E-Ticket');
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to download: $e')));
                          }
                        }
                        if (context.mounted) {
                          setState(() { _isDownloading = false; });
                        }
                      },
                    ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Screenshot(
        controller: _screenshotController,
        child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFE4F8EE), // Pale green wrapper
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0), // Padding to show the pale green border
                    child: Column(
                      children: [
                        // Top part of ticket
                        Expanded(
                          flex: 5,
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(16),
                                topRight: Radius.circular(16),
                              ),
                            ),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  QrImageView(
                                    data: 'OBPARK-${widget.selectedSpot}-${widget.currentDate}',
                                    version: QrVersions.auto,
                                    size: 200.0,
                                    gapless: false,
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'OBPARK',
                                    style: TextStyle(
                                      fontFamily: 'Microgramma',
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF074139),
                                      letterSpacing: 2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Separator
                        Container(
                          color: Colors.white,
                          height: 24,
                          child: Stack(
                            children: [
                              Center(
                                child: CustomPaint(
                                  size: const Size(double.infinity, 1),
                                  painter: DottedLinePainter(),
                                ),
                              ),
                              Positioned(
                                left: -12,
                                top: 0,
                                bottom: 0,
                                child: Container(
                                  width: 24,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFE4F8EE),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              Positioned(
                                right: -12,
                                top: 0,
                                bottom: 0,
                                child: Container(
                                  width: 24,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFE4F8EE),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Bottom part of ticket
                        Expanded(
                          flex: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.only(
                                bottomLeft: Radius.circular(16),
                                bottomRight: Radius.circular(16),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    children: [
                                      _buildDetailItem('Name', 'Esther Howard'),
                                      _buildDetailItem('Parking', 'Foram Mall'),
                                      _buildDetailItem('Arrive Time', _formatArriveTime()),
                                      _buildDetailItem('Date', widget.currentDate),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    children: [
                                      _buildDetailItem('Vehicle Number', 'GR-456-EFGH'),
                                      _buildDetailItem('Parking Slot', '${widget.selectedSpot} (${widget.floorLocation})'),
                                      _buildDetailItem('Exit Time', _calculateExitTime()),
                                      _buildDetailItem('Total Payment', '₹${widget.totalAmount}'),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              // Bottom Button
              if (!widget.isPreviousBooking)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF074139),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    child: const Text(
                      'Navigate to Parking Slot',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
            ],
          ),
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

class DottedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
      
    const double dashWidth = 5;
    const double dashSpace = 5;
    double startX = 0;
    
    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, size.height / 2),
        Offset(startX + dashWidth, size.height / 2),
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
