import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import '../../providers/cart_provider.dart';

class CartPaymentFailedScreen extends ConsumerStatefulWidget {
  final String? orderId;
  final double? amount;
  final String? errorMessage;

  const CartPaymentFailedScreen({
    super.key,
    this.orderId,
    this.amount,
    this.errorMessage,
  });

  @override
  ConsumerState<CartPaymentFailedScreen> createState() =>
      _CartPaymentFailedScreenState();
}

class _CartPaymentFailedScreenState
    extends ConsumerState<CartPaymentFailedScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _haloAnim;
  late final Animation<double> _badgeScale;
  late final Animation<double> _crossProgress;
  late final Animation<double> _shakeAnim;
  late final Animation<double> _headerReveal;
  late final Animation<double> _cardReveal;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _haloAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.70, curve: Curves.easeOutCubic),
    );
    _badgeScale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.05, 0.42, curve: Curves.easeOutBack),
    );
    _crossProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.26, 0.60, curve: Curves.easeOutCubic),
    );
    _shakeAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.45, 0.72, curve: Curves.linear),
    );
    _headerReveal = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.36, 0.75, curve: Curves.easeOutCubic),
    );
    _cardReveal = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.50, 0.90, curve: Curves.easeOutCubic),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goHome() {
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  void _retryPayment() {
    Navigator.of(context).pop();
  }

  String _formatOrderId(String rawId) {
    if (rawId.contains('-') && rawId.length > 12) {
      return '#${rawId.split('-').first.toUpperCase()}';
    }
    if (rawId.startsWith('order_')) {
      return '#${rawId.replaceAll('order_', '').toUpperCase()}';
    }
    return '#$rawId';
  }

  @override
  Widget build(BuildContext context) {
    final cartState = ref.watch(cartProvider);
    final cartNotifier = ref.watch(cartProvider.notifier);
    final displayAmount = widget.amount ?? cartNotifier.grandTotal;
    final reasonText = (widget.errorMessage != null &&
            widget.errorMessage!.trim().isNotEmpty)
        ? widget.errorMessage!.trim()
        : 'Transaction was declined or cancelled. No amount was deducted.';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Minimal top bar with Home icon
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                child: IconButton(
                  icon: const Icon(
                    Icons.home_rounded,
                    color: AppColors.brandContrast,
                    size: 22,
                  ),
                  tooltip: 'Home',
                  onPressed: _goHome,
                ),
              ),
            ),

            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      final headerOpacity =
                          _headerReveal.value.clamp(0.0, 1.0);
                      final headerDy = (1.0 - headerOpacity) * 16;

                      final cardOpacity = _cardReveal.value.clamp(0.0, 1.0);
                      final cardDy = (1.0 - cardOpacity) * 20;

                      final shakeDx = math.sin(_shakeAnim.value * math.pi * 4) *
                          (1.0 - _shakeAnim.value) *
                          7.0;

                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Ripple halo + crisp error X emblem with damped shake
                          Transform.translate(
                            offset: Offset(shakeDx, 0),
                            child: SizedBox(
                              width: 150,
                              height: 150,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  CustomPaint(
                                    size: const Size(150, 150),
                                    painter: _ErrorHaloPainter(
                                      progress: _haloAnim.value,
                                    ),
                                  ),
                                  Transform.scale(
                                    scale: _badgeScale.value.clamp(0.0, 1.15),
                                    child: Container(
                                      width: 84,
                                      height: 84,
                                      decoration: BoxDecoration(
                                        color: AppColors.error,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColors.error
                                                .withValues(alpha: 0.35),
                                            blurRadius: 22,
                                            spreadRadius: 2,
                                            offset: const Offset(0, 6),
                                          ),
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.08),
                                            blurRadius: 10,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: CustomPaint(
                                        painter: _CrossPainter(
                                          progress: _crossProgress.value,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 8),

                          // Eyebrow + Hero Amount + Title
                          Opacity(
                            opacity: headerOpacity,
                            child: Transform.translate(
                              offset: Offset(0, headerDy),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.error
                                          .withValues(alpha: 0.10),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Text(
                                      'PAYMENT FAILED',
                                      style: TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 10,
                                        letterSpacing: 1.4,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.error,
                                      ),
                                    ),
                                  ),
                                  if (displayAmount > 0) ...[
                                    const SizedBox(height: 12),
                                    Text(
                                      '₹${displayAmount.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 34,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.textPrimary,
                                        letterSpacing: -0.8,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Could Not Complete Payment',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Clean failure summary card
                          Opacity(
                            opacity: cardOpacity,
                            child: Transform.translate(
                              offset: Offset(0, cardDy),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppColors.border),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.04),
                                      blurRadius: 14,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'REASON',
                                      style: TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      reasonText,
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                        height: 1.4,
                                      ),
                                    ),
                                    const Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 12),
                                      child: Divider(
                                        height: 1,
                                        color: AppColors.border,
                                      ),
                                    ),
                                    if (widget.orderId != null &&
                                        widget.orderId!.isNotEmpty) ...[
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text(
                                            'REFERENCE',
                                            style: TextStyle(
                                              fontFamily: 'monospace',
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                          GestureDetector(
                                            onTap: () {
                                              Clipboard.setData(
                                                ClipboardData(
                                                  text: widget.orderId!,
                                                ),
                                              );
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    'Reference copied!',
                                                  ),
                                                  duration:
                                                      Duration(seconds: 1),
                                                ),
                                              );
                                            },
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  _formatOrderId(
                                                    widget.orderId!,
                                                  ),
                                                  style: const TextStyle(
                                                    fontFamily: 'monospace',
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w900,
                                                    color:
                                                        AppColors.textPrimary,
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                const Icon(
                                                  Icons.copy_rounded,
                                                  size: 13,
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Padding(
                                        padding:
                                            EdgeInsets.symmetric(vertical: 10),
                                        child: Divider(
                                          height: 1,
                                          color: AppColors.border,
                                        ),
                                      ),
                                    ],
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'CART ITEMS',
                                          style: TextStyle(
                                            fontFamily: 'monospace',
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        Text(
                                          '${cartState.items.length} item(s) saved',
                                          style: const TextStyle(
                                            fontFamily: 'monospace',
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 10),
                                      child: Divider(
                                        height: 1,
                                        color: AppColors.border,
                                      ),
                                    ),
                                    const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'STATUS',
                                          style: TextStyle(
                                            fontFamily: 'monospace',
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        Text(
                                          'FAILED',
                                          style: TextStyle(
                                            fontFamily: 'monospace',
                                            fontSize: 12,
                                            fontWeight: FontWeight.w900,
                                            color: AppColors.error,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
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

            // Bottom action buttons
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _retryPayment,
                      icon: const Icon(Icons.refresh_rounded, size: 19),
                      label: const Text(
                        'Retry Payment',
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandPrimary,
                        foregroundColor: AppColors.brandContrast,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _retryPayment,
                    child: const Text(
                      'Back to Cart',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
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
}

class _ErrorHaloPainter extends CustomPainter {
  final double progress;

  _ErrorHaloPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final center = Offset(size.width / 2, size.height / 2);

    final r1 = 42 + (28 * progress);
    final p1 = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0 * (1.0 - progress)
      ..color = AppColors.error.withValues(alpha: 0.65 * (1.0 - progress));
    canvas.drawCircle(center, r1, p1);

    final ring2 = ((progress - 0.18) / 0.82).clamp(0.0, 1.0);
    if (ring2 > 0) {
      final r2 = 44 + (28 * ring2);
      final p2 = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6 * (1.0 - ring2)
        ..color = AppColors.error.withValues(alpha: 0.35 * (1.0 - ring2));
      canvas.drawCircle(center, r2, p2);
    }
  }

  @override
  bool shouldRepaint(_ErrorHaloPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _CrossPainter extends CustomPainter {
  final double progress;
  final Color color;

  _CrossPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.2
      ..strokeCap = StrokeCap.round;

    final p1Start = Offset(size.width * 0.32, size.height * 0.32);
    final p1End = Offset(size.width * 0.68, size.height * 0.68);
    final p2Start = Offset(size.width * 0.68, size.height * 0.32);
    final p2End = Offset(size.width * 0.32, size.height * 0.68);

    final firstHalf = (progress * 2.0).clamp(0.0, 1.0);
    final secondHalf = ((progress - 0.5) * 2.0).clamp(0.0, 1.0);

    if (firstHalf > 0) {
      canvas.drawLine(
        p1Start,
        Offset.lerp(p1Start, p1End, firstHalf)!,
        paint,
      );
    }
    if (secondHalf > 0) {
      canvas.drawLine(
        p2Start,
        Offset.lerp(p2Start, p2End, secondHalf)!,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_CrossPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
