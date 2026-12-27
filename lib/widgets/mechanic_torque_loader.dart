import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ob_park/core/theme/app_colors.dart';

/// Phase values for deterministic torque-wrench rendering.
enum TorqueWrenchPhase { idle, pull, refresh, settle }

/// Immutable snapshot driving [TorqueWrenchPainter] with zero internal timers.
@immutable
class TorqueWrenchState {
  final TorqueWrenchPhase phase;

  /// Normalized pull distance (`distance / 140`). May exceed `1.0` under load.
  final double p;

  /// Normalized loading / torqueing story progress (`0.0` to `1.0`).
  final double r;

  /// Normalized settle / closing progress (`0.0` to `1.0`).
  final double settle;

  /// Completed refresh / torque lock count.
  final int refreshes;

  const TorqueWrenchState({
    this.phase = TorqueWrenchPhase.idle,
    this.p = 0.0,
    this.r = 0.0,
    this.settle = 0.0,
    this.refreshes = 0,
  });

  static const TorqueWrenchState locked = TorqueWrenchState(
    phase: TorqueWrenchPhase.refresh,
    p: 1.0,
    r: 1.0,
    settle: 1.0,
    refreshes: 1,
  );
}

/// Pure CustomPainter rendering a top-lit, realistic torque wrench & hex bolt:
/// - Left edge: knurled black polymer grip + brushed chrome torque shaft with
///   Nm calibration window and open/box wrench head.
/// - Right edge: machined steel mounting block holding a rotating hex bolt
///   and an amber -> green status LED (no glow, no emoji).
/// - Story (`r: 0 -> 1`): slides in & seats -> first torque pull + ratchet
///   slip-back -> firmer second pull -> locks at `0.75` with break-click
///   pivot, recoil ripple along the shaft, and amber -> green LED flip.
class TorqueWrenchPainter extends CustomPainter {
  final TorqueWrenchState state;

  const TorqueWrenchPainter({required this.state});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final double w = size.width;
    final double h = size.height;
    final double cy = h * 0.50;
    final double scale = (h / 122.0).clamp(0.68, 1.10);

    canvas.save();
    canvas.clipRect(Offset.zero & size);

