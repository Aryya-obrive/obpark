import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';

/// Clean, lightweight searching view shared by Book Driver and Book Mechanic.
class SearchingCrewView extends StatefulWidget {
  final String title;
  final String statusText;
  final String? subtitle;
  final IconData icon;
  final String? locationLabel;
  final String? dropoffLabel;
  final String? bookingCode;
  final String? startOtp;
  final String? errorMessage;
  final bool isCancelling;
  final VoidCallback? onBack;
  final VoidCallback onCancel;
  final VoidCallback? onGoHome;

  const SearchingCrewView({
    super.key,
    required this.title,
    required this.statusText,
    this.subtitle,
    required this.icon,
    this.locationLabel,
    this.dropoffLabel,
    this.bookingCode,
    this.startOtp,
    this.errorMessage,
    this.isCancelling = false,
    this.onBack,
    required this.onCancel,
    this.onGoHome,
  });

  @override
  State<SearchingCrewView> createState() => _SearchingCrewViewState();
}

class _SearchingCrewViewState extends State<SearchingCrewView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorMessage != null;
    final showInfoCard =
        hasError ||
        (widget.locationLabel != null && widget.locationLabel!.isNotEmpty) ||
        widget.bookingCode != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            children: [
              // Minimal top bar
              Align(
                alignment: Alignment.centerLeft,
                child: Material(
                  color: AppColors.surface,
                  shape: const CircleBorder(
                    side: BorderSide(color: AppColors.border),
                  ),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: widget.onBack ?? () => Navigator.maybePop(context),
                    child: const SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(
                        Icons.arrow_back_rounded,
                        size: 20,
                        color: AppColors.brandContrast,
                      ),
                    ),
                  ),
                ),
              ),

              const Spacer(flex: 2),

              // Slick radar + orbital sweep animation
              RepaintBoundary(
                child: SizedBox(
                  width: 220,
                  height: 220,
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      final breathe =
                          1.0 +
                          0.035 * math.sin(_controller.value * 2 * math.pi);
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: const Size(220, 220),
                            painter: _RadarSweepPainter(
                              progress: _controller.value,
                            ),
                          ),
                          Transform.scale(
                            scale: breathe,
                            child: Container(
                              width: 86,
                              height: 86,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.surface,
                                border: Border.all(
                                  color: AppColors.border,
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.brandContrast.withValues(
                                      alpha: 0.12,
                                    ),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Icon(
                                widget.icon,
                                size: 38,
                                color: AppColors.brandContrast,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(height: 22),

              // Headline
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.3,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),

              // Smooth animated status text
              SizedBox(
                height: 24,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  transitionBuilder: (child, animation) {
                    final slide = Tween<Offset>(
                      begin: const Offset(0, 0.25),
                      end: Offset.zero,
                    ).animate(animation);
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(position: slide, child: child),
                    );
                  },
                  child: Text(
                    widget.statusText,
                    key: ValueKey(widget.statusText),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.brandContrast,
                    ),
                  ),
                ),
              ),

              if (widget.subtitle != null && !hasError) ...[
                const SizedBox(height: 6),
                Text(
                  widget.subtitle!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],

              const Spacer(flex: 2),

              // Compact trip / booking / error card
              if (showInfoCard) ...[
                if (hasError)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.error.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          size: 18,
                          color: AppColors.error,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            widget.errorMessage!,
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.locationLabel != null &&
                            widget.locationLabel!.isNotEmpty)
                          Row(
                            children: [
                              const Icon(
                                Icons.my_location_rounded,
                                size: 16,
                                color: AppColors.success,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  widget.locationLabel!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        if (widget.dropoffLabel != null &&
                            widget.dropoffLabel!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.flag_rounded,
                                size: 16,
                                color: AppColors.brandContrast,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  widget.dropoffLabel!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (widget.bookingCode != null) ...[
                          if (widget.locationLabel != null &&
                              widget.locationLabel!.isNotEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              child: Divider(
                                height: 1,
                                color: AppColors.border,
                              ),
                            ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  'Booking ${widget.bookingCode}',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              if (widget.startOtp != null &&
                                  widget.startOtp!.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.darkBackground,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'OTP ${widget.startOtp}',
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.brandPrimary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                const SizedBox(height: 14),
              ],

              // Bottom Actions
              if (widget.onGoHome != null)
                Row(
                  children: [
                    Expanded(child: _buildCancelButton(hasError: hasError)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: widget.onGoHome,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.brandPrimary,
                          foregroundColor: AppColors.brandContrast,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Go Home',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              else
                SizedBox(
                  width: double.infinity,
                  child: _buildCancelButton(hasError: hasError),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCancelButton({required bool hasError}) {
    return OutlinedButton(
      onPressed: widget.isCancelling ? null : widget.onCancel,
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.surface,
        foregroundColor: hasError ? AppColors.brandContrast : AppColors.error,
        side: BorderSide(
          color: hasError
              ? AppColors.border
              : AppColors.error.withValues(alpha: 0.35),
        ),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: widget.isCancelling
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.error,
              ),
            )
          : Text(
              hasError ? 'Go Back' : 'Cancel Request',
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
    );
  }
}

class _RadarSweepPainter extends CustomPainter {
  final double progress;

  const _RadarSweepPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const minRadius = 44.0;
    final maxRadius = size.width / 2 - 4;

    // 3 staggered expanding ripple waves
    for (int i = 0; i < 3; i++) {
      final t = (progress + i / 3.0) % 1.0;
      final eased = Curves.easeOutCubic.transform(t);
      final radius = minRadius + (maxRadius - minRadius) * eased;
      final opacity = (1.0 - eased).clamp(0.0, 1.0);

      final fillPaint = Paint()
        ..color = AppColors.brandPrimary.withValues(alpha: 0.18 * opacity)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(center, radius, fillPaint);

      final strokePaint = Paint()
        ..color = AppColors.brandContrast.withValues(alpha: 0.24 * opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4;
      canvas.drawCircle(center, radius, strokePaint);
    }

    // Subtle static inner guide ring
    final guidePaint = Paint()
      ..color = AppColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, 58, guidePaint);

    // Rotating dual-tone orbital arc
    const orbitRadius = 58.0;
    final orbitRect = Rect.fromCircle(center: center, radius: orbitRadius);
    final startAngle = progress * 2 * math.pi;

    final sweepPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: math.pi * 1.15,
        colors: [
          AppColors.brandPrimary.withValues(alpha: 0.0),
          AppColors.brandPrimary,
          AppColors.brandContrast,
        ],
        stops: const [0.0, 0.55, 1.0],
        transform: GradientRotation(startAngle),
      ).createShader(orbitRect);

    canvas.drawArc(orbitRect, startAngle, math.pi * 1.15, false, sweepPaint);
  }

  @override
  bool shouldRepaint(_RadarSweepPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
