import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';

/// Paint presets for 3D top-down vehicles used in Parking Lots and Track Time.
enum CarPaintTone {
  pearlSilver,
  slateGraphite,
  deepSage,
  obsidianCharcoal,
  obparkActive,
}

/// Resolution-independent, transparent 3D sculpted top-down car widget.
/// Replaces flat/cropped JPEG/PNG car assets so vehicles pop cleanly on `#F4F6F5`.
class TopDownCar3D extends StatelessWidget {
  final double width;
  final double height;
  final double angleRadians;
  final CarPaintTone tone;
  final bool showHeadlightGlow;

  const TopDownCar3D({
    super.key,
    this.width = 56,
    this.height = 96,
    this.angleRadians = 0.0,
    this.tone = CarPaintTone.pearlSilver,
    this.showHeadlightGlow = false,
  });

  @override
  Widget build(BuildContext context) {
    final child = SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _TopDownCar3DPainter(
          tone: tone,
          showHeadlightGlow: showHeadlightGlow,
        ),
      ),
    );
    if (angleRadians == 0.0) return child;
    return Transform.rotate(angle: angleRadians, child: child);
  }
}

class _CarPalette {
  final Color highlight;
  final Color mid;
  final Color shadow;
  final Color trim;
  final Color accent;

  const _CarPalette({
    required this.highlight,
    required this.mid,
    required this.shadow,
    required this.trim,
    required this.accent,
  });
}

class _TopDownCar3DPainter extends CustomPainter {
  final CarPaintTone tone;
  final bool showHeadlightGlow;

  const _TopDownCar3DPainter({
    required this.tone,
    required this.showHeadlightGlow,
  });

  _CarPalette get _palette {
    switch (tone) {
      case CarPaintTone.slateGraphite:
        return const _CarPalette(
          highlight: Color(0xFF6B7775),
          mid: Color(0xFF424D4A),
          shadow: Color(0xFF232B29),
          trim: Color(0xFF1A201F),
          accent: Color(0xFF9EB0A8),
        );
      case CarPaintTone.deepSage:
        return const _CarPalette(
          highlight: Color(0xFF8AA89C),
          mid: Color(0xFF567469),
          shadow: Color(0xFF2E433C),
          trim: Color(0xFF1E2D28),
          accent: Color(0xFFC5DDD3),
        );
      case CarPaintTone.obsidianCharcoal:
        return const _CarPalette(
          highlight: Color(0xFF4D5856),
          mid: Color(0xFF283230),
          shadow: Color(0xFF131918),
          trim: Color(0xFF0B0E0E),
          accent: Color(0xFFD5E24A),
        );
      case CarPaintTone.obparkActive:
        return const _CarPalette(
          highlight: Color(0xFFFFFFFF),
          mid: Color(0xFFDCE6E2),
          shadow: Color(0xFF9EB0A9),
          trim: Color(0xFF263431),
          accent: AppColors.brandPrimary,
        );
      case CarPaintTone.pearlSilver:
        return const _CarPalette(
          highlight: Color(0xFFFFFFFF),
          mid: Color(0xFFD0DAD6),
          shadow: Color(0xFF93A19C),
          trim: Color(0xFF2D3936),
          accent: Color(0xFFE7EFEA),
        );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final pal = _palette;

    // Optional soft headlight beams (used on Track Time active vehicle)
    if (showHeadlightGlow) {
      final leftBeam = Path()
        ..moveTo(w * 0.24, h * 0.08)
        ..lineTo(w * 0.08, -h * 0.14)
        ..lineTo(w * 0.42, -h * 0.14)
        ..close();
      final rightBeam = Path()
        ..moveTo(w * 0.76, h * 0.08)
        ..lineTo(w * 0.58, -h * 0.14)
        ..lineTo(w * 0.92, -h * 0.14)
        ..close();
      final beamPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            AppColors.brandPrimary.withValues(alpha: 0.35),
            AppColors.brandPrimary.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, -h * 0.16, w, h * 0.28));
      canvas.drawPath(leftBeam, beamPaint);
      canvas.drawPath(rightBeam, beamPaint);
    }

