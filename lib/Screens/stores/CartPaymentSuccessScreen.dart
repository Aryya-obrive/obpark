import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import '../../providers/cart_provider.dart';
import 'CartReceiptScreen.dart';

class CartPaymentSuccessScreen extends ConsumerStatefulWidget {
  final String? orderId;
  final String? paymentId;
  final double? amount;
  final CartReceiptSnapshot? receiptSnapshot;
  final bool clearCartOnSuccess;
  final Duration autoTransitionDelay;

  const CartPaymentSuccessScreen({
    super.key,
    this.orderId,
    this.paymentId,
    this.amount,
    this.receiptSnapshot,
    this.clearCartOnSuccess = true,
    this.autoTransitionDelay = const Duration(milliseconds: 2200),
  });

  @override
  ConsumerState<CartPaymentSuccessScreen> createState() =>
      _CartPaymentSuccessScreenState();
}

class _CartPaymentSuccessScreenState
    extends ConsumerState<CartPaymentSuccessScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _haloAnim;
  late final Animation<double> _badgeScale;
  late final Animation<double> _checkProgress;
  late final Animation<double> _headerReveal;
  late final Animation<double> _cardReveal;
  late final Animation<double> _amountCount;

  late final CartReceiptSnapshot _receiptSnapshot;
  Timer? _transitionTimer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _receiptSnapshot = widget.receiptSnapshot ??
        CartReceiptSnapshot.fromCart(
          ref.read(cartProvider),
          ref.read(cartProvider.notifier),
          overrideAmount: widget.amount,
        );

    if (widget.clearCartOnSuccess) {
      Future.microtask(() {
        if (!mounted) return;
        ref.read(cartProvider.notifier).clearCart();
      });
    }

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    _haloAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.70, curve: Curves.easeOutCubic),
    );
    _badgeScale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.05, 0.45, curve: Curves.easeOutBack),
    );
    _checkProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.28, 0.62, curve: Curves.easeOutCubic),
    );
    _headerReveal = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.36, 0.75, curve: Curves.easeOutCubic),
    );
    _cardReveal = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.50, 0.90, curve: Curves.easeOutCubic),
    );
    _amountCount = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.36, 0.86, curve: Curves.easeOutQuart),
    );

    _controller.forward();
    _transitionTimer = Timer(widget.autoTransitionDelay, _navigateToReceipt);
  }

  @override
  void dispose() {
    _transitionTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _navigateToReceipt() {
    if (!mounted || _navigated) return;
    _navigated = true;
    _transitionTimer?.cancel();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 480),
        pageBuilder: (_, animation, __) => CartReceiptScreen(
          orderId: widget.orderId,
          paymentId: widget.paymentId,
          amount: _receiptSnapshot.grandTotal,
          receiptSnapshot: _receiptSnapshot,
          clearCartOnExit: false,
        ),
        transitionsBuilder: (_, animation, __, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  void _goHome() {
    if (!mounted || _navigated) return;
    _navigated = true;
    _transitionTimer?.cancel();
    if (widget.clearCartOnSuccess) {
      ref.read(cartProvider.notifier).clearCart();
    }
    Navigator.popUntil(context, (route) => route.isFirst);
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
    final displayAmount = _receiptSnapshot.grandTotal;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _goHome();
        }
      },
      child: Scaffold(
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

                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Layered ripple halo + crisp dark/lime checkmark emblem
                            SizedBox(
                              width: 150,
                              height: 150,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  CustomPaint(
                                    size: const Size(150, 150),
                                    painter: _HaloRipplePainter(
                                      progress: _haloAnim.value,
                                    ),
                                  ),
                                  Transform.scale(
                                    scale: _badgeScale.value.clamp(0.0, 1.15),
                                    child: Container(
                                      width: 84,
                                      height: 84,
                                      decoration: BoxDecoration(
                                        color: AppColors.brandPrimary,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColors.brandPrimary
                                                .withValues(alpha: 0.42),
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
                                        painter: _CheckmarkPainter(
                                          progress: _checkProgress.value,
                                          color: AppColors.brandContrast,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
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
                                        color: AppColors.success
                                            .withValues(alpha: 0.10),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: const Text(
                                        'PAYMENT CONFIRMED',
                                        style: TextStyle(
                                          fontFamily: 'monospace',
                                          fontSize: 10,
                                          letterSpacing: 1.4,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.success,
                                        ),
                                      ),
                                    ),
                                    if (displayAmount > 0) ...[
                                      const SizedBox(height: 12),
                                      Text(
                                        '₹${(displayAmount * _amountCount.value).toStringAsFixed(2)}',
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
                                      'Payment Successful!',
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

                            // Clean order summary card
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
                                        color: Colors.black
                                            .withValues(alpha: 0.04),
                                        blurRadius: 14,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    children: [
                                      if (widget.orderId != null &&
                                          widget.orderId!.isNotEmpty) ...[
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            const Text(
                                              'ORDER ID',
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
                                                      'Order ID copied!',
                                                    ),
                                                    duration: Duration(
                                                      seconds: 1,
                                                    ),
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
                                                      fontWeight:
                                                          FontWeight.w900,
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
                                          padding: EdgeInsets.symmetric(
                                            vertical: 10,
                                          ),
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
                                            'ITEMS',
                                            style: TextStyle(
                                              fontFamily: 'monospace',
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                          Text(
                                            '${_receiptSnapshot.items.length} item(s)',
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
                                        padding: EdgeInsets.symmetric(
                                          vertical: 10,
                                        ),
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
                                            'PAID',
                                            style: TextStyle(
                                              fontFamily: 'monospace',
                                              fontSize: 12,
                                              fontWeight: FontWeight.w900,
                                              color: AppColors.success,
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

              // Subtle borderless handoff text (tap to open receipt immediately)
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: GestureDetector(
                  onTap: _navigateToReceipt,
                  behavior: HitTestBehavior.opaque,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Preparing E-Receipt',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        SizedBox(width: 6),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HaloRipplePainter extends CustomPainter {
  final double progress;

  _HaloRipplePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final center = Offset(size.width / 2, size.height / 2);

    final r1 = 42 + (28 * progress);
    final p1 = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0 * (1.0 - progress)
      ..color =
          AppColors.brandPrimary.withValues(alpha: 0.75 * (1.0 - progress));
    canvas.drawCircle(center, r1, p1);

    final ring2 = ((progress - 0.18) / 0.82).clamp(0.0, 1.0);
    if (ring2 > 0) {
      final r2 = 44 + (28 * ring2);
      final p2 = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6 * (1.0 - ring2)
        ..color = AppColors.success.withValues(alpha: 0.45 * (1.0 - ring2));
      canvas.drawCircle(center, r2, p2);
    }
  }

  @override
  bool shouldRepaint(_HaloRipplePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _CheckmarkPainter extends CustomPainter {
  final double progress;
  final Color color;

  _CheckmarkPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final path = Path()
      ..moveTo(size.width * 0.28, size.height * 0.52)
      ..lineTo(size.width * 0.44, size.height * 0.67)
      ..lineTo(size.width * 0.73, size.height * 0.35);

    final metrics = path.computeMetrics().toList();
    if (metrics.isEmpty) return;

    final metric = metrics.first;
    final extractPath =
        metric.extractPath(0, metric.length * progress.clamp(0.0, 1.0));

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(extractPath, paint);
  }

  @override
  bool shouldRepaint(_CheckmarkPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
