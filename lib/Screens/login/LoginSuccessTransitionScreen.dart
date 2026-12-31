import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import '../../providers/user_provider.dart';
import '../homescreen/HomeScreen.dart';

class LoginSuccessTransitionScreen extends ConsumerStatefulWidget {
  final Duration transitionDelay;
  final WidgetBuilder? destinationBuilder;

  const LoginSuccessTransitionScreen({
    super.key,
    this.transitionDelay = const Duration(milliseconds: 1750),
    this.destinationBuilder,
  });

  @override
  ConsumerState<LoginSuccessTransitionScreen> createState() =>
      _LoginSuccessTransitionScreenState();
}

class _LoginSuccessTransitionScreenState
    extends ConsumerState<LoginSuccessTransitionScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _arcSweep;
  late final Animation<double> _crestScale;
  late final Animation<double> _haloExpand;
  late final Animation<double> _textReveal;

  Timer? _navTimer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    );

    _arcSweep = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.62, curve: Curves.easeOutCubic),
    );
    _crestScale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.10, 0.55, curve: Curves.easeOutBack),
    );
    _haloExpand = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.25, 0.85, curve: Curves.easeOutCubic),
    );
    _textReveal = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.45, 0.92, curve: Curves.easeOutCubic),
    );

    _controller.forward();
    _navTimer = Timer(widget.transitionDelay, _goToHome);
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _goToHome() {
    if (!mounted || _navigated) return;
    _navigated = true;
    _navTimer?.cancel();

    final builder =
        widget.destinationBuilder ?? (_) => const ObparkHomeScreen();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 420),
        pageBuilder: (context, animation, _) => builder(context),
        transitionsBuilder: (_, animation, __, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.97, end: 1.0).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fullName = ref.watch(userProvider).name.trim();
    final firstName = fullName.isNotEmpty ? fullName.split(' ').first : '';
    final greeting = firstName.isNotEmpty
        ? 'Welcome back, $firstName'
        : 'Welcome to OBPARK';

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final textOpacity = _textReveal.value.clamp(0.0, 1.0);
                  final textDy = (1.0 - textOpacity) * 16;

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Tachometer / Ignition Arc + OBPARK Crest
                      SizedBox(
                        width: 170,
                        height: 170,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CustomPaint(
                              size: const Size(170, 170),
                              painter: _IgnitionRingPainter(
                                arcProgress: _arcSweep.value,
                                haloProgress: _haloExpand.value,
                              ),
                            ),
                            Transform.scale(
                              scale: _crestScale.value.clamp(0.0, 1.15),
                              child: Container(
                                width: 92,
                                height: 92,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.border,
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.brandPrimary
                                          .withValues(alpha: 0.30),
                                      blurRadius: 20,
                                      spreadRadius: 2,
                                    ),
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.06),
                                      blurRadius: 12,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                padding: const EdgeInsets.all(20),
                                child: SvgPicture.asset(
                                  'assets/images/app icon and logo/OBPARK FINAL LOGO (1).svg',
                                  fit: BoxFit.contain,
                                  placeholderBuilder: (_) => const Icon(
                                    Icons.local_parking_rounded,
                                    size: 40,
                                    color: AppColors.brandContrast,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Staggered Welcome Typography
                      Opacity(
                        opacity: textOpacity,
                        child: Transform.translate(
                          offset: Offset(0, textDy),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                greeting,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.textPrimary,
                                  letterSpacing: -0.4,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Starting your OBPARK experience...',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _IgnitionRingPainter extends CustomPainter {
  final double arcProgress;
  final double haloProgress;

  _IgnitionRingPainter({
    required this.arcProgress,
    required this.haloProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Expanding outer soft halo
    if (haloProgress > 0) {
      final haloR = 54 + (28 * haloProgress);
      final haloPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0 * (1.0 - haloProgress)
        ..color = AppColors.brandPrimary
            .withValues(alpha: 0.65 * (1.0 - haloProgress));
      canvas.drawCircle(center, haloR, haloPaint);
    }

    // Subtle background track
    const trackRadius = 56.0;
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..color = AppColors.formCard;
    canvas.drawCircle(center, trackRadius, trackPaint);

    // Sweeping lime ignition arc
    if (arcProgress > 0) {
      final sweepPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round
        ..color = AppColors.brandPrimary;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: trackRadius),
        -math.pi / 2,
        2 * math.pi * arcProgress.clamp(0.0, 1.0),
        false,
        sweepPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_IgnitionRingPainter oldDelegate) =>
      oldDelegate.arcProgress != arcProgress ||
      oldDelegate.haloProgress != haloProgress;
}