    // Soft top-lit recessed workshop track background.
    final bgRect = Offset.zero & size;
    canvas.drawRect(
      bgRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFE7ECE9),
            Color(0xFFF3F6F4),
            Color(0xFFE9EEEC),
          ],
        ).createShader(bgRect),
    );

    // Top shadow lip & bottom divider hairline.
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, 10 * scale),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: 0.08),
            Colors.black.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, 10 * scale)),
    );
    canvas.drawLine(
      Offset(0, h - 0.5),
      Offset(w, h - 0.5),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.08)
        ..strokeWidth = 1.0,
    );

    final k = _computeKinematics(state, w, scale);

    // Right-edge machined steel block + hex bolt + LED.
    final double blockW = 92.0 * scale;
    final double blockH = 68.0 * scale;
    final double blockLeft = w - blockW + k.blockKickX;
    final Offset boltCenter = Offset(blockLeft + 26.0 * scale, cy);

    _drawMountingBlock(
      canvas: canvas,
      left: blockLeft,
      right: w + k.blockKickX,
      cy: cy,
      blockW: blockW,
      blockH: blockH,
      ledMix: k.ledMix,
      scale: scale,
    );

    _drawHexBolt(
      canvas: canvas,
      center: boltCenter,
      rotation: k.boltRotation,
      seatedFraction: k.seatedFraction,
      scale: scale,
    );

    // Torque wrench assembly pivoting/sliding from the left edge.
    _drawTorqueWrench(
      canvas: canvas,
      headCenter: Offset(k.headCenterX, cy + k.headDropY),
      wrenchAngle: k.wrenchAngle,
      scaleProgress: k.scaleProgress,
      rippleProgress: k.rippleProgress,
      scale: scale,
    );

    canvas.restore();
  }

  _TorqueKinematics _computeKinematics(
    TorqueWrenchState s,
    double width,
    double scale,
  ) {
    final double restHeadX = width * 0.48;
    final double targetHeadX = width - (92.0 * scale) + (26.0 * scale);

    double headX = restHeadX;
    double headDropY = 0.0;
    double wrenchAngle = -0.05;
    double boltRotation = 0.0;
    double seatedFraction = 0.0;
    double scaleProgress = 0.0;
    double blockKickX = 0.0;
    double rippleProgress = -1.0;
    double ledMix = 0.0;

    switch (s.phase) {
      case TorqueWrenchPhase.idle:
        headX = restHeadX * 0.88;
        wrenchAngle = -0.07;
        break;

      case TorqueWrenchPhase.pull:
        final double p = s.p.clamp(0.0, 1.35);
        final double eased = _easeOutCubic(p.clamp(0.0, 1.0));
        headX = _lerp(restHeadX * 0.82, targetHeadX, eased);
        wrenchAngle = _lerp(-0.07, 0.04, eased);
        boltRotation = eased * 0.45;
        scaleProgress = eased * 0.7;
        seatedFraction = eased;
        break;

      case TorqueWrenchPhase.refresh:
        final double r = s.r.clamp(0.0, 1.0);
        if (r < 0.24) {
          // Stage 1: wrench slides smoothly onto the hex bolt head.
          final t = _easeOutCubic(r / 0.24);
          headX = _lerp(restHeadX * 0.82, targetHeadX, t);
          wrenchAngle = _lerp(-0.06, 0.0, t);
          seatedFraction = t * 0.35;
        } else if (r < 0.42) {
          // Stage 2: first torque pull — hits resistance & ratchets back.
          final t = (r - 0.24) / 0.18;
          final arch = math.sin(t * math.pi);
          headX = targetHeadX;
          wrenchAngle = arch * 0.11;
          boltRotation = _easeOutCubic(t) * 0.32;
          scaleProgress = arch * 0.45;
          seatedFraction = 0.35 + t * 0.15;
        } else if (r < 0.62) {
          // Stage 3: second firmer pull — scale approaches target torque.
          final t = _easeOutCubic((r - 0.42) / 0.20);
          headX = targetHeadX;
          wrenchAngle = _lerp(0.0, 0.14, t);
          boltRotation = 0.32 + t * 0.55;
          scaleProgress = 0.25 + t * 0.55;
          seatedFraction = 0.50 + t * 0.30;
        } else if (r < 0.75) {
          // Stage 4: final drive pull into lock threshold.
          final t = _easeInCubic((r - 0.62) / 0.13);
          headX = targetHeadX;
          wrenchAngle = _lerp(0.14, 0.19, t);
          boltRotation = 0.87 + t * 0.30;
          scaleProgress = 0.80 + t * 0.20;
          seatedFraction = 0.80 + t * 0.20;
        } else {
          // Stage 5 (0.75+): torque-wrench break-click, recoil ripple, green LED.
          headX = targetHeadX;
          boltRotation = 1.17;
          seatedFraction = 1.0;
          scaleProgress = 1.0;

          final post = (r - 0.75) / 0.25;
          // Break-click snap-back of the handle + subtle damped bounce.
          final snap = _easeOutCubic((post / 0.32).clamp(0.0, 1.0));
          final bounce = math.sin(post * math.pi * 3.0) *
              math.exp(-post * 6.5) *
              0.035;
          wrenchAngle = _lerp(0.19, 0.0, snap) + bounce;
          headDropY = math.sin(post * math.pi * 2.0) *
              math.exp(-post * 7.0) *
              (2.5 * scale);
          blockKickX = math.sin(post * math.pi * 2.5) *
              math.exp(-post * 6.0) *
              (5.0 * scale);
          rippleProgress = (post * 1.35).clamp(0.0, 1.0);
          ledMix = (post / 0.14).clamp(0.0, 1.0);
        }
        break;

      case TorqueWrenchPhase.settle:
        headX = targetHeadX;
        wrenchAngle = 0.0;
        boltRotation = 1.17;
        seatedFraction = 1.0;
        scaleProgress = 1.0;
        ledMix = 1.0;
        break;
    }

    return _TorqueKinematics(
      headCenterX: headX,
      headDropY: headDropY,
      wrenchAngle: wrenchAngle,
      boltRotation: boltRotation,
      seatedFraction: seatedFraction,
      scaleProgress: scaleProgress,
      blockKickX: blockKickX,
      rippleProgress: rippleProgress,
      ledMix: ledMix,
    );
  }

  void _drawMountingBlock({
    required Canvas canvas,
    required double left,
    required double right,
    required double cy,
    required double blockW,
    required double blockH,
    required double ledMix,
    required double scale,
  }) {
    final rect = Rect.fromLTWH(left, cy - blockH * 0.5, blockW, blockH);
    final rrect = RRect.fromRectAndCorners(
      rect,
      topLeft: Radius.circular(12 * scale),
      bottomLeft: Radius.circular(12 * scale),
    );

    // Soft under-shadow.
    canvas.drawRRect(
      rrect.shift(Offset(0, 5 * scale)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.28)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 5.5 * scale),
    );

    // Machined dark steel housing.
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF4B5056),
            Color(0xFF282B2F),
            Color(0xFF15171A),
            Color(0xFF212428),
          ],
          stops: [0.0, 0.22, 0.80, 1.0],
        ).createShader(rect),
    );

    // Subtle machined plate seam + recessed target tick marks.
    canvas.drawLine(
      Offset(rect.left + 10 * scale, rect.top + 1.1),
      Offset(rect.right, rect.top + 1.1),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.34)
        ..strokeWidth = 1.2,
    );

    // Torque calibration plate on the right side of the block.
    final plateRect = Rect.fromCenter(
      center: Offset(left + blockW * 0.62, cy),
      width: 34 * scale,
      height: 36 * scale,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(plateRect, Radius.circular(6 * scale)),
      Paint()..color = const Color(0xFF101214),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(plateRect, Radius.circular(6 * scale)),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.10)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );

    // Engraved "Nm" label inside calibration plate.
    final nmPainter = TextPainter(
      text: TextSpan(
        text: 'Nm',
        style: TextStyle(
          fontFamily: 'HelveticaNeue',
          fontSize: (9.5 * scale).clamp(7.0, 11.0),
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
          color: Colors.white.withValues(alpha: 0.80),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    nmPainter.paint(
      canvas,
      Offset(
        plateRect.center.dx - nmPainter.width * 0.5,
        plateRect.center.dy - nmPainter.height * 0.5,
      ),
    );

    // Status LED (amber -> green, no diffuse glow).
    final ledCenter = Offset(left + blockW - 13.0 * scale, cy);
    final ledRadius = 4.2 * scale;
    final ledColor = Color.lerp(AppColors.warning, AppColors.success, ledMix)!;

    canvas.drawCircle(
      ledCenter,
      ledRadius + 1.6 * scale,
      Paint()..color = const Color(0xFF0A0B0C),
    );
    canvas.drawCircle(ledCenter, ledRadius, Paint()..color = ledColor);
    canvas.drawCircle(
      ledCenter + Offset(-ledRadius * 0.28, -ledRadius * 0.28),
      ledRadius * 0.32,
      Paint()..color = Colors.white.withValues(alpha: 0.65),
    );
  }

  void _drawHexBolt({
    required Canvas canvas,
    required Offset center,
    required double rotation,
    required double seatedFraction,
    required double scale,
  }) {
    // Washer collar beneath the bolt.
    final double washerR = 16.5 * scale;
    canvas.drawCircle(
      center + Offset(0, 1.5 * scale),
      washerR,
      Paint()..color = Colors.black.withValues(alpha: 0.35),
    );
    canvas.drawCircle(
      center,
      washerR,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF9EA6AE), Color(0xFF5D646B)],
        ).createShader(Rect.fromCircle(center: center, radius: washerR)),
    );

    // Rotating 6-sided hex head.
    final double hexR = (13.0 - seatedFraction * 0.6) * scale;
    final hexPath = Path();
    for (int i = 0; i < 6; i++) {
      final angle = rotation + (i * math.pi / 3.0);
      final pt = center + Offset(math.cos(angle) * hexR, math.sin(angle) * hexR);
      if (i == 0) {
        hexPath.moveTo(pt.dx, pt.dy);
      } else {
        hexPath.lineTo(pt.dx, pt.dy);
      }
    }
    hexPath.close();

    canvas.drawPath(
      hexPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFF3F6F8),
            Color(0xFFC8CFD5),
            Color(0xFF8C959E),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: hexR)),
    );
    canvas.drawPath(
      hexPath,
      Paint()
        ..color = const Color(0xFF43484E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0 * scale,
    );

    // Inner socket recess circle.
    canvas.drawCircle(
      center,
      hexR * 0.42,
      Paint()..color = const Color(0xFF697179).withValues(alpha: 0.45),
    );
  }

  void _drawTorqueWrench({
    required Canvas canvas,
    required Offset headCenter,
    required double wrenchAngle,
    required double scaleProgress,
    required double rippleProgress,
    required double scale,
  }) {
    canvas.save();
    canvas.translate(headCenter.dx, headCenter.dy);
    canvas.rotate(wrenchAngle);

    final double shaftH = 18.0 * scale;
    final double gripH = 30.0 * scale;
    final double headOuterR = 20.0 * scale;
    final double headInnerR = 11.5 * scale;

    // Extend shaft cleanly off the left edge so no gap ever appears.
    final double shaftLeft = -headCenter.dx - 40.0;
    final double gripRight = -98.0 * scale;
    final double shaftRight = -headOuterR + 4.0 * scale;

    // 1. Cast shadow under wrench head & shaft.
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.22)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4.5 * scale);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(shaftLeft, -shaftH * 0.5 + 4 * scale, 0, shaftH * 0.5 + 4 * scale),
        Radius.circular(4 * scale),
      ),
      shadowPaint,
    );
    canvas.drawCircle(Offset(0, 4 * scale), headOuterR, shadowPaint);

    // 2. Brushed chrome steel shaft.
    final shaftRect = Rect.fromLTRB(shaftLeft, -shaftH * 0.5, shaftRight, shaftH * 0.5);
    canvas.drawRect(
      shaftRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFF4F7F9),
            Color(0xFFD0D6DC),
            Color(0xFF98A1AA),
            Color(0xFFBFC6CD),
          ],
          stops: [0.0, 0.25, 0.72, 1.0],
        ).createShader(shaftRect),
    );

    // Top specular edge highlight along chrome shaft.
    canvas.drawLine(
      Offset(shaftLeft, shaftRect.top + 1.0),
      Offset(shaftRight, shaftRect.top + 1.0),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..strokeWidth = 1.2,
    );

    // Travelling metallic click ripple along shaft (from right to left).
    if (rippleProgress >= 0.0 && rippleProgress < 1.0) {
      final double rippleX = _lerp(shaftRight, gripRight, rippleProgress);
      final double sheenW = 32.0 * scale;
      final sheenRect = Rect.fromLTWH(
        rippleX - sheenW * 0.5,
        shaftRect.top,
        sheenW,
        shaftH,
      );
      canvas.drawRect(
        sheenRect,
        Paint()
          ..shader = LinearGradient(
            colors: [
              Colors.white.withValues(alpha: 0.0),
              Colors.white.withValues(alpha: 0.55 * (1.0 - rippleProgress)),
              Colors.white.withValues(alpha: 0.0),
            ],
          ).createShader(sheenRect),
      );
    }

    // 3. Recessed torque gauge window on the chrome shaft.
    final double gaugeW = 46.0 * scale;
    final double gaugeH = 9.0 * scale;
    final gaugeRect = Rect.fromCenter(
      center: Offset(-58.0 * scale, 0),
      width: gaugeW,
      height: gaugeH,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(gaugeRect, Radius.circular(3 * scale)),
      Paint()..color = const Color(0xFF1A1D20),
    );
    // Gauge tick marks + moving indicator needle.
    final tickPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..strokeWidth = 1.0;
    for (int i = 1; i <= 5; i++) {
      final tx = gaugeRect.left + (gaugeW / 6.0) * i;
      canvas.drawLine(
        Offset(tx, gaugeRect.top + 2 * scale),
        Offset(tx, gaugeRect.bottom - 2 * scale),
        tickPaint,
      );
    }
    final needleX = _lerp(
      gaugeRect.left + 5 * scale,
      gaugeRect.right - 5 * scale,
      scaleProgress.clamp(0.0, 1.0),
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(needleX, 0),
        width: 3.0 * scale,
        height: gaugeH - 2.0 * scale,
      ),
      Paint()
        ..color = scaleProgress >= 0.98
            ? AppColors.success
            : AppColors.brandPrimary,
    );

    // 4. Knurled black polymer handle extending from the left edge.
    final gripRect = Rect.fromLTRB(shaftLeft, -gripH * 0.5, gripRight, gripH * 0.5);
    final gripRRect = RRect.fromRectAndCorners(
      gripRect,
      topRight: Radius.circular(8 * scale),
      bottomRight: Radius.circular(8 * scale),
    );
    canvas.drawRRect(
      gripRRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF43474D),
            Color(0xFF222428),
            Color(0xFF131417),
            Color(0xFF1D1F22),
          ],
          stops: [0.0, 0.24, 0.78, 1.0],
        ).createShader(gripRect),
    );
    // Top highlight on grip.
    canvas.drawLine(
      Offset(shaftLeft, gripRect.top + 1.1),
      Offset(gripRight - 6 * scale, gripRect.top + 1.1),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.28)
        ..strokeWidth = 1.1,
    );
    // Tactile grip ribs near the collar.
    for (int i = 0; i < 4; i++) {
      final rx = gripRight - (14.0 + i * 10.0) * scale;
      if (rx < shaftLeft + 10) break;
      canvas.drawLine(
        Offset(rx, gripRect.top + 5 * scale),
        Offset(rx, gripRect.bottom - 5 * scale),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.42)
          ..strokeWidth = 1.4 * scale,
      );
      canvas.drawLine(
        Offset(rx + 1.6 * scale, gripRect.top + 5 * scale),
        Offset(rx + 1.6 * scale, gripRect.bottom - 5 * scale),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.08)
          ..strokeWidth = 1.2 * scale,
      );
    }

    // 5. Ring/box wrench head encircling the hex bolt (even-odd cutout).
    final headPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(Rect.fromCircle(center: Offset.zero, radius: headOuterR))
      ..addOval(Rect.fromCircle(center: Offset.zero, radius: headInnerR));

    canvas.drawPath(
      headPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFF5F8FA),
            Color(0xFFCDD3D9),
            Color(0xFF8C959E),
            Color(0xFFB5BDC4),
          ],
          stops: [0.0, 0.28, 0.74, 1.0],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: headOuterR)),
    );
    canvas.drawPath(
      headPath,
      Paint()
        ..color = const Color(0xFF565E66).withValues(alpha: 0.70)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0 * scale,
    );

    canvas.restore();
  }

  double _lerp(double a, double b, double t) => a + (b - a) * t;
  double _easeOutCubic(double t) => 1.0 - math.pow(1.0 - t, 3).toDouble();
  double _easeInCubic(double t) => t * t * t;

  @override
  bool shouldRepaint(covariant TorqueWrenchPainter oldDelegate) {
    return oldDelegate.state != state;
  }
}

