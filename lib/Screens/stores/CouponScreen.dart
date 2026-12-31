import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/data/models/store_models.dart';
import 'package:ob_park/providers/store_provider.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/widgets/obpark_loader.dart';
import 'package:ob_park/widgets/pressable.dart';
import '../../providers/cart_provider.dart';

class CouponScreen extends ConsumerStatefulWidget {
  const CouponScreen({super.key});

  @override
  ConsumerState<CouponScreen> createState() => _CouponScreenState();
}

class _CouponScreenState extends ConsumerState<CouponScreen> {
  final _couponInputController = TextEditingController();
  List<StoreCouponDto> _coupons = const [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCoupons();
  }

  @override
  void dispose() {
    _couponInputController.dispose();
    super.dispose();
  }

  Future<void> _loadCoupons() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final fetched = await ref.read(storeRepositoryProvider).getCoupons();
      if (!mounted) return;
      setState(() {
        _coupons = fetched;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '').trim();
        _isLoading = false;
      });
    }
  }

  void _showFeedback(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: isError ? AppColors.error : AppColors.darkBackground,
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _applyCouponDto(StoreCouponDto coupon) {
    final subtotal = ref.read(cartProvider.notifier).subtotal;
    if (!coupon.isValidNow) {
      _showFeedback('This coupon is no longer active.', isError: true);
      return;
    }
    if (subtotal < coupon.minOrderAmount) {
      _showFeedback(
        'Minimum order of ₹${coupon.minOrderAmount.toStringAsFixed(0)} required for ${coupon.code}.',
        isError: true,
      );
      return;
    }
    ref.read(cartProvider.notifier).applyCoupon(coupon);
    Navigator.pop(context);
    _showFeedback('Coupon "${coupon.code}" applied!');
  }

  Future<void> _applyTypedCode(String rawCode) async {
    final normalized = rawCode.trim().toUpperCase();
    if (normalized.isEmpty) return;

    if (_isLoading) {
      _showFeedback('Checking available coupons...');
      return;
    }

    if (_coupons.isEmpty && _error != null) {
      await _loadCoupons();
    }

    final matched = _coupons.cast<StoreCouponDto?>().firstWhere(
          (c) => c != null && c.code.toUpperCase() == normalized,
          orElse: () => null,
        );

    if (matched == null) {
      _showFeedback(
        'Coupon "$normalized" is invalid or not available.',
        isError: true,
      );
      return;
    }

    _applyCouponDto(matched);
  }

  @override
  Widget build(BuildContext context) {
    final cartState = ref.watch(cartProvider);
    final cartNotifier = ref.watch(cartProvider.notifier);
    final appliedCoupon = cartState.appliedCoupon?.toUpperCase();
    final subtotal = cartNotifier.subtotal;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const CustomBackButton(),
        title: const Text(
          'Apply Coupon',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: _loadCoupons,
          color: AppColors.brandContrast,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              // Coupon Code Entry Bar (#EAF2EF Form Card)
              Container(
                height: 50,
                padding: const EdgeInsets.only(left: 14, right: 6),
                decoration: BoxDecoration(
                  color: AppColors.formCard,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFD5E1DC)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.confirmation_number_outlined,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _couponInputController,
                        textCapitalization: TextCapitalization.characters,
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: AppColors.textPrimary,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Enter coupon code',
                          hintStyle: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0,
                            color: AppColors.textSecondary,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          filled: false,
                          isCollapsed: true,
                        ),
                        onSubmitted: _applyTypedCode,
                      ),
                    ),
                    Pressable(
                      onTap: () => _applyTypedCode(_couponInputController.text),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 9,
                        ),
                        decoration: AppColors.skeuomorphicCtaDecoration(
                          borderRadius: 8,
                        ),
                        child: const Text(
                          'APPLY',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                            color: AppColors.brandContrast,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              if (appliedCoupon != null && appliedCoupon.isNotEmpty) ...[
                const Text(
                  'APPLIED COUPON',
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: AppColors.neumorphicDecoration(borderRadius: 12)
                      .copyWith(
                    border:
                        Border.all(color: AppColors.brandPrimary, width: 1.5),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.formCard,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFD5E1DC)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.local_offer_outlined,
                              size: 14,
                              color: AppColors.brandContrast,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              appliedCoupon,
                              style: const TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      if (cartNotifier.discountFreeDelivery > 0)
                        Expanded(
                          child: Text(
                            '-₹${cartNotifier.discountFreeDelivery.toStringAsFixed(0)} saved',
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.success,
                            ),
                          ),
                        )
                      else
                        const Spacer(),
                      Pressable(
                        onTap: () {
                          ref.read(cartProvider.notifier).removeCoupon();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.error.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'REMOVE',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.error,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
              const Text(
                'AVAILABLE COUPONS',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.7,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 36),
                  child: Center(child: ObparkLoader()),
                )
              else if (_error != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: AppColors.neumorphicDecoration(borderRadius: 12),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.cloud_off_rounded,
                        size: 30,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Pressable(
                        onTap: _loadCoupons,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 9,
                          ),
                          decoration: AppColors.skeuomorphicCtaDecoration(
                            borderRadius: 8,
                          ),
                          child: const Text(
                            'Retry',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.brandContrast,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else if (_coupons.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: AppColors.neumorphicDecoration(borderRadius: 12),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.local_offer_outlined,
                        size: 32,
                        color: AppColors.textSecondary,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'No coupons available right now',
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Active store offers from OBPARK will appear here automatically.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              else
                for (final coupon in _coupons)
                  _CouponCard(
                    coupon: coupon,
                    isApplied: appliedCoupon == coupon.code.toUpperCase(),
                    isEligible: subtotal >= coupon.minOrderAmount,
                    shortfall: (coupon.minOrderAmount - subtotal)
                        .clamp(0.0, double.infinity),
                    onApply: () => _applyCouponDto(coupon),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CouponCard extends StatelessWidget {
  final StoreCouponDto coupon;
  final bool isApplied;
  final bool isEligible;
  final double shortfall;
  final VoidCallback onApply;

  const _CouponCard({
    required this.coupon,
    required this.isApplied,
    required this.isEligible,
    required this.shortfall,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: AppColors.neumorphicDecoration(borderRadius: 12).copyWith(
        border: isApplied
            ? Border.all(color: AppColors.brandPrimary, width: 1.5)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.formCard,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFD5E1DC)),
                ),
                child: Text(
                  coupon.code,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const Spacer(),
              if (isApplied)
                const Text(
                  'APPLIED',
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.success,
                  ),
                )
              else
                Pressable(
                  enabled: isEligible,
                  onTap: isEligible ? onApply : null,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: isEligible
                        ? AppColors.skeuomorphicCtaDecoration(borderRadius: 8)
                        : BoxDecoration(
                            color: AppColors.border.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                    child: Text(
                      'APPLY',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: isEligible
                            ? AppColors.brandContrast
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            coupon.title.isNotEmpty
                ? '${coupon.title} • ${coupon.discountSummaryText}'
                : coupon.discountSummaryText,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppColors.success,
            ),
          ),
          if (coupon.description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              coupon.description,
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          if (!isEligible && shortfall > 0) ...[
            const SizedBox(height: 6),
            Text(
              'Add ₹${shortfall.toStringAsFixed(0)} more to unlock this offer',
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.error,
              ),
            ),
          ] else if (coupon.minOrderAmount > 0) ...[
            const SizedBox(height: 6),
            Text(
              'Valid on orders above ₹${coupon.minOrderAmount.toStringAsFixed(0)}',
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
