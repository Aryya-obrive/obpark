import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ob_park/core/theme/app_colors.dart';

/// Phase values for deterministic seat-belt rendering.
enum SeatBeltPhase { idle, pull, refresh, settle }

/// Immutable snapshot driving [SeatBeltPainter] with zero internal timers.
@immutable
class SeatBeltState {
  final SeatBeltPhase phase;

  /// Normalized pull distance (`distance / 140`). May exceed `1.0` under strain.
  final double p;

  /// Normalized loading / buckling story progress (`0.0` to `1.0`).
  final double r;

  /// Normalized settle / closing progress (`0.0` to `1.0`).
  final double settle;

  /// Completed refresh / latch count.
  final int refreshes;

  /// Whether inertia lock engaged due to a fast yank (> ~2400 pt/s).
  final bool locked;

  const SeatBeltState({
    this.phase = SeatBeltPhase.idle,
    this.p = 0.0,
    this.r = 0.0,
    this.settle = 0.0,
    this.refreshes = 0,
    this.locked = false,
  });

  /// Fully latched resting state used after the buckle-in animation finishes.
  static const SeatBeltState latched = SeatBeltState(
    phase: SeatBeltPhase.refresh,
    p: 1.0,
    r: 1.0,
    settle: 1.0,
    refreshes: 1,
  );
}

/// Pure CustomPainter rendering a top-lit, realistic car seat belt:
/// - Left edge: 44pt-scaled black woven webbing strap with travelling ribs,
///   molded plastic grip, and brushed steel tongue with a square latch hole.
/// - Right edge: black plastic buckle housing with recessed red PRESS button
///   and amber -> green status LED.
/// - Loading story (`r: 0 -> 1`): slides out -> catches & slips back ->
///   retries -> latches at `0.75` with buckle kick, strap ripple, and LED flip.
class SeatBeltPainter extends CustomPainter {
  final SeatBeltState state;

  const SeatBeltPainter({required this.state});

  static const double _strapBaseHeight = 44.0;
  static const double _strapMinHeight = 32.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final double w = size.width;
    final double h = size.height;
    final double cy = h * 0.50;

    // Scale strap height proportionally when rendered inside a compact header.
    final double scale = (h / 122.0).clamp(0.70, 1.10);
    final double strapH =
        (_strapBaseHeight * scale).clamp(_strapMinHeight, _strapBaseHeight);

    // Clip cleanly to the uncovered strip so nothing spills over the title.
    canvas.save();
    canvas.clipRect(Offset.zero & size);

