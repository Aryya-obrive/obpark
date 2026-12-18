import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../../data/models/store_models.dart';
import '../../providers/cart_provider.dart';
import '../../providers/store_provider.dart';
import '../../providers/user_provider.dart';
import 'CartPaymentSuccessScreen.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class CartPaymentGatewayScreen extends ConsumerStatefulWidget {
  final double amount;

  const CartPaymentGatewayScreen({
    super.key,
    required this.amount,
  });

  @override
  ConsumerState<CartPaymentGatewayScreen> createState() => _CartPaymentGatewayScreenState();
}

class _CartPaymentGatewayScreenState extends ConsumerState<CartPaymentGatewayScreen> {
  late Razorpay _razorpay;
  bool _isProcessing = false;
  PaymentOrderResponseDto? _orderResponse;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initRazorpay();
    _fetchOrder();
  }

  void _initRazorpay() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  Future<void> _fetchOrder() async {
    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    final repo = ref.read(storeRepositoryProvider);
    final cartState = ref.read(cartProvider);

    try {
      final orderItems = cartState.items
          .map((i) => {
                'productId': i.productId ?? i.id,
                'quantity': i.quantity,
              })
          .toList();
      final order = await repo.createPaymentOrder(
        CreatePaymentOrderDto(
          items: orderItems,
          expectedAmount: widget.amount,
          gateway: 'RAZORPAY',
          couponCode: cartState.appliedCoupon,
        ),
      );
      if (mounted) {
        setState(() {
          _orderResponse = order;
          _isProcessing = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to initialize order: $e';
          _isProcessing = false;
        });
      }
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    setState(() => _isProcessing = true);
    final repo = ref.read(storeRepositoryProvider);
    final finalOrderId = response.orderId ?? _orderResponse?.orderId ?? 'order_${DateTime.now().millisecondsSinceEpoch}';
    final paymentId = response.paymentId ?? 'pay_${DateTime.now().millisecondsSinceEpoch}';
    final signature = response.signature ?? '';

    try {
      await repo.verifyPayment(
        VerifyPaymentDto(
          razorpayOrderId: finalOrderId,
          razorpayPaymentId: paymentId,
          razorpaySignature: signature,
        ),
      );
    } catch (e) {
      debugPrint('Backend payment verification log: $e');
    }

    if (!mounted) return;
    setState(() => _isProcessing = false);

    final success = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CartPaymentSuccessScreen(
          orderId: finalOrderId,
          paymentId: paymentId,
          amount: widget.amount,
        ),
      ),
    );

    if (success == true && mounted) {
      Navigator.pop(context, true);
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    if (!mounted) return;
    setState(() => _isProcessing = false);

    debugPrint('Razorpay Error: code=${response.code}, message=${response.message}');
    final rawMsg = response.message?.trim().toLowerCase() ?? '';
    final isCancelled = response.code == Razorpay.PAYMENT_CANCELLED ||
        rawMsg == 'undefined' ||
        rawMsg == 'null' ||
        rawMsg.isEmpty ||
        rawMsg.contains('cancelled') ||
        rawMsg.contains('canceled') ||
        rawMsg.contains('user back');

    final String displayMsg = isCancelled
        ? 'Payment cancelled'
        : (response.message != null && response.message!.isNotEmpty && rawMsg != 'undefined'
            ? response.message!
            : 'Payment could not be processed');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isCancelled ? Icons.info_outline : Icons.error_outline,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                displayMsg,
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: isCancelled ? AppColors.brandPrimary : AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Selected Wallet: ${response.walletName}'),
        backgroundColor: AppColors.darkBackground,
      ),
    );
  }

  void _openRazorpayCheckout() async {
    setState(() => _isProcessing = true);
    final repo = ref.read(storeRepositoryProvider);
    final cartState = ref.read(cartProvider);
    final userState = ref.read(userProvider);

    try {
      PaymentOrderResponseDto? order = _orderResponse;
      if (order == null || order.orderId.isEmpty) {
        final orderItems = cartState.items
            .map((i) => {
                  'productId': i.productId ?? i.id,
                  'quantity': i.quantity,
                })
            .toList();
        order = await repo.createPaymentOrder(
          CreatePaymentOrderDto(
            items: orderItems,
            expectedAmount: widget.amount,
            gateway: 'RAZORPAY',
            couponCode: cartState.appliedCoupon,
          ),
        );
        _orderResponse = order;
      }

      final keyId = order?.keyId;
      if (keyId == null || keyId.isEmpty) {
        throw Exception('Razorpay Key ID not received from backend. Please ensure backend has RAZORPAY_KEY_ID configured.');
      }

      // Calculate amount in paise (Razorpay expects sub-units)
      int amountInPaise;
      if (order != null && order.amount > 0) {
        if (order.amount >= (widget.amount * 50)) {
          amountInPaise = order.amount.round();
        } else {
          amountInPaise = (order.amount * 100).round();
        }
      } else {
        amountInPaise = (widget.amount * 100).round();
      }

      // Check if orderId is a valid Razorpay order string
      final rzpOrderId = order?.orderId;
      final String? validRzpOrderId = (rzpOrderId != null && rzpOrderId.startsWith('order_')) ? rzpOrderId : null;

      final options = <String, dynamic>{
        'key': keyId,
        'amount': amountInPaise,
        'name': 'OBPARK',
        'description': 'Purchase from OBPARK Store',
        if (validRzpOrderId != null) 'order_id': validRzpOrderId,
        'prefill': {
          'contact': userState.phoneNumber.replaceAll(RegExp(r'[^\d+]'), ''),
          'email': userState.email.isNotEmpty ? userState.email : 'customer@obpark.com',
        },
        'theme': {
          'color': '#135452',
        },
        'external': {
          'wallets': ['paytm']
        }
      };

      debugPrint('Opening Razorpay with options: key=$keyId, amount=$amountInPaise, order_id=$validRzpOrderId');
      _razorpay.open(options);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment Error: $e'),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F7),
      appBar: AppBar(
        backgroundColor: AppColors.brandPrimary,
        elevation: 0,
        leading: const CustomBackButton(color: Colors.white),
        title: const Text(
          'Payment Gateway',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.brandContrast,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: AppColors.brandContrast),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Price Summary Header
              _buildPriceSummaryHeader(),

              const SizedBox(height: 20),

              // 2. Main Gateway Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Razorpay Trusted Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.secondarySurface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.verified_user, size: 16, color: AppColors.brandContrast),
                            SizedBox(width: 8),
                            Text(
                              'Razorpay Official Secure Checkout',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Supported Methods Grid
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Payment Options Available:',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      _buildPaymentOptionTile(
                        icon: Icons.qr_code_scanner,
                        iconColor: AppColors.brandPrimary,
                        title: 'UPI & QR Code',
                        subtitle: 'Google Pay, PhonePe, Paytm, CRED, BHIM & more',
                        onTap: _openRazorpayCheckout,
                      ),
                      const SizedBox(height: 10),

                      _buildPaymentOptionTile(
                        icon: Icons.credit_card,
                        iconColor: const Color(0xFF1976D2),
                        title: 'Credit / Debit Cards',
                        subtitle: 'Visa, MasterCard, RuPay, Maestro & Diners',
                        onTap: _openRazorpayCheckout,
                      ),
                      const SizedBox(height: 10),

                      _buildPaymentOptionTile(
                        icon: Icons.account_balance,
                        iconColor: const Color(0xFF388E3C),
                        title: 'Netbanking',
                        subtitle: 'All Indian Banks (HDFC, ICICI, SBI, Axis, etc.)',
                        onTap: _openRazorpayCheckout,
                      ),
                      const SizedBox(height: 10),

                      _buildPaymentOptionTile(
                        icon: Icons.account_balance_wallet,
                        iconColor: AppColors.warning,
                        title: 'Digital Wallets',
                        subtitle: 'Paytm Wallet, Mobikwik & more',
                        onTap: _openRazorpayCheckout,
                      ),

                      const SizedBox(height: 24),

                      if (_errorMessage != null) ...[
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 10,
                            color: Colors.red,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Primary Launch Button
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _isProcessing ? null : _openRazorpayCheckout,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.brandPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
                          ),
                          child: _isProcessing
                              ? const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.brandContrast,
                                      ),
                                    ),
                                    SizedBox(width: 10),
                                    Text(
                                      'Connecting Gateway...',
                                      style: TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.brandContrast,
                                      ),
                                    ),
                                  ],
                                )
                              : Text(
                                  'PAY ₹${widget.amount.toStringAsFixed(2)} VIA RAZORPAY',
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.5,
                                    color: AppColors.brandContrast,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // 3. Razorpay Footer
              _buildRazorpayFooter(),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentOptionTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 9,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceSummaryHeader() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.brandPrimary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.brandContrast.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Text(
                        'O',
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          color: AppColors.brandContrast,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'OBPARK',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      color: AppColors.brandContrast,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Amount Payable',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 11,
                      color: AppColors.brandContrast,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹${widget.amount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: AppColors.brandContrast,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.secondarySurface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle, size: 14, color: AppColors.brandContrast),
                    SizedBox(width: 4),
                    Text(
                      'Gateway Fee Waived',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: AppColors.brandContrast,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRazorpayFooter() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock, size: 14, color: Colors.grey.shade600),
            const SizedBox(width: 6),
            Text(
              '100% Secure 256-Bit SSL Encryption',
              style: TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Secured by Razorpay Payments India',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 9,
            color: Colors.grey.shade500,
          ),
        ),
      ],
    );
  }
}
