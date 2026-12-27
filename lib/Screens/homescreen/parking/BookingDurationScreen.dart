import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/data/services/customer_garage_service.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/widgets/liquid_glass_bottom_sheet.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'NearbyParkingScreen.dart';
import 'ParkingPaymentScreen.dart';

class BookingDurationScreen extends StatefulWidget {
  final String selectedSpot;
  final String floorLocation;
  final String startTime;
  final String currentDate;
  final String parkingName;
  final int ratePerHour;

  const BookingDurationScreen({
    super.key,
    required this.selectedSpot,
    required this.floorLocation,
    required this.startTime,
    required this.currentDate,
    this.parkingName = 'Phoenix Marketcity',
    this.ratePerHour = 50,
  });

  @override
  State<BookingDurationScreen> createState() => _BookingDurationScreenState();
}

class _BookingDurationScreenState extends State<BookingDurationScreen>
    with TickerProviderStateMixin {
  final GlobalKey _vehicleCardKey = GlobalKey();

  double _ringAngleOffset = 0.0;
  int _lastHapticHour = 3;

  late final AnimationController _snapController;
  Animation<double>? _snapAnimation;
  late final AnimationController _pulseController;

  String _carType = 'Automobile';
  String _carModel = 'BMW X3';
  String _vehicleNumber = 'KA 05 AB 1234';
  List<CustomerVehicleDto> _garageVehicles = const [];

  static const List<({String type, String model, String plate})>
      _presetVehicles = [
    (type: 'SUV', model: 'BMW X3', plate: 'KA 05 AB 1234'),
    (type: 'Sedan', model: 'Honda City', plate: 'KA 01 MG 4821'),
    (type: 'Hatchback', model: 'VW Polo GT', plate: 'KA 03 NX 9012'),
    (type: 'EV', model: 'Tata Nexon EV', plate: 'KA 04 EV 2026'),
    (type: 'Two-Wheeler', model: 'Ather 450X', plate: 'KA 05 EV 7711'),
  ];

  int get _selectedHours {
    int rawHour = (3 + _ringAngleOffset / 30).round();
    return ((rawHour - 1) % 12 + 12) % 12 + 1;
  }

  @override
  void initState() {
    super.initState();
    _snapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    )..addListener(() {
        if (_snapAnimation != null && mounted) {
          setState(() {
            _ringAngleOffset = _snapAnimation!.value;
          });
        }
      });

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);

    _loadDefaultVehicle();
  }

  @override
  void dispose() {
    _snapController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _loadDefaultVehicle() async {
    try {
      final list = await CustomerGarageService().getVehicles();
      if (!mounted || list.isEmpty) return;
      final preferred = list.firstWhere(
        (v) => v.isDefault,
        orElse: () => list.first,
      );
      setState(() {
        _garageVehicles = list;
        _carType = (preferred.fuelType != null &&
                preferred.fuelType!.trim().isNotEmpty)
            ? preferred.fuelType!.trim()
            : 'Automobile';
        _carModel = preferred.displayName;
        if (preferred.registrationNumber.trim().isNotEmpty) {
          _vehicleNumber = preferred.registrationNumber.trim();
        }
      });
    } catch (_) {
      // Keep crisp fallback vehicle presets when offline/unauthenticated.
    }
  }

  void _updateAngle(double newOffset) {
    final prevHour = _lastHapticHour;
    setState(() {
      _ringAngleOffset = newOffset;
      final current = _selectedHours;
      if (current != prevHour) {
        _lastHapticHour = current;
        HapticFeedback.selectionClick();
      }
    });
  }

  void _snapToNearestDetent([double velocityDy = 0.0, double radius = 200.0]) {
    final double inertiaDeg =
        (-(velocityDy / math.max(radius, 120.0)) * 8.0).clamp(-35.0, 35.0);
    final double projected = _ringAngleOffset + inertiaDeg;
    final double targetAngle = (projected / 30.0).round() * 30.0;

    _snapController.stop();
    _snapAnimation = Tween<double>(
      begin: _ringAngleOffset,
      end: targetAngle,
    ).animate(
      CurvedAnimation(parent: _snapController, curve: Curves.easeOutBack),
    );
    _snapController.forward(from: 0.0);
  }

  void _showVehicleSelectorMenu() {
    showAnchoredGlassMenu(
      context: context,
      anchorKey: _vehicleCardKey,
      minWidth: 250,
      maxHeight: 330,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(14),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Select Vehicle',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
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
                const SizedBox(height: 10),
                if (_garageVehicles.isNotEmpty) ...[
                  const Text(
                    'YOUR GARAGE',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ..._garageVehicles.map((v) {
                    final selected = _carModel == v.displayName;
                    return _buildVehicleMenuRow(
                      ctx: ctx,
                      type: (v.fuelType != null && v.fuelType!.trim().isNotEmpty)
                          ? v.fuelType!.trim()
                          : 'Automobile',
                      model: v.displayName,
                      plate: v.registrationNumber,
                      isSelected: selected,
                    );
                  }),
                  const Divider(height: 16, color: AppColors.frostedDivider),
                ],
                const Text(
                  'VEHICLE TYPE & PRESETS',
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                ..._presetVehicles.map((p) {
                  final selected = _carModel == p.model;
                  return _buildVehicleMenuRow(
                    ctx: ctx,
                    type: p.type,
                    model: p.model,
                    plate: p.plate,
                    isSelected: selected,
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildVehicleMenuRow({
    required BuildContext ctx,
    required String type,
    required String model,
    required String plate,
    required bool isSelected,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () {
        setState(() {
          _carType = type;
          _carModel = model;
          if (plate.trim().isNotEmpty) _vehicleNumber = plate.trim();
        });
        Navigator.pop(ctx);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.brandPrimary.withValues(alpha: 0.24)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(
              Icons.directions_car_rounded,
              size: 20,
              color: isSelected
                  ? AppColors.brandContrast
                  : AppColors.textSecondary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    model,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    plate.isNotEmpty ? '$type • $plate' : type,
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                size: 16,
                color: AppColors.brandContrast,
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double total = (_selectedHours * widget.ratePerHour).toDouble();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: const CustomBackButton(),
        title: const Text(
          'Booking',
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
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const NearbyParkingScreen(),
                  ),
                );
              },
              child: Container(
                width: 40,
                height: 40,
                decoration: AppColors.neumorphicDecoration(isCircle: true),
                child: const Icon(
                  Icons.search_rounded,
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
        child: Column(
          children: [
            const SizedBox(height: 8),
            const Text(
              'How Long Do you Stay?',
              style: TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Rotate the 3D dial to pick parking hours',
              style: TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Stack(
                children: [
                  // Right side: Interactive 3D Rotating Dial
                  Positioned(
                    top: 12,
                    bottom: 36,
                    left: 0,
                    right: 0,
                    child: _buildDial(),
                  ),

                  // Left side: Neumorphic Parking & Redesigned Vehicle Cards
                  Positioned(
                    left: 18,
                    top: 0,
                    bottom: 0,
                    width: MediaQuery.of(context).size.width * 0.47,
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Parking Details',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 15,
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildVehicleSelectorCard(),
                          _buildDetailCard(
                            'Select Site',
                            widget.selectedSpot,
                            icon: Icons.local_parking_rounded,
                          ),
                          _buildDetailCard(
                            'Floor Location',
                            widget.floorLocation,
                            icon: Icons.layers_outlined,
                          ),
                          _buildDetailCard(
                            'Date',
                            widget.currentDate,
                            icon: Icons.calendar_today_outlined,
                          ),
                          _buildDetailCard(
                            'Time',
                            widget.startTime,
                            icon: Icons.schedule_rounded,
                          ),
                          _buildTotalCard(total.round()),
                          const SizedBox(height: 28),
                        ],
                      ),
                    ),
                  ),

                  // Floating Next Button
                  Positioned(
                    right: 20,
                    bottom: 20,
                    child: Pressable(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ParkingPaymentScreen(
                              totalAmount: total.round(),
                              selectedSpot: widget.selectedSpot,
                              floorLocation: widget.floorLocation,
                              startTime: widget.startTime,
                              currentDate: widget.currentDate,
                              selectedHours: _selectedHours,
                              parkingName: widget.parkingName,
                              vehicleModel: _carModel,
                              vehicleNumber: _vehicleNumber,
                              ratePerHour: widget.ratePerHour,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 14,
                        ),
                        decoration: AppColors.skeuomorphicCtaDecoration(
                          borderRadius: 10,
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Next',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.brandContrast,
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 19,
                              color: AppColors.brandContrast,
                            ),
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

  Widget _buildVehicleSelectorCard() {
    return Pressable(
      onTap: _showVehicleSelectorMenu,
      child: Container(
        key: _vehicleCardKey,
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: AppColors.neumorphicDecoration(borderRadius: 12),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFFE9EEEC),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.directions_car_rounded,
                size: 19,
                color: AppColors.brandContrast,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _carType,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 11,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _carModel,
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
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: AppColors.brandContrast,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailCard(String title, String value, {IconData? icon}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: AppColors.neumorphicDecoration(borderRadius: 12),
      child: Row(
        children: [
          if (icon != null) ...[
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: const Color(0xFFE9EEEC),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                size: 15,
                color: AppColors.brandContrast,
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalCard(int total) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: AppColors.skeuomorphicCtaDecoration(borderRadius: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 12,
                  color: AppColors.brandContrast,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.brandContrast.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${_selectedHours}h × ₹${widget.ratePerHour}',
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandContrast,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (child, anim) => ScaleTransition(
              scale: Tween<double>(begin: 0.90, end: 1.0).animate(anim),
              child: FadeTransition(opacity: anim, child: child),
            ),
            child: Text(
              '₹$total',
              key: ValueKey<int>(total),
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 23,
                color: AppColors.brandContrast,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Interactive 3D Rotating Clock Dial
  Widget _buildDial() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double radius = constraints.maxHeight * 0.65;
        final double cx = constraints.maxWidth * 0.58 + 52 + radius;
        final Offset center = Offset(cx, constraints.maxHeight / 2);

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: (_) => _snapController.stop(),
          onPanUpdate: (details) {
            final double deltaDegrees =
                -(details.delta.dy / radius) * (180 / math.pi) * 1.5;
            _updateAngle(_ringAngleOffset + deltaDegrees);
          },
          onPanEnd: (details) {
            _snapToNearestDetent(details.velocity.pixelsPerSecond.dy, radius);
          },
          child: AnimatedBuilder(
            animation: _pulseController,
            builder: (context, _) {
              return CustomPaint(
                size: Size(constraints.maxWidth, constraints.maxHeight),
                painter: DialPainter(
                  ringAngleOffset: _ringAngleOffset,
                  centerOffset: center,
                  radius: radius,
                  pulseValue: _pulseController.value,
                ),
              );
            },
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
  final double pulseValue;

  DialPainter({
    required this.ringAngleOffset,
    required this.centerOffset,
    required this.radius,
    this.pulseValue = 0.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const double ringHalfWidth = 52.0;
    final double outerR = radius + ringHalfWidth;
    final double innerR = radius - ringHalfWidth;

    final Path ringPath = Path()
      ..addOval(Rect.fromCircle(center: centerOffset, radius: outerR))
      ..addOval(Rect.fromCircle(center: centerOffset, radius: innerR));
    ringPath.fillType = PathFillType.evenOdd;

    // 1. Soft 3D cast shadow underneath the beveled dial ring
    canvas.save();
    canvas.translate(-6, 10);
    canvas.drawPath(
      ringPath,
      Paint()
        ..color = const Color(0xFF1F2D2A).withValues(alpha: 0.16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
    canvas.restore();

    // Top-left bright neumorphic rim glow
    canvas.save();
    canvas.translate(3, -5);
    canvas.drawPath(
      ringPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.90)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.restore();

    // 2. Sculpted 3D Beveled Ring Surface (light-to-depth gradient)
    final Rect ringBounds = Rect.fromCircle(center: centerOffset, radius: outerR);
    final Paint ringSurfacePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: [0.0, 0.45, 1.0],
        colors: [
          Color(0xFFE7F2EE),
          Color(0xFFCDE2DA),
          Color(0xFFAECBC0),
        ],
      ).createShader(ringBounds);
    canvas.drawPath(ringPath, ringSurfacePaint);

    // Subtle recessed inner track groove
    canvas.drawCircle(
      centerOffset,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 62
        ..color = const Color(0xFF9EB9AE).withValues(alpha: 0.18),
    );

    // Crisp outer & inner 3D bevel rims
    canvas.drawCircle(
      centerOffset,
      outerR - 1,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = Colors.white.withValues(alpha: 0.85),
    );
    canvas.drawCircle(
      centerOffset,
      innerR + 1,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = const Color(0xFF7B958B).withValues(alpha: 0.35),
    );

    // 3. Animated glowing active 3D arc around 180° selection window
    final double arcGlowAlpha = 0.22 + (0.14 * pulseValue);
    canvas.drawArc(
      Rect.fromCircle(center: centerOffset, radius: radius),
      math.pi - 0.23,
      0.46,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 84
        ..strokeCap = StrokeCap.round
        ..color = AppColors.brandPrimary.withValues(alpha: arcGlowAlpha)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    // 4. Machined rotating ticks around the dial rim (every 10°)
    for (int t = 0; t < 36; t++) {
      final double deg = (t * 10) + ringAngleOffset;
      final double rad = deg * math.pi / 180;
      final bool isMajor = t % 3 == 0;
      final double rStart = outerR - (isMajor ? 14 : 9);
      final double rEnd = outerR - 4;
      canvas.drawLine(
        Offset(
          centerOffset.dx + rStart * math.cos(rad),
          centerOffset.dy + rStart * math.sin(rad),
        ),
        Offset(
          centerOffset.dx + rEnd * math.cos(rad),
          centerOffset.dy + rEnd * math.sin(rad),
        ),
        Paint()
          ..color = isMajor
              ? AppColors.brandContrast.withValues(alpha: 0.35)
              : AppColors.textSecondary.withValues(alpha: 0.24)
          ..strokeWidth = isMajor ? 1.8 : 1.0
          ..strokeCap = StrokeCap.round,
      );
    }

    // 5. Render the 12 Hour Nodes with 3D depth scaling + popped active badge
    final TextPainter textPainter = TextPainter(textDirection: TextDirection.ltr);
    final int rawHour = (3 + ringAngleOffset / 30).round();
    final int selectedHour = ((rawHour - 1) % 12 + 12) % 12 + 1;

    for (int i = 1; i <= 12; i++) {
      final double baseDegrees = 180 - (i - 3) * 30;
      final double currentDegrees = baseDegrees + ringAngleOffset;
      final double radians = currentDegrees * math.pi / 180;

      // Normalize angle delta from 180° for depth perspective
      double diff = ((currentDegrees - 180) % 360 + 540) % 360 - 180;
      final double absDiff = diff.abs();
      final double proximity = (1.0 - (absDiff / 70.0)).clamp(0.0, 1.0);

      // Push selected node outward/left slightly so it visually pops in 3D
      final double radialPop = radius - (proximity * 2.0);
      final double x = centerOffset.dx + radialPop * math.cos(radians);
      final double y = centerOffset.dy + radialPop * math.sin(radians);

      final bool isSelected = i == selectedHour;

      if (isSelected) {
        // Elevated 3D Lime Pill Badge around active hour
        final RRect pill = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, y), width: 66, height: 58),
          const Radius.circular(14),
        );
        canvas.drawRRect(
          pill.shift(const Offset(-2, 5)),
          Paint()
            ..color = AppColors.brandPrimary.withValues(alpha: 0.42)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
        );
        canvas.drawRRect(
          pill,
          Paint()
            ..shader = AppColors.primaryBannerGradient.createShader(pill.outerRect),
        );
        canvas.drawRRect(
          pill,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..color = Colors.white.withValues(alpha: 0.85),
        );
      }

      final double fontSize = isSelected ? 25 : (15 + proximity * 5);
      final Color numColor = isSelected
          ? AppColors.brandContrast
          : Color.lerp(
              AppColors.textSecondary.withValues(alpha: 0.55),
              AppColors.textPrimary,
              proximity,
            )!;

      textPainter.text = TextSpan(
        text: '$i',
        style: TextStyle(
          fontFamily: 'HelveticaNeue',
          fontSize: fontSize,
          fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
          color: numColor,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          x - textPainter.width / 2,
          y - textPainter.height / 2 - (isSelected ? 7 : 4),
        ),
      );

      textPainter.text = TextSpan(
        text: i == 1 ? 'Hour' : 'Hours',
        style: TextStyle(
          fontFamily: 'HelveticaNeue',
          fontSize: isSelected ? 10.5 : 9.5,
          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
          color: isSelected
              ? AppColors.brandContrast.withValues(alpha: 0.85)
              : AppColors.textSecondary.withValues(alpha: 0.65),
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, y + (isSelected ? 11 : 8)),
      );
    }

    // 6. 3D Sculpted Beveled Pointer Wedge at 180° inner rim
    final double arrowX = centerOffset.dx - innerR;
    final double arrowY = centerOffset.dy;

    canvas.save();
    canvas.translate(arrowX, arrowY);

    final Path wedgeShadow = Path()
      ..moveTo(2, -13)
      ..lineTo(-17, 2)
      ..lineTo(2, 16)
      ..close();
    canvas.drawPath(
      wedgeShadow,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    // Top lit facet
    final Path topFacet = Path()
      ..moveTo(0, -14)
      ..lineTo(-18, 0)
      ..lineTo(0, 0)
      ..close();
    canvas.drawPath(topFacet, Paint()..color = const Color(0xFFE7F25E));

    // Bottom shaded facet
    final Path bottomFacet = Path()
      ..moveTo(0, 0)
      ..lineTo(-18, 0)
      ..lineTo(0, 14)
      ..close();
    canvas.drawPath(bottomFacet, Paint()..color = const Color(0xFFBAC832));

    // Contrast center pin inside wedge
    canvas.drawCircle(
      const Offset(-5, 0),
      2.4,
      Paint()..color = AppColors.brandContrast,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant DialPainter oldDelegate) {
    return oldDelegate.ringAngleOffset != ringAngleOffset ||
        oldDelegate.pulseValue != pulseValue ||
        oldDelegate.radius != radius;
  }
}