class _TorqueKinematics {
  final double headCenterX;
  final double headDropY;
  final double wrenchAngle;
  final double boltRotation;
  final double seatedFraction;
  final double scaleProgress;
  final double blockKickX;
  final double rippleProgress;
  final double ledMix;

  const _TorqueKinematics({
    required this.headCenterX,
    required this.headDropY,
    required this.wrenchAngle,
    required this.boltRotation,
    required this.seatedFraction,
    required this.scaleProgress,
    required this.blockKickX,
    required this.rippleProgress,
    required this.ledMix,
  });
}

/// One-shot edge-to-edge Torque Wrench header strip shown when a
/// **Book Mechanic** job starts (`IN_PROGRESS`).
///
/// Holds briefly after locking at `r = 1.0`, then smoothly collapses upward
/// in `0.44s` and stops repainting completely.
class MechanicTorqueHeader extends StatefulWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final double stripHeight;
  final bool showMetaBar;
  final bool playOnMount;
  final bool autoDismiss;
  final Duration dismissDelay;
  final VoidCallback? onDismissed;
  final String? onceKey;

  const MechanicTorqueHeader({
    super.key,
    this.title = 'Torque locked, repair started',
    this.subtitle,
    this.onTap,
    this.stripHeight = 64.0,
    this.showMetaBar = true,
    this.playOnMount = true,
    this.autoDismiss = true,
    this.dismissDelay = const Duration(milliseconds: 1100),
    this.onDismissed,
    this.onceKey,
  });

  static final Set<String> _playedKeys = <String>{};

  static bool hasPlayed(String key) => _playedKeys.contains(key);

  static void markPlayed(String key) => _playedKeys.add(key);

  static void resetPlayed() => _playedKeys.clear();

  @override
  State<MechanicTorqueHeader> createState() => _MechanicTorqueHeaderState();
}