    // Soft top-lit recessed track background inside the strip.
    final bgRect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFE7ECE9),
          Color(0xFFF3F6F4),
          Color(0xFFE9EEEC),
        ],
      ).createShader(bgRect);
    canvas.drawRect(bgRect, bgPaint);

    // Subtle top shadow lip & bottom divider hairline (no glow).
    final topLip = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.black.withValues(alpha: 0.08),
          Colors.black.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, 10 * scale));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, 10 * scale), topLip);

    canvas.drawLine(
      Offset(0, h - 0.5),
      Offset(w, h - 0.5),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.08)
        ..strokeWidth = 1.0,
    );

    // Resolve normalized motion parameters from state numbers alone.
    final _BeltKinematics k = _computeKinematics(state, w, scale);

    // Buckle geometry anchored at the right edge (+ recoil kick at click).
    final double buckleW = 88.0 * scale;
    final double buckleH = 66.0 * scale;
    final double buckleRight = w + k.buckleKickX;
    final double buckleLeft = buckleRight - buckleW;

    // Strap anchor at left edge housing lip.
    final double anchorSlotW = 14.0 * scale;
    final double strapStartX = anchorSlotW * 0.4;

    // 1. Draw subtle left-edge belt guide bezel.
    _drawLeftGuideBezel(canvas, h, cy, strapH, anchorSlotW, scale);

    // 2. Draw woven webbing strap (with slack droop, travelling ribs, and ripple).
    final double tongueBaseX = k.tongueTipX - (48.0 * scale);
    final double gripW = 46.0 * scale;
    final double gripX = tongueBaseX - gripW + (6.0 * scale);

    _drawWebbingStrap(
      canvas: canvas,
      startX: strapStartX,
      endX: gripX + 8.0 * scale,
      cy: cy,
      strapH: strapH,
      slack: k.slack,
      ribShift: k.ribShift,
      rippleProgress: k.rippleProgress,
      strain: k.strain,
      scale: scale,
    );

    // 3. Draw steel tongue (slides into the buckle mouth behind the housing).
    _drawSteelTongue(
      canvas: canvas,
      tipX: k.tongueTipX,
      cy: cy,
      strapH: strapH,
      insertFraction: k.insertFraction,
      scale: scale,
    );

    // 4. Draw molded black plastic grip collar holding the tongue.
    _drawPlasticGrip(
      canvas: canvas,
      left: gripX,
      cy: cy,
      gripW: gripW,
      strapH: strapH,
      scale: scale,
    );

    // 5. Draw right-edge buckle housing, red PRESS button, and amber->green LED.
    _drawBuckleHousing(
      canvas: canvas,
      left: buckleLeft,
      right: buckleRight,
      cy: cy,
      buckleW: buckleW,
      buckleH: buckleH,
      ledMix: k.ledMix,
      buttonPress: k.buttonPress,
      scale: scale,
    );

    canvas.restore();
  }

  _BeltKinematics _computeKinematics(
    SeatBeltState s,
    double width,
    double scale,
  ) {
    final double buckleMouthX = width - (80.0 * scale);
    final double restTipX = width * 0.42;
    final double latchedTipX = buckleMouthX + (26.0 * scale);

    double tipX = restTipX;
    double slack = 0.0;
    double strain = 0.0;
    double buckleKickX = 0.0;
    double rippleProgress = -1.0;
    double ledMix = 0.0;
    double buttonPress = 0.0;

    switch (s.phase) {
      case SeatBeltPhase.idle:
        tipX = restTipX * 0.85;
        slack = 1.0;
        break;

      case SeatBeltPhase.pull:
        final double p = s.p.clamp(0.0, 1.35);
        final double eased = _easeOutCubic(p.clamp(0.0, 1.0));
        tipX = _lerp(restTipX * 0.72, buckleMouthX - (8.0 * scale), eased);
        slack = (1.0 - p * 1.15).clamp(0.0, 1.0);
        strain = (p - 1.0).clamp(0.0, 0.35);
        if (s.locked) {
          // Slight rigid shudder offset when inertia lock triggers.
          tipX -= 3.0 * scale;
          strain = 0.25;
        }
        break;

      case SeatBeltPhase.refresh:
        final double r = s.r.clamp(0.0, 1.0);
        if (r < 0.24) {
          // Stage 1: tongue approaches buckle slot smoothly.
          final t = _easeOutCubic(r / 0.24);
          tipX = _lerp(restTipX * 0.78, buckleMouthX - (2.0 * scale), t);
          slack = (1.0 - t) * 0.85;
        } else if (r < 0.42) {
          // Stage 2: catches near the mouth and slips back slightly.
          final t = (r - 0.24) / 0.18;
          final bump = math.sin(t * math.pi);
          tipX = _lerp(
            buckleMouthX - (2.0 * scale),
            buckleMouthX - (34.0 * scale),
            _easeInOutCubic(t),
          );
          slack = bump * 0.32;
        } else if (r < 0.62) {
          // Stage 3: retries with firm steady tension.
          final t = _easeOutCubic((r - 0.42) / 0.20);
          tipX = _lerp(
            buckleMouthX - (34.0 * scale),
            buckleMouthX + (4.0 * scale),
            t,
          );
          slack = (1.0 - t) * 0.25;
          strain = t * 0.08;
        } else if (r < 0.75) {
          // Stage 4: tongue drives cleanly into the buckle latch.
          final t = _easeInCubic((r - 0.62) / 0.13);
          tipX = _lerp(buckleMouthX + (4.0 * scale), latchedTipX, t);
          slack = 0.0;
          strain = 0.08 + t * 0.14;
        } else {
          // Stage 5 (0.75+): click, buckle kick, single ripple, green LED.
          tipX = latchedTipX;
          slack = 0.0;
          final post = (r - 0.75) / 0.25;
          // Sharp damped recoil kick right at 0.75.
          buckleKickX = math.sin(post * math.pi * 2.5) *
              math.exp(-post * 6.0) *
              (6.5 * scale);
          // Single tension ripple travelling from buckle back along strap.
          rippleProgress = (post * 1.35).clamp(0.0, 1.0);
          // Crisp amber -> green LED transition right after click.
          ledMix = (post / 0.14).clamp(0.0, 1.0);
          // Subtle physical twitch of the red PRESS button during latch.
          buttonPress = math.sin((post / 0.22).clamp(0.0, 1.0) * math.pi) * 0.5;
          strain = (1.0 - post) * 0.12;
        }
        break;

      case SeatBeltPhase.settle:
        tipX = latchedTipX;
        slack = 0.0;
        ledMix = 1.0;
        break;
    }

    final double insertFraction =
        ((tipX - buckleMouthX) / (26.0 * scale)).clamp(0.0, 1.0);
    final double ribShift = tipX - restTipX * 0.72;

    return _BeltKinematics(
      tongueTipX: tipX,
      slack: slack,
      strain: strain,
      ribShift: ribShift,
      buckleKickX: buckleKickX,
      rippleProgress: rippleProgress,
      ledMix: ledMix,
      buttonPress: buttonPress,
      insertFraction: insertFraction,
    );
  }

  void _drawLeftGuideBezel(
    Canvas canvas,
    double h,
    double cy,
    double strapH,
    double bezelW,
    double scale,
  ) {
    final rect = Rect.fromCenter(
      center: Offset(bezelW * 0.25, cy),
      width: bezelW,
      height: strapH + 22 * scale,
    );
    final rrect = RRect.fromRectAndCorners(
      rect,
      topRight: Radius.circular(6 * scale),
      bottomRight: Radius.circular(6 * scale),
    );

    canvas.drawRRect(
      rrect.shift(Offset(1.5 * scale, 2.5 * scale)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.18)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3 * scale),
    );

    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF3E4246),
            Color(0xFF1E2022),
            Color(0xFF111214),
          ],
        ).createShader(rect),
    );

    // Thin top highlight edge.
    canvas.drawLine(
      Offset(0, rect.top + 1.0),
      Offset(rect.right - 3 * scale, rect.top + 1.0),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.22)
        ..strokeWidth = 1.0,
    );
  }

  void _drawWebbingStrap({
    required Canvas canvas,
    required double startX,
    required double endX,
    required double cy,
    required double strapH,
    required double slack,
    required double ribShift,
    required double rippleProgress,
    required double strain,
    required double scale,
  }) {
    final double len = endX - startX;
    if (len <= 2) return;

    final double effectiveH = strapH * (1.0 - strain * 0.08);
    final double halfH = effectiveH * 0.5;
    final double droop = slack * 10.0 * scale;

    double waveY(double u) {
      double y = math.sin(u * math.pi) * droop;
      if (rippleProgress >= 0.0 && rippleProgress < 1.0) {
        // Ripple originates at right (u=1) and travels left toward (u=0).
        final double centerU = 1.0 - rippleProgress;
        final double dist = (u - centerU) / 0.14;
        if (dist.abs() < 1.0) {
          final double env = (1.0 - dist * dist) * (1.0 - rippleProgress);
          y += math.sin(dist * math.pi) * 4.5 * scale * env;
        }
      }
      return y;
    }

    const int segments = 28;
    final topPts = <Offset>[];
    final botPts = <Offset>[];
    for (int i = 0; i <= segments; i++) {
      final u = i / segments;
      final x = startX + len * u;
      final yMid = cy + waveY(u);
      topPts.add(Offset(x, yMid - halfH));
      botPts.add(Offset(x, yMid + halfH));
    }

    final strapPath = Path()..moveTo(topPts.first.dx, topPts.first.dy);
    for (int i = 1; i < topPts.length; i++) {
      strapPath.lineTo(topPts[i].dx, topPts[i].dy);
    }
    for (int i = botPts.length - 1; i >= 0; i--) {
      strapPath.lineTo(botPts[i].dx, botPts[i].dy);
    }
    strapPath.close();

    // Soft cast shadow underneath the webbing.
    canvas.save();
    canvas.translate(0, (4.5 + droop * 0.35) * scale);
    canvas.drawPath(
      strapPath,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.22)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4.5 * scale),
    );
    canvas.restore();

    // Base woven black webbing lit from above.
    final strapBounds = Rect.fromLTWH(
      startX,
      cy - halfH - 8 * scale,
      len,
      effectiveH + droop + 16 * scale,
    );
    canvas.drawPath(
      strapPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF3A3C40),
            Color(0xFF202225),
            Color(0xFF141517),
            Color(0xFF1C1E20),
          ],
          stops: [0.0, 0.24, 0.78, 1.0],
        ).createShader(strapBounds),
    );

    // Clip woven ribs & edge stitching inside the strap path.
    canvas.save();
    canvas.clipPath(strapPath);

    // Travelling diagonal woven ribs anchored to the pulled strap coordinate.
    final double ribSpacing = 7.0 * scale;
    final double phase = ((ribShift % ribSpacing) + ribSpacing) % ribSpacing;
    final ribPaintLight = Paint()
      ..color = Colors.white.withValues(alpha: 0.055)
      ..strokeWidth = 1.6 * scale;
    final ribPaintDark = Paint()
      ..color = Colors.black.withValues(alpha: 0.28)
      ..strokeWidth = 1.2 * scale;

    for (double x = startX - effectiveH + phase; x < endX + effectiveH; x += ribSpacing) {
      canvas.drawLine(
        Offset(x, cy - halfH - 12 * scale),
        Offset(x + effectiveH * 0.42, cy + halfH + 22 * scale),
        ribPaintDark,
      );
      canvas.drawLine(
        Offset(x + 2.0 * scale, cy - halfH - 12 * scale),
        Offset(x + 2.0 * scale + effectiveH * 0.42, cy + halfH + 22 * scale),
        ribPaintLight,
      );
    }

    // Subtle specular sheen along the travelling ripple crest.
    if (rippleProgress >= 0.0 && rippleProgress < 1.0) {
      final rippleX = startX + len * (1.0 - rippleProgress);
      final sheenW = 28.0 * scale;
      final sheenRect =
          Rect.fromLTWH(rippleX - sheenW * 0.5, cy - halfH - 10, sheenW, effectiveH + 20);
      canvas.drawRect(
        sheenRect,
        Paint()
          ..shader = LinearGradient(
            colors: [
              Colors.white.withValues(alpha: 0.0),
              Colors.white.withValues(alpha: 0.14 * (1.0 - rippleProgress)),
              Colors.white.withValues(alpha: 0.0),
            ],
          ).createShader(sheenRect),
      );
    }

    // Woven selvedge edge stitching bands (top & bottom).
    final selvedgePaint = Paint()
      ..color = const Color(0xFF474A4F).withValues(alpha: 0.55)
      ..strokeWidth = 1.6 * scale
      ..style = PaintingStyle.stroke;

    final topStitch = Path()..moveTo(topPts.first.dx, topPts.first.dy + 3.2 * scale);
    final botStitch = Path()..moveTo(botPts.first.dx, botPts.first.dy - 3.2 * scale);
    for (int i = 1; i < topPts.length; i++) {
      topStitch.lineTo(topPts[i].dx, topPts[i].dy + 3.2 * scale);
      botStitch.lineTo(botPts[i].dx, botPts[i].dy - 3.2 * scale);
    }
    canvas.drawPath(topStitch, selvedgePaint);
    canvas.drawPath(botStitch, selvedgePaint);

    // Thin top edge highlight for top-lit realism.
    final topHighlight = Path()..moveTo(topPts.first.dx, topPts.first.dy + 0.8);
    for (int i = 1; i < topPts.length; i++) {
      topHighlight.lineTo(topPts[i].dx, topPts[i].dy + 0.8);
    }
    canvas.drawPath(
      topHighlight,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.22)
        ..strokeWidth = 1.1
        ..style = PaintingStyle.stroke,
    );

    canvas.restore();
  }

  void _drawSteelTongue({
    required Canvas canvas,
    required double tipX,
    required double cy,
    required double strapH,
    required double insertFraction,
    required double scale,
  }) {
    final double tongueLen = 48.0 * scale;
    final double tongueH = strapH * 0.62;
    final double left = tipX - tongueLen;
    final double top = cy - tongueH * 0.5;
    final rect = Rect.fromLTWH(left, top, tongueLen, tongueH);
    final rrect = RRect.fromRectAndCorners(
      rect,
      topRight: Radius.circular(5 * scale),
      bottomRight: Radius.circular(5 * scale),
    );

    // Square latch hole cut cleanly out of the brushed steel blade.
    final double holeSize = tongueH * 0.48;
    final holeRect = Rect.fromCenter(
      center: Offset(tipX - 18.0 * scale, cy),
      width: holeSize * 1.05,
      height: holeSize,
    );
    final bladePath = Path()
      ..fillType = PathFillType.evenOdd
      ..addRRect(rrect)
      ..addRRect(RRect.fromRectAndRadius(holeRect, Radius.circular(2.5 * scale)));

    // Soft cast shadow.
    canvas.save();
    canvas.translate(0, 3.5 * scale);
    canvas.drawPath(
      bladePath,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.20 * (1.0 - insertFraction * 0.5))
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3 * scale),
    );
    canvas.restore();

    // Brushed steel gradient lit from above.
    canvas.drawPath(
      bladePath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFF2F5F7),
            Color(0xFFCDD3D8),
            Color(0xFF9AA3AB),
            Color(0xFFB8C0C7),
          ],
          stops: [0.0, 0.28, 0.72, 1.0],
        ).createShader(rect),
    );

    // Crisp metal bevel stroke and top highlight.
    canvas.drawPath(
      bladePath,
      Paint()
        ..color = const Color(0xFF5D646B).withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9 * scale,
    );
    canvas.drawLine(
      Offset(left + 2 * scale, top + 1.0),
      Offset(tipX - 4 * scale, top + 1.0),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.72)
        ..strokeWidth = 1.1,
    );
  }

  void _drawPlasticGrip({
    required Canvas canvas,
    required double left,
    required double cy,
    required double gripW,
    required double strapH,
    required double scale,
  }) {
    final double gripH = strapH + 14.0 * scale;
    final rect = Rect.fromCenter(
      center: Offset(left + gripW * 0.5, cy),
      width: gripW,
      height: gripH,
    );
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(8 * scale));

    // Soft under-shadow.
    canvas.drawRRect(
      rrect.shift(Offset(0, 4.0 * scale)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.26)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4.5 * scale),
    );

    // Molded dark polymer body.
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF42454A),
            Color(0xFF232528),
            Color(0xFF141517),
            Color(0xFF1F2124),
          ],
          stops: [0.0, 0.25, 0.78, 1.0],
        ).createShader(rect),
    );

    // Tactile grip ribs.
    final ribPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1.4 * scale;
    final ribDark = Paint()
      ..color = Colors.black.withValues(alpha: 0.40)
      ..strokeWidth = 1.2 * scale;
    for (int i = 0; i < 3; i++) {
      final rx = left + (13.0 + i * 9.0) * scale;
      canvas.drawLine(
        Offset(rx, rect.top + 8 * scale),
        Offset(rx, rect.bottom - 8 * scale),
        ribDark,
      );
      canvas.drawLine(
        Offset(rx + 1.5 * scale, rect.top + 8 * scale),
        Offset(rx + 1.5 * scale, rect.bottom - 8 * scale),
        ribPaint,
      );
    }

    // Thin top highlight edge.
    canvas.drawLine(
      Offset(rect.left + 7 * scale, rect.top + 1.1),
      Offset(rect.right - 7 * scale, rect.top + 1.1),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.30)
        ..strokeWidth = 1.1,
    );
  }

  void _drawBuckleHousing({
    required Canvas canvas,
    required double left,
    required double right,
    required double cy,
    required double buckleW,
    required double buckleH,
    required double ledMix,
    required double buttonPress,
    required double scale,
  }) {
    final rect = Rect.fromLTWH(left, cy - buckleH * 0.5, buckleW, buckleH);
    final rrect = RRect.fromRectAndCorners(
      rect,
      topLeft: Radius.circular(12 * scale),
      bottomLeft: Radius.circular(12 * scale),
    );

    // Grounded shadow beneath the buckle.
    canvas.drawRRect(
      rrect.shift(Offset(0, 5.0 * scale)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.28)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 5.5 * scale),
    );

    // Housing molded body.
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF474B50),
            Color(0xFF232629),
            Color(0xFF131517),
            Color(0xFF1E2023),
          ],
          stops: [0.0, 0.22, 0.80, 1.0],
        ).createShader(rect),
    );

    // Dark recessed insertion mouth on the left edge of the buckle.
    final mouthRect = Rect.fromCenter(
      center: Offset(left + 2.5 * scale, cy),
      width: 6.0 * scale,
      height: buckleH * 0.50,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(mouthRect, Radius.circular(2 * scale)),
      Paint()..color = const Color(0xFF090A0B),
    );

    // Top specular bevel edge.
    canvas.drawLine(
      Offset(rect.left + 10 * scale, rect.top + 1.1),
      Offset(rect.right, rect.top + 1.1),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.32)
        ..strokeWidth = 1.2,
    );

    // Red PRESS button recessed in the center of the buckle.
    final double pressShift = buttonPress * 1.6 * scale;
    final btnRect = Rect.fromCenter(
      center: Offset(left + buckleW * 0.44 + pressShift, cy),
      width: 44.0 * scale,
      height: 36.0 * scale,
    );
    final btnRRect =
        RRect.fromRectAndRadius(btnRect, Radius.circular(6 * scale));

    // Recessed bezel cavity.
    canvas.drawRRect(
      RRect.fromRectAndRadius(btnRect.inflate(2.2 * scale), Radius.circular(7.5 * scale)),
      Paint()..color = const Color(0xFF0C0D0F),
    );

    // Red button top-lit gradient.
    canvas.drawRRect(
      btnRRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFE9534C),
            Color(0xFFD23731),
            Color(0xFFA92622),
          ],
        ).createShader(btnRect),
    );

    // Button top highlight edge.
    canvas.drawLine(
      Offset(btnRect.left + 5 * scale, btnRect.top + 1.0),
      Offset(btnRect.right - 5 * scale, btnRect.top + 1.0),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.38)
        ..strokeWidth = 1.0,
    );

    // Crisp embossed "PRESS" label on the red button.
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'PRESS',
        style: TextStyle(
          fontFamily: 'HelveticaNeue',
          fontSize: (9.2 * scale).clamp(7.0, 10.5),
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
          color: Colors.white.withValues(alpha: 0.92),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(
        btnRect.center.dx - textPainter.width * 0.5,
        btnRect.center.dy - textPainter.height * 0.5,
      ),
    );

    // Small status LED indicator (amber -> green, NO diffuse glow behind it).
    final ledCenter = Offset(left + buckleW - 14.0 * scale, cy);
    final ledRadius = 4.2 * scale;
    final ledColor = Color.lerp(
      AppColors.warning, // Amber #E99A35
      AppColors.success, // Green #23865A
      ledMix,
    )!;

    // Dark lens bezel.
    canvas.drawCircle(
      ledCenter,
      ledRadius + 1.6 * scale,
      Paint()..color = const Color(0xFF0A0B0C),
    );
    // Solid indicator lens.
    canvas.drawCircle(ledCenter, ledRadius, Paint()..color = ledColor);
    // Small top specular dot inside lens.
    canvas.drawCircle(
      ledCenter + Offset(-ledRadius * 0.28, -ledRadius * 0.28),
      ledRadius * 0.32,
      Paint()..color = Colors.white.withValues(alpha: 0.65),
    );
  }

  double _lerp(double a, double b, double t) => a + (b - a) * t;
  double _easeOutCubic(double t) => 1.0 - math.pow(1.0 - t, 3).toDouble();
  double _easeInCubic(double t) => t * t * t;
  double _easeInOutCubic(double t) => t < 0.5
      ? 4.0 * t * t * t
      : 1.0 - math.pow(-2.0 * t + 2.0, 3).toDouble() / 2.0;

  @override
  bool shouldRepaint(covariant SeatBeltPainter oldDelegate) {
    return oldDelegate.state != state;
  }
}