    final bodyRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.14, h * 0.06, w * 0.72, h * 0.88),
      topLeft: Radius.circular(w * 0.28),
      topRight: Radius.circular(w * 0.28),
      bottomLeft: Radius.circular(w * 0.20),
      bottomRight: Radius.circular(w * 0.20),
    );

    // 1. Directional ambient ground shadow
    canvas.drawRRect(
      bodyRect.shift(Offset(w * 0.04, h * 0.035)),
      Paint()
        ..color = const Color(0xFF1A2623).withValues(alpha: 0.26)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawRRect(
      bodyRect.shift(Offset(-w * 0.015, -h * 0.01)),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );

    // 2. Side wheels subtle protrusion (front/rear arches)
    final wheelPaint = Paint()..color = const Color(0xFF1A211F);
    for (final y in [h * 0.19, h * 0.69]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.10, y, w * 0.06, h * 0.13),
          const Radius.circular(3),
        ),
        wheelPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.84, y, w * 0.06, h * 0.13),
          const Radius.circular(3),
        ),
        wheelPaint,
      );
    }

    // 3. Wing Mirrors
    final mirrorPaint = Paint()..color = pal.trim;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.03, h * 0.30, w * 0.13, h * 0.055),
        const Radius.circular(3),
      ),
      mirrorPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.84, h * 0.30, w * 0.13, h * 0.055),
        const Radius.circular(3),
      ),
      mirrorPaint,
    );

    // 4. Sculpted 3D Metallic Body Shell
    canvas.drawRRect(
      bodyRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: const [0.0, 0.45, 1.0],
          colors: [pal.highlight, pal.mid, pal.shadow],
        ).createShader(bodyRect.outerRect),
    );

    // Crisp rim specular highlight around body edge
    canvas.drawRRect(
      bodyRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.78),
            Colors.black.withValues(alpha: 0.15),
          ],
        ).createShader(bodyRect.outerRect),
    );

    // 5. Hood power creases
    final creasePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.38)
      ..strokeWidth = 1.1
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.30, h * 0.12),
      Offset(w * 0.33, h * 0.28),
      creasePaint,
    );
    canvas.drawLine(
      Offset(w * 0.70, h * 0.12),
      Offset(w * 0.67, h * 0.28),
      creasePaint,
    );

    // Front grille accent
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.36, h * 0.062, w * 0.28, h * 0.028),
        const Radius.circular(3),
      ),
      Paint()..color = pal.trim,
    );

    // 6. Recessed Cabin Glass (Windshield + Rear Glass + Side Windows)
    final glassBase = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.22, h * 0.28, w * 0.56, h * 0.52),
      topLeft: Radius.circular(w * 0.16),
      topRight: Radius.circular(w * 0.16),
      bottomLeft: Radius.circular(w * 0.12),
      bottomRight: Radius.circular(w * 0.12),
    );
    canvas.drawRRect(
      glassBase,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3E4E55), Color(0xFF1D282C)],
        ).createShader(glassBase.outerRect),
    );

    // Glass diagonal specular reflection across windshield
    canvas.save();
    canvas.clipRRect(glassBase);
    final glarePath = Path()
      ..moveTo(w * 0.18, h * 0.30)
      ..lineTo(w * 0.44, h * 0.26)
      ..lineTo(w * 0.32, h * 0.44)
      ..lineTo(w * 0.16, h * 0.40)
      ..close();
    canvas.drawPath(
      glarePath,
      Paint()..color = Colors.white.withValues(alpha: 0.22),
    );
    canvas.restore();

    // 7. 3D Elevated Roof Panel over Cabin
    final roofRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.265, h * 0.42, w * 0.47, h * 0.27),
      topLeft: Radius.circular(w * 0.08),
      topRight: Radius.circular(w * 0.08),
      bottomLeft: Radius.circular(w * 0.07),
      bottomRight: Radius.circular(w * 0.07),
    );
    canvas.drawRRect(
      roofRect.shift(const Offset(1.2, 2.0)),
      Paint()..color = Colors.black.withValues(alpha: 0.28),
    );
    canvas.drawRRect(
      roofRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [pal.highlight, pal.mid],
        ).createShader(roofRect.outerRect),
    );

    // Panoramic Sunroof Accent on Active / Deep Sage / Obsidian tones
    final sunroofRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.32, h * 0.455, w * 0.36, h * 0.13),
      Radius.circular(w * 0.04),
    );
    canvas.drawRRect(
      sunroofRect,
      Paint()..color = const Color(0xFF232E33).withValues(alpha: 0.72),
    );
    if (tone == CarPaintTone.obparkActive) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.40, h * 0.625, w * 0.20, h * 0.025),
          const Radius.circular(2),
        ),
        Paint()..color = pal.accent,
      );
    }

    // 8. LED Headlights & Crimson Taillights
    final headlightPaint = Paint()
      ..color = showHeadlightGlow
          ? AppColors.brandPrimary
          : const Color(0xFFEAF7FF);
    canvas.drawArc(
      Rect.fromLTWH(w * 0.17, h * 0.075, w * 0.16, h * 0.06),
      math.pi,
      math.pi * 0.65,
      false,
      headlightPaint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawArc(
      Rect.fromLTWH(w * 0.67, h * 0.075, w * 0.16, h * 0.06),
      -math.pi * 0.65,
      math.pi * 0.65,
      false,
      headlightPaint,
    );

    final taillightPaint = Paint()
      ..color = const Color(0xFFE53935)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromLTWH(w * 0.17, h * 0.865, w * 0.16, h * 0.055),
      math.pi * 0.35,
      math.pi * 0.65,
      false,
      taillightPaint,
    );
    canvas.drawArc(
      Rect.fromLTWH(w * 0.67, h * 0.865, w * 0.16, h * 0.055),
      0,
      math.pi * 0.65,
      false,
      taillightPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _TopDownCar3DPainter oldDelegate) {
    return oldDelegate.tone != tone ||
        oldDelegate.showHeadlightGlow != showHeadlightGlow;
  }
}
