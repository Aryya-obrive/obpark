import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../../data/models/store_models.dart';
import '../../data/services/customer_garage_service.dart';
import '../../providers/cart_provider.dart';
import '../../providers/store_provider.dart';
import '../../providers/user_provider.dart';
import 'CartPaymentFailedScreen.dart';
import 'CartPaymentSuccessScreen.dart';

class CartPaymentGatewayScreen extends ConsumerStatefulWidget {
  final double amount;

  const CartPaymentGatewayScreen({
    super.key,
    required this.amount,
  });

  @override
  ConsumerState<CartPaymentGatewayScreen> createState() =>
      _CartPaymentGatewayScreenState();
}

enum _GatewayPaymentMethod {
  upi(
    id: 'upi',
    title: 'UPI & QR Code',
    subtitle: 'Google Pay, PhonePe, Paytm, CRED & BHIM',
    icon: Icons.qr_code_scanner_rounded,
  ),
  card(
    id: 'card',
    title: 'Credit / Debit Card',
    subtitle: 'Visa, MasterCard, RuPay & Amex',
    icon: Icons.credit_card_rounded,
  ),
  netbanking(
    id: 'netbanking',
    title: 'Netbanking',
    subtitle: 'HDFC, ICICI, SBI, Axis & all major banks',
    icon: Icons.account_balance_rounded,
  ),
  wallet(
    id: 'wallet',
    title: 'Digital Wallets',
    subtitle: 'Paytm Wallet, Amazon Pay & Mobikwik',
    icon: Icons.account_balance_wallet_outlined,
  );

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  const _GatewayPaymentMethod({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}

class _CartPaymentGatewayScreenState
    extends ConsumerState<CartPaymentGatewayScreen> {
  static const Color _recessedWellColor = Color(0xFFE9EEEC);

  late Razorpay _razorpay;
  bool _isProcessing = false;
  bool _isVerifyingPayment = false;
  PaymentOrderResponseDto? _orderResponse;
  String? _errorMessage;
  _GatewayPaymentMethod _selectedMethod = _GatewayPaymentMethod.upi;

  @override
  void initState() {
    super.initState();
    _initRazorpay();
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

  Future<Map<String, dynamic>> _resolveShippingAddress() async {
    final cartState = ref.read(cartProvider);
    final userState = ref.read(userProvider);
    Map<String, dynamic>? selected = cartState.selectedAddress;

    if (selected == null) {
      try {
        final remote = await CustomerGarageService().getAddresses();
        if (remote.isNotEmpty) {
          final def = remote.firstWhere(
            (a) => a.isDefault,
            orElse: () => remote.first,
          );
          selected = def.toUiMap();
          ref.read(cartProvider.notifier).setAddress(selected);
        }
      } catch (_) {}
    }

    if (selected == null) {
      throw Exception('Please select or add a delivery address in your cart first.');
    }

    final house = selected['houseNo']?.toString().trim() ?? '';
    final street = selected['streetAddress']?.toString().trim() ??
        selected['fullAddress']?.toString().trim() ??
        selected['address']?.toString().trim() ??
        '';
    final line1 = [house, street].where((s) => s.isNotEmpty).join(', ').trim();

    final city = selected['city']?.toString().trim() ?? '';
    final pinMatch = RegExp(r'\b\d{6}\b').firstMatch(
      '${selected['zipCode'] ?? ''} ${selected['fullAddress'] ?? ''} $street',
    );
    final zipCode = (selected['zipCode']?.toString().trim().isNotEmpty == true)
        ? selected['zipCode'].toString().trim()
        : (pinMatch?.group(0) ?? '');
    if (city.isEmpty || zipCode.isEmpty) {
      throw Exception('Please select or add a delivery address with a valid city and 6-digit PIN code.');
    }

    final fullName = (selected['name']?.toString().trim().isNotEmpty == true)
        ? selected['name'].toString().trim()
        : userState.name.trim();
    if (fullName.isEmpty) {
      throw Exception('Please add your name in Profile or delivery address before paying.');
    }
    final nameParts = fullName.split(RegExp(r'\s+'));
    final firstName = selected['firstName']?.toString().trim().isNotEmpty == true
        ? selected['firstName'].toString().trim()
        : nameParts.first;
    final lastName = selected['lastName']?.toString().trim().isNotEmpty == true
        ? selected['lastName'].toString().trim()
        : (nameParts.length > 1 ? nameParts.sublist(1).join(' ') : firstName);

    final phone = (selected['phoneNumber']?.toString().trim().isNotEmpty == true)
        ? selected['phoneNumber'].toString().trim()
        : ((selected['contact']?.toString().trim().isNotEmpty == true)
            ? selected['contact'].toString().trim()
            : userState.phoneNumber.trim());
    if (phone.isEmpty) {
      throw Exception('Please add a contact phone number to your delivery address or profile.');
    }

    final email = (selected['email']?.toString().trim().isNotEmpty == true)
        ? selected['email'].toString().trim()
        : userState.email.trim();
    if (email.isEmpty) {
      throw Exception('Please add your email address in Profile before paying.');
    }

    final landmark = selected['landmark']?.toString().trim();
    final stateName = selected['state']?.toString().trim().isNotEmpty == true
        ? selected['state'].toString().trim()
        : city;

    return {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'address': line1.isNotEmpty ? line1 : city,
      if (landmark != null && landmark.isNotEmpty) 'apartment': landmark,
      'city': city,
      'state': stateName,
      'country': 'IN',
      'postalCode': zipCode,
    };
  }

  Future<void> _openFailedScreen({
    String? orderId,
    required String errorMessage,
  }) async {
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CartPaymentFailedScreen(
          orderId: orderId,
          amount: widget.amount,
          errorMessage: errorMessage,
        ),
      ),
    );
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    setState(() {
      _isProcessing = true;
      _isVerifyingPayment = true;
      _errorMessage = null;
    });
    final repo = ref.read(storeRepositoryProvider);
    final finalOrderId = (response.orderId ?? _orderResponse?.orderId ?? '').trim();
    final paymentId = (response.paymentId ?? '').trim();
    final signature = (response.signature ?? '').trim();

    if (finalOrderId.isEmpty || paymentId.isEmpty) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _isVerifyingPayment = false;
        _orderResponse = null;
      });
      await _openFailedScreen(
        orderId: finalOrderId,
        errorMessage:
            'Missing order or payment confirmation from gateway. No charge was confirmed.',
      );
      return;
    }

    try {
      await repo.verifyPayment(
        VerifyPaymentDto(
          razorpayOrderId: finalOrderId,
          razorpayPaymentId: paymentId,
          razorpaySignature: signature,
        ),
      );
    } catch (e) {
      debugPrint('Backend payment verification failed: $e');
      if (!mounted) return;
      final cleanError = e.toString().replaceFirst('Exception: ', '').trim();
      setState(() {
        _isProcessing = false;
        _isVerifyingPayment = false;
        _orderResponse = null;
      });
      await _openFailedScreen(
        orderId: finalOrderId,
        errorMessage: cleanError.isNotEmpty
            ? cleanError
            : 'Payment verification failed. Please retry.',
      );
      return;
    }

    if (!mounted) return;
    // Capture snapshot before emptying the cart so the receipt keeps full details.
    final cartState = ref.read(cartProvider);
    final cartNotifier = ref.read(cartProvider.notifier);
    final receiptSnapshot = CartReceiptSnapshot.fromCart(
      cartState,
      cartNotifier,
      overrideAmount: widget.amount,
    );
    await cartNotifier.clearCart(syncBackend: true);

    if (!mounted) return;
    setState(() {
      _isProcessing = false;
      _isVerifyingPayment = false;
    });

    await Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => CartPaymentSuccessScreen(
          orderId: finalOrderId,
          paymentId: paymentId,
          amount: widget.amount,
          receiptSnapshot: receiptSnapshot,
          clearCartOnSuccess: false,
        ),
      ),
    );
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    if (!mounted) return;
    final failedOrderId = _orderResponse?.orderId;
    setState(() {
      _isProcessing = false;
      _isVerifyingPayment = false;
      _orderResponse = null;
    });

    final rawMsg = response.message?.trim().toLowerCase() ?? '';
    final isCancelled = response.code == Razorpay.PAYMENT_CANCELLED ||
        rawMsg == 'undefined' ||
        rawMsg == 'null' ||
        rawMsg.isEmpty ||
        rawMsg.contains('cancelled') ||
        rawMsg.contains('canceled') ||
        rawMsg.contains('user back');

    final String displayMsg = isCancelled
        ? 'Payment was cancelled before completion.'
        : (response.message != null &&
                response.message!.isNotEmpty &&
                rawMsg != 'undefined'
            ? response.message!
            : 'Payment could not be processed. Please try again.');

    _openFailedScreen(
      orderId: failedOrderId,
      errorMessage: displayMsg,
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
        final shippingAddress = await _resolveShippingAddress();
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
            shippingAddress: shippingAddress,
          ),
        );
        _orderResponse = order;
      }

      if (order == null || order.orderId.isEmpty) {
        throw Exception('Could not create Razorpay payment order.');
      }

      final envKeyId = const String.fromEnvironment(
        'RAZORPAY_KEY_ID',
        defaultValue: '',
      ).trim();
      final keyId = (order.keyId != null && order.keyId!.trim().isNotEmpty)
          ? order.keyId!.trim()
          : envKeyId;
      if (keyId.isEmpty) {
        throw Exception(
          'Backend order (${order.orderId}) did not include a Razorpay Key ID. '
          'Ensure /payment/create returns keyId matching /bookings/:id/payment/initiate.',
        );
      }

      int amountInPaise;
      if (order.amount > 0) {
        if (order.amount >= (widget.amount * 50)) {
          amountInPaise = order.amount.round();
        } else {
          amountInPaise = (order.amount * 100).round();
        }
      } else {
        amountInPaise = (widget.amount * 100).round();
      }

      final rzpOrderId = order.orderId;
      final String? validRzpOrderId =
          rzpOrderId.startsWith('order_') ? rzpOrderId : null;

      final options = <String, dynamic>{
        'key': keyId,
        'amount': amountInPaise,
        'name': 'OBPARK',
        'description': 'Purchase from OBPARK Store',
        if (validRzpOrderId != null) 'order_id': validRzpOrderId,
        'prefill': {
          'contact': userState.phoneNumber.replaceAll(RegExp(r'[^\d+]'), ''),
          if (userState.email.trim().isNotEmpty) 'email': userState.email.trim(),
          'method': _selectedMethod.id,
        },
        'theme': {
          'color': '#2A2720',
        },
        'external': {
          'wallets': ['paytm'],
        },
      };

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
    final cartState = ref.watch(cartProvider);

    if (_isVerifyingPayment) {
      return PopScope(
        canPop: false,
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 82,
                      height: 82,
                      decoration: BoxDecoration(
                        color: AppColors.formCard,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Center(
                        child: SizedBox(
                          width: 34,
                          height: 34,
                          child: CircularProgressIndicator(
                            strokeWidth: 3.2,
                            color: AppColors.brandContrast,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Verifying Payment...',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Confirming your transaction with OBPARK.\nPlease wait and do not close this screen.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const CustomBackButton(),
        title: const Text(
          'Secure Checkout',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Neumorphic Amount Payable Invoice Card (NO app logo)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: AppColors.neumorphicDecoration(borderRadius: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${cartState.itemCount} ${cartState.itemCount == 1 ? 'ITEM' : 'ITEMS'} IN ORDER',
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.brandPrimary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.verified_user_outlined,
                                size: 13,
                                color: AppColors.brandContrast,
                              ),
                              SizedBox(width: 5),
                              Text(
                                'Fee Waived',
                                style: TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.brandContrast,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Recessed well for exact total
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: _recessedWellColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Amount Payable',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            '₹${widget.amount.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppColors.brandContrast,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // 2. Interactive Neumorphic Payment Method Selector
              const Text(
                'CHOOSE PAYMENT METHOD',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),

              ..._GatewayPaymentMethod.values.map((method) {
                final bool isSelected = _selectedMethod == method;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Pressable(
                    onTap: () => setState(() => _selectedMethod = method),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: isSelected
                              ? [
                                  const Color(0xFFFFFFFF),
                                  AppColors.secondarySurface,
                                ]
                              : const [
                                  Color(0xFFF8FAF9),
                                  Color(0xFFEDF1EE),
                                ],
                        ),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.brandContrast
                              : Colors.white.withValues(alpha: 0.8),
                          width: isSelected ? 1.5 : 1.0,
                        ),
                        boxShadow: [
                          const BoxShadow(
                            color: Colors.white,
                            offset: Offset(-5, -5),
                            blurRadius: 12,
                          ),
                          BoxShadow(
                            color: const Color(0xFF1F2D2A).withValues(
                              alpha: isSelected ? 0.14 : 0.10,
                            ),
                            offset: const Offset(5, 5),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.brandPrimary
                                  : _recessedWellColor,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              method.icon,
                              size: 20,
                              color: AppColors.brandContrast,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  method.title,
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  method.subtitle,
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected
                                  ? AppColors.brandContrast
                                  : Colors.transparent,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.brandContrast
                                    : AppColors.textSecondary,
                                width: 1.6,
                              ),
                            ),
                            child: isSelected
                                ? const Icon(
                                    Icons.check,
                                    size: 13,
                                    color: AppColors.brandPrimary,
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),

              if (_errorMessage != null) ...[
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.error.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Text(
                    _errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 11.5,
                      color: AppColors.error,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 16),

              // 3. Pay CTA Button
              Pressable(
                enabled: !_isProcessing,
                onTap: _isProcessing ? null : _openRazorpayCheckout,
                child: Container(
                  width: double.infinity,
                  height: 54,
                  decoration: AppColors.skeuomorphicCtaDecoration(
                    borderRadius: 10,
                  ),
                  child: Center(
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
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.brandContrast,
                                ),
                              ),
                            ],
                          )
                        : Text(
                            'Pay ₹${widget.amount.toStringAsFixed(2)} via ${_selectedMethod.title}',
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.brandContrast,
                            ),
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // 4. SSL Security Footer
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                  SizedBox(width: 6),
                  Text(
                    '256-Bit SSL Encrypted • Secured by Razorpay',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