class _BeltKinematics {
  final double tongueTipX;
  final double slack;
  final double strain;
  final double ribShift;
  final double buckleKickX;
  final double rippleProgress;
  final double ledMix;
  final double buttonPress;
  final double insertFraction;

  const _BeltKinematics({
    required this.tongueTipX,
    required this.slack,
    required this.strain,
    required this.ribShift,
    required this.buckleKickX,
    required this.rippleProgress,
    required this.ledMix,
    required this.buttonPress,
    required this.insertFraction,
  });
}

/// Interactive/auto-playing edge-to-edge seat belt strip used when a
/// **Book Driver** ride starts (`IN_PROGRESS`):
/// - Global app header strip across tabs (`Home`, `Navigate`, `Store`, `Bookings`)
/// - Ride progress header strip inside `BookDriverTrackDriverScreen`
///
/// When [autoDismiss] is true, holds briefly after latching at `r = 1.0` so
/// the user sees the green LED and confirmation text, then smoothly slides up
/// and fades out in `0.44s`. Stops repainting completely once finished.
class SeatBeltRideHeader extends StatefulWidget {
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

  const SeatBeltRideHeader({
    super.key,
    this.title = 'Buckled in, ride started',
    this.subtitle,
    this.onTap,
    this.stripHeight = 64.0,
    this.showMetaBar = true,
    this.playOnMount = true,
    this.autoDismiss = false,
    this.dismissDelay = const Duration(milliseconds: 1100),
    this.onDismissed,
    this.onceKey,
  });

  static final Set<String> _playedKeys = <String>{};

  static bool hasPlayed(String key) => _playedKeys.contains(key);

  static void markPlayed(String key) => _playedKeys.add(key);

  static void resetPlayed() => _playedKeys.clear();

  @override
  State<SeatBeltRideHeader> createState() => _SeatBeltRideHeaderState();
}

class _SeatBeltRideHeaderState extends State<SeatBeltRideHeader>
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
            SeatBeltRideHeader.markPlayed(widget.onceKey!);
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
          // Edge-to-edge realistic seat belt animation strip.
          RepaintBoundary(
            child: SizedBox(
              width: double.infinity,
              height: widget.stripHeight,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final r = _controller.value;
                  return CustomPaint(
                    painter: SeatBeltPainter(
                      state: SeatBeltState(
                        phase: SeatBeltPhase.refresh,
                        p: 1.0,
                        r: r,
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
                final bool latched = _controller.value >= 0.75;
                final statusColor =
                    latched ? AppColors.success : AppColors.warning;
                final label = latched ? widget.title : 'Securing your ride...';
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