class _MechanicTorqueHeaderState extends State<MechanicTorqueHeader>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final AnimationController _dismissController;
  bool _clickHapticFired = false;
  bool _dismissScheduled = false;
  bool _isDismissed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
      value: widget.playOnMount ? 0.0 : 1.0,
    )
      ..addListener(_onTick)
      ..addStatusListener(_onStatus);

    _dismissController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 440),
      value: 0.0,
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          if (widget.onceKey != null) {
            MechanicTorqueHeader.markPlayed(widget.onceKey!);
          }
          setState(() => _isDismissed = true);
          widget.onDismissed?.call();
        }
      });

    if (widget.playOnMount) {
      _controller.forward();
    } else {
      _clickHapticFired = true;
    }
  }

  void _onTick() {
    if (!_clickHapticFired && _controller.value >= 0.75) {
      _clickHapticFired = true;
      HapticFeedback.mediumImpact();
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed &&
        widget.autoDismiss &&
        !_dismissScheduled) {
      _dismissScheduled = true;
      Future<void>.delayed(widget.dismissDelay, () {
        if (!mounted || _isDismissed) return;
        _dismissController.forward();
      });
    }
  }

  void replay() {
    _clickHapticFired = false;
    _dismissScheduled = false;
    if (_isDismissed) {
      setState(() => _isDismissed = false);
    }
    _dismissController.value = 0.0;
    _controller.forward(from: 0.0);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTick);
    _controller.removeStatusListener(_onStatus);
    _controller.dispose();
    _dismissController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isDismissed) return const SizedBox.shrink();

    final child = Material(
      color: const Color(0xFFF3F6F4),
      elevation: 0,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RepaintBoundary(
            child: SizedBox(
              width: double.infinity,
              height: widget.stripHeight,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  return CustomPaint(
                    painter: TorqueWrenchPainter(
                      state: TorqueWrenchState(
                        phase: TorqueWrenchPhase.refresh,
                        p: 1.0,
                        r: _controller.value,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          if (widget.showMetaBar)
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final bool locked = _controller.value >= 0.75;
                final statusColor =
                    locked ? AppColors.success : AppColors.warning;
                final label =
                    locked ? widget.title : 'Setting up your mechanic...';
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.94),
                    border: Border(
                      bottom: BorderSide(
                        color: AppColors.textPrimary.withValues(alpha: 0.08),
                        width: 1,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            if (widget.subtitle != null &&
                                widget.subtitle!.trim().isNotEmpty)
                              Text(
                                widget.subtitle!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (widget.onTap != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryBannerGradient,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'Track',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.brandContrast,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );

    final interactive = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap ?? replay,
      child: child,
    );

    if (!widget.autoDismiss) return interactive;

    final dismissCurve = CurvedAnimation(
      parent: _dismissController,
      curve: Curves.easeOutCubic,
    );

    return AnimatedBuilder(
      animation: dismissCurve,
      builder: (context, childWidget) {
        final double t = dismissCurve.value;
        return ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: (1.0 - t).clamp(0.0, 1.0),
            child: Opacity(
              opacity: (1.0 - t * 1.15).clamp(0.0, 1.0),
              child: childWidget,
            ),
          ),
        );
      },
      child: interactive,
    );
  }
}
