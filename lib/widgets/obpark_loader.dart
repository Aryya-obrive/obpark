import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:ob_park/core/theme/app_colors.dart';

/// Smooth branded OBpark loading indicator using the Lottie animation or a
/// compact pulsing ring for inline/card contexts.
class ObparkLoader extends StatefulWidget {
  final bool compact;
  final String? message;
  final double size;

  const ObparkLoader({
    super.key,
    this.compact = false,
    this.message,
    this.size = 96,
  });

  @override
  State<ObparkLoader> createState() => _ObparkLoaderState();
}

class _ObparkLoaderState extends State<ObparkLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.compact) {
      return RepaintBoundary(
        child: Center(
        child: FadeTransition(
          opacity: Tween<double>(begin: 0.55, end: 1.0).animate(
            CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
          ),
          child: const SizedBox(
            width: 26,
            height: 26,
            child: CircularProgressIndicator(
              strokeWidth: 2.6,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.brandContrast),
              backgroundColor: AppColors.secondarySurface,
            ),
          ),
        ),
        ),
      );
    }

    return RepaintBoundary(
      child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final scale = 0.96 + (0.04 * _controller.value);
              return Transform.scale(
                scale: scale,
                child: Container(
                  width: widget.size + 24,
                  height: widget.size + 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.secondarySurface.withValues(
                      alpha: 0.45 + (0.25 * _controller.value),
                    ),
                  ),
                  child: Center(child: child),
                ),
              );
            },
            child: Lottie.asset(
              'assets/images/loading.json',
              width: widget.size,
              height: widget.size,
              fit: BoxFit.contain,
            ),
          ),
          if (widget.message != null && widget.message!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              widget.message!,
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    ),
    );
  }
}

/// Lightweight shimmer placeholder box for skeleton loading states.
class ObparkShimmerBox extends StatefulWidget {
  final double? width;
  final double height;
  final double borderRadius;

  const ObparkShimmerBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = 12,
  });

  @override
  State<ObparkShimmerBox> createState() => _ObparkShimmerBoxState();
}

class _ObparkShimmerBoxState extends State<ObparkShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1250),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final slide = (_controller.value * 2.0) - 1.0;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment(slide - 0.8, -0.2),
              end: Alignment(slide + 0.8, 0.2),
              colors: const [
                AppColors.secondarySurface,
                Color(0xFFF7FAF8),
                AppColors.secondarySurface,
              ],
            ),
          ),
        );
      },
    ),
    );
  }
}

/// Reusable skeleton card for list/booking/service loading states.
class ObparkShimmerCard extends StatelessWidget {
  final double height;

  const ObparkShimmerCard({super.key, this.height = 104});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: const Row(
        children: [
          ObparkShimmerBox(width: 68, height: 68, borderRadius: 12),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ObparkShimmerBox(height: 14, borderRadius: 6),
                SizedBox(height: 8),
                ObparkShimmerBox(width: 140, height: 11, borderRadius: 6),
                SizedBox(height: 10),
                ObparkShimmerBox(width: 90, height: 11, borderRadius: 6),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
