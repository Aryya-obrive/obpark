import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/providers/user_provider.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/widgets/liquid_glass_bottom_sheet.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'CancelParkingScreen.dart';
import 'ETicketScreen.dart';
import 'ExtendParkingScreen.dart';

class TrackTimeScreen extends ConsumerStatefulWidget {
  final int totalAmount;
  final String selectedSpot;
  final String floorLocation;
  final String startTime;
  final String currentDate;
  final int selectedHours;
  final String parkingName;
  final String vehicleModel;
  final String vehicleNumber;
  final String? customerName;
  final int ratePerHour;

  const TrackTimeScreen({
    super.key,
    required this.totalAmount,
    required this.selectedSpot,
    required this.floorLocation,
    required this.startTime,
    required this.currentDate,
    required this.selectedHours,
    this.parkingName = 'Phoenix Marketcity',
    this.vehicleModel = 'BMW X3',
    this.vehicleNumber = 'KA 05 AB 1234',
    this.customerName,
    this.ratePerHour = 50,
  });

  @override
  ConsumerState<TrackTimeScreen> createState() => _TrackTimeScreenState();
}

class _TrackTimeScreenState extends ConsumerState<TrackTimeScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey _findBtnKey = GlobalKey();
  final GlobalKey _endBtnKey = GlobalKey();

  late Timer _timer;
  late int _remainingSeconds;
  late final int _totalSeconds;
  late final AnimationController _breatheController;

  @override
  void initState() {
    super.initState();
    _totalSeconds = math.max(1, widget.selectedHours * 3600);
    _remainingSeconds = _totalSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0 && mounted) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        timer.cancel();
      }
    });
    _breatheController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _timer.cancel();
    _breatheController.dispose();
    super.dispose();
  }

  String get _formattedTime {
    final int h = _remainingSeconds ~/ 3600;
    final int m = (_remainingSeconds % 3600) ~/ 60;
    final int s = _remainingSeconds % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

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

  void _openFindVehicleMenu() {
    showAnchoredGlassMenu<void>(
      context: context,
      anchorKey: _findBtnKey,
      minWidth: 280,
      maxHeight: 280,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Locate Your Vehicle',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(ctx),
                    child: const Icon(
                      Icons.close,
                      size: 18,
                      color: AppColors.brandContrast,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.brandPrimary.withValues(alpha: 0.28),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.directions_car_rounded,
                      size: 24,
                      color: AppColors.brandContrast,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${widget.floorLocation} • Bay ${widget.selectedSpot}',
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Parked at ${widget.parkingName} (${widget.vehicleNumber})',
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
              ),
              const SizedBox(height: 14),
              Pressable(
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ETicketScreen(
                        totalAmount: widget.totalAmount,
                        selectedSpot: widget.selectedSpot,
                        floorLocation: widget.floorLocation,
                        startTime: widget.startTime,
                        currentDate: widget.currentDate,
                        selectedHours: widget.selectedHours,
                        parkingName: widget.parkingName,
                        vehicleNumber: widget.vehicleNumber,
                      ),
                    ),
                  );
                },
                child: Container(
                  width: double.infinity,
                  height: 44,
                  decoration: AppColors.skeuomorphicCtaDecoration(
                    borderRadius: 10,
                  ),
                  child: const Center(
                    child: Text(
                      'Open E-Ticket & QR Gate Pass',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandContrast,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openEndParkingMenu() {
    showAnchoredGlassMenu<void>(
      context: context,
      anchorKey: _endBtnKey,
      minWidth: 260,
      maxHeight: 220,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'End Parking Early?',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Are you sure you want to end your active parking session before the scheduled exit time?',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Keep Active',
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CancelParkingScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Yes, End',
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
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

    final double progress = (_remainingSeconds / _totalSeconds).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: const CustomBackButton(),
        title: Column(
          children: [
            const Text(
              'Track Time',
              style: TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              'Active • Bay ${widget.selectedSpot} (${widget.floorLocation})',
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.success,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14.0),
            child: Pressable(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ETicketScreen(
                      totalAmount: widget.totalAmount,
                      selectedSpot: widget.selectedSpot,
                      floorLocation: widget.floorLocation,
                      startTime: widget.startTime,
                      currentDate: widget.currentDate,
                      selectedHours: widget.selectedHours,
                      parkingName: widget.parkingName,
                      vehicleNumber: widget.vehicleNumber,
                    ),
                  ),
                );
              },
              child: Container(
                width: 40,
                height: 40,
                decoration: AppColors.neumorphicDecoration(isCircle: true),
                child: const Icon(
                  Icons.confirmation_number_outlined,
                  size: 19,
                  color: AppColors.brandContrast,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              // 3D Neumorphic + Glassmorphic Countdown Stage
              Container(
                width: 196,
                height: 196,
                decoration: AppColors.neumorphicDecoration(isCircle: true),
                padding: const EdgeInsets.all(14),
                child: CustomPaint(
                  painter: TimerRingPainter(progress: progress),
                  child: Center(
                    child: ClipOval(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                        child: Container(
                          width: 122,
                          height: 122,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.9),
                              width: 1.5,
                            ),
                          ),
                          child: AnimatedBuilder(
                            animation: _breatheController,
                            builder: (context, child) {
                              final scale =
                                  0.98 + (_breatheController.value * 0.04);
                              return Transform.scale(scale: scale, child: child);
                            },
                            child: Center(
                              child: Image.asset(
                                'assets/images/Car_straight.jpg',
                                height: 90,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // Recessed Digital Countdown Readout
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EEEC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.85),
                    width: 1.1,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      _formattedTime,
                      style: const TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                        color: AppColors.textPrimary,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Remaining Parking Time',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Neumorphic Parking Details Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: AppColors.neumorphicDecoration(borderRadius: 14),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildDetailItem('Name', displayCustomer),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildDetailItem(
                            'Vehicle Number',
                            widget.vehicleNumber,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 22, color: AppColors.frostedDivider),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildDetailItem('Parking', widget.parkingName),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildDetailItem(
                            'Parking Slot',
                            '${widget.selectedSpot} (${widget.floorLocation})',
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 22, color: AppColors.frostedDivider),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildDetailItem(
                              'Arrive Time', _formatArriveTime()),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child:
                              _buildDetailItem('Exit Time', _calculateExitTime()),
                        ),
                      ],
                    ),
                    const Divider(height: 22, color: AppColors.frostedDivider),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildDetailItem('Date', widget.currentDate),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildDetailItem(
                            'Total Payment',
                            '₹${widget.totalAmount}',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
          border: Border(
            top: BorderSide(
              color: Colors.white.withValues(alpha: 0.9),
              width: 1.4,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.textPrimary.withValues(alpha: 0.08),
              blurRadius: 14,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Pressable(
                onTap: _openFindVehicleMenu,
                child: Container(
                  key: _findBtnKey,
                  width: double.infinity,
                  height: 48,
                  decoration: AppColors.neumorphicDecoration(borderRadius: 10),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.near_me_outlined,
                        size: 18,
                        color: AppColors.brandContrast,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Find My Vehicle',
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Pressable(
                      onTap: () {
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
                              parkingName: widget.parkingName,
                              vehicleModel: widget.vehicleModel,
                              vehicleNumber: widget.vehicleNumber,
                              ratePerHour: widget.ratePerHour,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        height: 50,
                        decoration: AppColors.skeuomorphicCtaDecoration(
                          borderRadius: 10,
                        ),
                        child: const Center(
                          child: Text(
                            'Extend Parking',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.brandContrast,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Pressable(
                      onTap: _openEndParkingMenu,
                      child: Container(
                        key: _endBtnKey,
                        height: 50,
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.error.withValues(alpha: 0.28),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            'End Parking',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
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
            fontFamily: 'HelveticaNeue',
            fontSize: 11,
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

class TimerRingPainter extends CustomPainter {
  final double progress; // 0.0 to 1.0

  TimerRingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = size.width / 2 - 8;

    // 1. Recessed circular track groove
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xFFD5DEDB)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 13,
    );

    // Subtle track depth rim
    canvas.drawCircle(
      center,
      radius - 6,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // 2. Active glowing lime progress arc
    final double startAngle = -math.pi / 2;
    final double sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);
    final Rect arcRect = Rect.fromCircle(center: center, radius: radius);

    if (sweepAngle > 0.01) {
      canvas.drawArc(
        arcRect,
        startAngle,
        sweepAngle,
        false,
        Paint()
          ..color = AppColors.brandPrimary.withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 16
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );

      canvas.drawArc(
        arcRect,
        startAngle,
        sweepAngle,
        false,
        Paint()
          ..shader = AppColors.primaryBannerGradient.createShader(arcRect)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 12
          ..strokeCap = StrokeCap.round,
      );

      // 3. 3D Sculpted endpoint jewel dot
      final double endAngle = startAngle + sweepAngle;
      final Offset dotCenter = Offset(
        center.dx + radius * math.cos(endAngle),
        center.dy + radius * math.sin(endAngle),
      );

      canvas.drawCircle(
        dotCenter.translate(0, 2),
        10,
        Paint()
          ..color = Colors.black.withValues(alpha: 0.20)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawCircle(
        dotCenter,
        9.5,
        Paint()..color = AppColors.brandPrimary,
      );
      canvas.drawCircle(
        dotCenter,
        4.0,
        Paint()..color = AppColors.brandContrast,
      );
    }
  }

  @override
  bool shouldRepaint(covariant TimerRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
