import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/providers/user_provider.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import '../../navigation/NavigationScreen.dart';

class ETicketScreen extends ConsumerStatefulWidget {
  final int totalAmount;
  final String selectedSpot;
  final String floorLocation;
  final String startTime;
  final String currentDate;
  final int selectedHours;
  final bool isPreviousBooking;
  final String parkingName;
  final String? customerName;
  final String vehicleNumber;

  const ETicketScreen({
    super.key,
    required this.totalAmount,
    required this.selectedSpot,
    required this.floorLocation,
    required this.startTime,
    required this.currentDate,
    required this.selectedHours,
    this.isPreviousBooking = false,
    this.parkingName = 'Phoenix Marketcity',
    this.customerName,
    this.vehicleNumber = 'KA 05 AB 1234',
  });

  @override
  ConsumerState<ETicketScreen> createState() => _ETicketScreenState();
}

class _ETicketScreenState extends ConsumerState<ETicketScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();
  bool _isDownloading = false;

  String _calculateExitTime() {
    try {
      final List<String> parts = widget.startTime.split(':');
      int hours = int.parse(parts[0].trim().split(' ')[0]);
      final int mins = int.parse(parts[1].trim().split(' ')[0]);

      hours = (hours + widget.selectedHours) % 24;

      final String amPm = hours >= 12 ? 'PM' : 'AM';
      final int displayHour = hours > 12 ? hours - 12 : (hours == 0 ? 12 : hours);

      return '${displayHour.toString().padLeft(2, '0')}:${mins.toString().padLeft(2, '0')} $amPm';
    } catch (e) {
      return '${widget.startTime} + ${widget.selectedHours}h';
    }
  }

  String _formatArriveTime() {
    try {
      final List<String> parts = widget.startTime.split(':');
      final int hours = int.parse(parts[0].trim().split(' ')[0]);
      final int mins = int.parse(parts[1].trim().split(' ')[0]);

      final String amPm = hours >= 12 ? 'PM' : 'AM';
      final int displayHour = hours > 12 ? hours - 12 : (hours == 0 ? 12 : hours);

      return '${displayHour.toString().padLeft(2, '0')}:${mins.toString().padLeft(2, '0')} $amPm';
    } catch (e) {
      return widget.startTime;
    }
  }

  @override
  Widget build(BuildContext context) {
    final userName = ref.watch(userProvider).name;
    final displayCustomer = (widget.customerName != null &&
            widget.customerName!.trim().isNotEmpty)
        ? widget.customerName!.trim()
        : (userName.isNotEmpty && userName != 'Guest User'
            ? userName
            : 'OBPARK Member');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: const CustomBackButton(),
        title: const Text(
          'E-Ticket',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14.0),
            child: Pressable(
              onTap: _isDownloading
                  ? null
                  : () async {
                      setState(() => _isDownloading = true);
                      try {
                        final Uint8List? image =
                            await _screenshotController.capture();
                        if (image != null) {
                          final directory = await getTemporaryDirectory();
                          final imagePath =
                              await File('${directory.path}/ticket.png')
                                  .create();
                          await imagePath.writeAsBytes(image);
                          await SharePlus.instance.share(
                            ShareParams(
                              files: [XFile(imagePath.path)],
                              text: 'My OBPARK E-Ticket',
                            ),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Failed to download: $e')),
                          );
                        }
                      }
                      if (context.mounted) {
                        setState(() => _isDownloading = false);
                      }
                    },
              child: Container(
                width: 40,
                height: 40,
                decoration: AppColors.neumorphicDecoration(isCircle: true),
                child: _isDownloading
                    ? const Padding(
                        padding: EdgeInsets.all(10.0),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.brandContrast,
                        ),
                      )
                    : const Icon(
                        Icons.download_rounded,
                        size: 19,
                        color: AppColors.brandContrast,
                      ),
              ),
            ),
          ),
        ],
      ),
      body: Screenshot(
        controller: _screenshotController,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 14.0),
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    decoration: AppColors.neumorphicDecoration(borderRadius: 16),
                    padding: const EdgeInsets.all(14.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.secondarySurface,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        children: [
                          // Top part of ticket (QR)
                          Expanded(
                            flex: 5,
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(12),
                                  topRight: Radius.circular(12),
                                ),
                              ),
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    QrImageView(
                                      data:
                                          'OBPARK-${widget.selectedSpot}-${widget.currentDate}',
                                      version: QrVersions.auto,
                                      size: 190.0,
                                      gapless: false,
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'OBPARK',
                                      style: TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary,
                                        letterSpacing: 2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          // Perforated Ticket Separator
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
                                      color: AppColors.secondarySurface,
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
                                      color: AppColors.secondarySurface,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Bottom part of ticket (Details)
                          Expanded(
                            flex: 6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20.0,
                                vertical: 14.0,
                              ),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.only(
                                  bottomLeft: Radius.circular(12),
                                  bottomRight: Radius.circular(12),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      children: [
                                        _buildDetailItem('Name', displayCustomer),
                                        _buildDetailItem(
                                            'Parking', widget.parkingName),
                                        _buildDetailItem(
                                            'Arrive Time', _formatArriveTime()),
                                        _buildDetailItem(
                                            'Date', widget.currentDate),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      children: [
                                        _buildDetailItem('Vehicle Number',
                                            widget.vehicleNumber),
                                        _buildDetailItem('Parking Slot',
                                            '${widget.selectedSpot} (${widget.floorLocation})'),
                                        _buildDetailItem(
                                            'Exit Time', _calculateExitTime()),
                                        _buildDetailItem('Total Payment',
                                            '₹${widget.totalAmount}'),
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
                const SizedBox(height: 20),
                if (!widget.isPreviousBooking)
                  Pressable(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => NavigationScreen(
                            onBackPressed: () => Navigator.pop(context),
                          ),
                        ),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      height: 54,
                      decoration: AppColors.skeuomorphicCtaDecoration(
                        borderRadius: 10,
                      ),
                      child: const Center(
                        child: Text(
                          'Navigate to Parking Slot',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brandContrast,
                          ),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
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
            fontFamily: 'HelveticaNeue',
            fontSize: 11.5,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 13.5,
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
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
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
