import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/cart_provider.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';

class CouponScreen extends ConsumerStatefulWidget {
  const CouponScreen({super.key});

  @override
  ConsumerState<CouponScreen> createState() => _CouponScreenState();
}

class _CouponScreenState extends ConsumerState<CouponScreen> {
  final _couponInputController = TextEditingController();

  @override
  void dispose() {
    _couponInputController.dispose();
    super.dispose();
  }

  void _applyCouponCode(String code) {
    if (code.trim().isEmpty) return;
    ref.read(cartProvider.notifier).applyCoupon(code.trim().toUpperCase());
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Coupon "${code.trim().toUpperCase()}" applied!'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const CustomBackButton(),
        title: const Text(
          'Apply Coupon',
          style: TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: Color(0xFF00392F),
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Bar for coupons
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFEEEEEE)),
              ),
              child: TextField(
                controller: _couponInputController,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  hintText: 'Enter coupon code',
                  hintStyle: const TextStyle(
                    fontFamily: 'Microgramma',
                    fontSize: 12,
                    color: Color(0xFFAAAAAA),
                  ),
                  border: InputBorder.none,
                  suffixIcon: TextButton(
                    onPressed: () => _applyCouponCode(_couponInputController.text),
                    child: const Text(
                      'APPLY',
                      style: TextStyle(
                        fontFamily: 'Microgramma',
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF00392F),
                      ),
                    ),
                  ),
                ),
                onSubmitted: _applyCouponCode,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Available Coupons',
              style: TextStyle(
                fontFamily: 'Microgramma',
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: Color(0xFF00392F),
              ),
            ),
            const SizedBox(height: 16),
            _buildCouponCard(
              code: 'FREEDELIVERY',
              description: 'Get your delivery and handling fees waived off on your order.',
              discountText: 'Save ₹35',
            ),
            const SizedBox(height: 12),
            _buildCouponCard(
              code: 'SAVE100',
              description: 'Flat ₹100 discount on cart value.',
              discountText: 'Save ₹100',
            ),
            const SizedBox(height: 12),
            _buildCouponCard(
              code: 'WELCOME50',
              description: 'Flat ₹50 off on your first store order.',
              discountText: 'Save ₹50',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCouponCard({required String code, required String description, required String discountText}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8FCEB),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFF8CE99A)),
                ),
                child: Text(
                  code,
                  style: const TextStyle(
                    fontFamily: 'Microgramma',
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF00392F),
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => _applyCouponCode(code),
                child: const Text(
                  'APPLY',
                  style: TextStyle(
                    fontFamily: 'Microgramma',
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFE53935),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            discountText,
            style: const TextStyle(
              fontFamily: 'Microgramma',
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: Color(0xFF2E7D32),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: const TextStyle(
              fontFamily: 'Microgramma',
              fontSize: 10,
              color: Color(0xFF555555),
            ),
          ),
        ],
      ),
    );
  }
}
