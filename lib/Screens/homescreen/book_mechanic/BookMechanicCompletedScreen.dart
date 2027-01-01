import 'package:flutter/material.dart';
import 'package:ob_park/widgets/liquid_glass_bottom_sheet.dart';
import 'package:ob_park/data/services/active_driver_trip_store.dart';
import 'package:ob_park/data/services/driver_booking_service.dart';
import 'package:ob_park/data/services/mechanic_service.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../HomeScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/Screens/stores/CartReceiptScreen.dart';
import 'package:ob_park/services/receipt_service.dart';
import 'package:ob_park/widgets/pressable.dart';

class BookMechanicCompletedScreen extends StatefulWidget {
  final String serviceTitle;
  final String paymentMethod;
  final int totalPaid;
  final String? bookingId;

  const BookMechanicCompletedScreen({
    super.key,
    this.serviceTitle = 'Full Car Service',
    this.paymentMethod = 'Pay After Service',
    this.totalPaid = 0,
    this.bookingId,
  });

  @override
  State<BookMechanicCompletedScreen> createState() =>
      _BookMechanicCompletedScreenState();
}

class _BookMechanicCompletedScreenState
    extends State<BookMechanicCompletedScreen> {
  static const Color primaryDark = AppColors.textPrimary;

  final GlobalKey _warrantyBtnKey = GlobalKey();
  final MechanicService _mechanicService = MechanicService();
  final DriverBookingService _bookingService = DriverBookingService();

  MechanicWarrantyDto? _warranty;
  MechanicQuoteDto? _quote;
  double? _bookingFinalFare;
  double? _bookingEstimatedFare;
  double? _paymentStatusAmount;
  String? _bookingCode;
  bool _isLoadingBilling = false;
  bool _isPaid = false;
  bool _isPaying = false;
  String? _activeOrderId;
  late final Razorpay _razorpay;

  bool get _hasActiveApprovedQuote =>
      _quote != null &&
      _quote!.totalAmount > 0 &&
      _quote!.status != 'REJECTED';

  double get _resolvedAmount {
    if (_bookingFinalFare != null && _bookingFinalFare! > 0) {
      return _bookingFinalFare!;
    }
    if (_hasActiveApprovedQuote && _quote!.status == 'APPROVED') {
      return _quote!.totalAmount;
    }
    if (_bookingEstimatedFare != null && _bookingEstimatedFare! > 0) {
      return _bookingEstimatedFare!;
    }
    if (_paymentStatusAmount != null && _paymentStatusAmount! > 0) {
      return _paymentStatusAmount!;
    }
    if (widget.totalPaid > 0) {
      return widget.totalPaid.toDouble();
    }
    return 0;
  }

  String get _displayAmount => '₹${_resolvedAmount.toStringAsFixed(0)}';

  @override
  void initState() {
    super.initState();
    ActiveDriverTripStore.instance.clear();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, (_) {});
    if (widget.paymentMethod == 'Razorpay (Online)') {
      _isPaid = true;
    }
    if (widget.bookingId != null && widget.bookingId!.isNotEmpty) {
      _loadCompletedBookingDetails();
    }
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  Future<void> _startRazorpayCheckout() async {
    final id = widget.bookingId;
    if (id == null || id.trim().isEmpty || _isPaying || _isPaid) return;
    setState(() => _isPaying = true);
    try {
      final init = await _bookingService.initiateBookingPayment(id);
      if (!mounted) return;
      _activeOrderId = init.orderId;
      _razorpay.open({
        'key': init.keyId,
        'amount': init.amount,
        'currency': init.currency,
        'order_id': init.orderId,
        'name': 'OBPARK',
        'description': 'Mechanic Repair (${_bookingCode ?? id})',
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isPaying = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> _handlePaymentSuccess(PaymentSuccessResponse response) async {
    final id = widget.bookingId;
    if (id == null || !mounted) return;
    try {
      await _bookingService.verifyBookingPayment(
        bookingId: id,
        razorpayOrderId: response.orderId ?? _activeOrderId ?? '',
        razorpayPaymentId: response.paymentId ?? '',
        razorpaySignature: response.signature ?? '',
      );
      if (!mounted) return;
      setState(() {
        _isPaid = true;
        _isPaying = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment verified! Booking marked as PAID.'),
          backgroundColor: AppColors.darkBackground,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isPaying = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    if (!mounted) return;
    setState(() => _isPaying = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(response.message ?? 'Payment cancelled or failed.'),
      ),
    );
  }

  Future<T?> _safeCall<T>(Future<T?> Function() fn) async {
    try {
      return await fn();
    } catch (_) {
      return null;
    }
  }

  Future<void> _loadCompletedBookingDetails() async {
    final id = widget.bookingId;
    if (id == null || id.trim().isEmpty) return;
    if (mounted) setState(() => _isLoadingBilling = true);
    try {
      final results = await Future.wait<dynamic>([
        _safeCall(() => _mechanicService.getWarranty(id)),
        _safeCall(() => _bookingService.getBookingById(id)),
        _safeCall(() => _bookingService.getBookingPaymentStatus(id)),
      ]);
      final warranty = results[0] as MechanicWarrantyDto?;
      final booking = results[1] as CustomerBookingResult?;
      final paymentStatus = results[2] as BookingPaymentStatusResult?;

      MechanicQuoteDto? quote;
      if (booking?.rawQuote != null) {
        quote = MechanicQuoteDto.fromJson(booking!.rawQuote!);
      } else {
        quote = await _safeCall(() => _mechanicService.getQuote(id));
      }

      if (!mounted) return;
      debugPrint(
        '[MECHANIC_BILLING] bookingId=$id quoteTotal=${quote?.totalAmount} '
        'finalFare=${booking?.finalFare} estimatedFare=${booking?.estimatedFare} '
        'paymentAmount=${paymentStatus?.amount} isPaid=${paymentStatus?.isPaid}',
      );
      setState(() {
        _warranty = warranty ?? _warranty;
        _quote = quote ?? _quote;
        if (booking != null) {
          if (booking.finalFare != null && booking.finalFare! > 0) {
            _bookingFinalFare = booking.finalFare;
          }
          if (booking.estimatedFare > 0) {
            _bookingEstimatedFare = booking.estimatedFare;
          }
          if (booking.bookingCode.isNotEmpty) {
            _bookingCode = booking.bookingCode;
          }
        }
        if (paymentStatus != null) {
          if (paymentStatus.isPaid) {
            _isPaid = true;
          }
          if (paymentStatus.amount != null && paymentStatus.amount! > 0) {
            _paymentStatusAmount = paymentStatus.amount;
          }
        }
        _isLoadingBilling = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoadingBilling = false);
    }
  }

  void _navigateToHome() {
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const ObparkHomeScreen()),
      (route) => false,
    );
  }

  Future<void> _showReviewPopupAndGoHome() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _MechanicReviewSheet(
        serviceTitle: widget.serviceTitle,
        onSubmit: (ratingStars, comment) async {
          if (widget.bookingId != null && widget.bookingId!.trim().isNotEmpty) {
            await _bookingService.rateBooking(
              bookingId: widget.bookingId!,
              ratingStars: ratingStars,
              feedbackComment:
                  comment.trim().isNotEmpty ? comment.trim() : null,
            );
          }
          if (!sheetContext.mounted) return;
          Navigator.of(sheetContext).pop();
          _navigateToHome();
        },
        onSkip: () {
          Navigator.of(sheetContext).pop();
          _navigateToHome();
        },
      ),
    );
  }

  Future<void> _showWarrantySheet() async {
    if (widget.bookingId == null) return;
    final reasonCtrl = TextEditingController();
    await showAnchoredGlassMenu<void>(
      context: context,
      anchorKey: _warrantyBtnKey,
      minWidth: 290,
      maxHeight: 330,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '7-Day Workmanship Warranty',
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: primaryDark,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(ctx),
                  child: const Icon(Icons.close, size: 18, color: primaryDark),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Status: ${_warranty?.status ?? 'ACTIVE'}${_warranty?.expiresAt != null ? ' • Expires: ${_warranty!.expiresAt}' : ''}',
              style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonCtrl,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: 'Describe issue to claim warranty...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: (_warranty?.isClaimed ?? false)
                    ? null
                    : () async {
                        final reason = reasonCtrl.text.trim();
                        if (reason.isEmpty) return;
                        try {
                          await _mechanicService.claimWarranty(
                            bookingId: widget.bookingId!,
                            claimReason: reason,
                          );
                          if (!mounted) return;
                          if (ctx.mounted) Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Warranty claim submitted!')),
                          );
                        } catch (e) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(e.toString())),
                          );
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.darkBackground,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  (_warranty?.isClaimed ?? false)
                      ? 'Warranty Already Claimed'
                      : 'Submit Warranty Claim',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const ObparkHomeScreen()),
            (route) => false,
          );
        }
      },
      child: Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: true,
        title: const Text(
          'Service Completed!',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 8.0),
              child: Text(
                'We hope you\'re satisfied with our service',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                      child: Container(
                        decoration: AppColors.neumorphicDecoration(borderRadius: 12),
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            const SizedBox(height: 10),

                            // Car Hero Graphic with Overlaid Green Checkmark Circle
                            SizedBox(
                              width: 220,
                              height: 130,
                              child: Stack(
                                children: [
                                  Center(
                                    child: Image.asset(
                                      'assets/images/Car1-3.png',
                                      width: 180,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  Positioned(
                                    top: 0,
                                    right: 20,
                                    child: Container(
                                      width: 48,
                                      height: 48,
                                      decoration: const BoxDecoration(
                                        color: AppColors.success,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Color(0x4000E676),
                                            blurRadius: 10,
                                            offset: Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: const Center(
                                        child: Icon(
                                          Icons.check_rounded,
                                          color: AppColors.brandContrast,
                                          size: 32,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 24),

                            // Real-Time Final Repair Bill & Payment Box
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE9EEEC),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.8),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _isPaid
                                              ? 'Total Paid'
                                              : (_quote?.status == 'REJECTED'
                                                  ? 'Base Visit Fee (Quote Rejected)'
                                                  : (_hasActiveApprovedQuote
                                                      ? 'Final Repair Total'
                                                      : 'Base Service / Visit Fee')),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontFamily: 'HelveticaNeue',
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: primaryDark,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        _isLoadingBilling &&
                                                _resolvedAmount <= 0
                                            ? 'Calculating...'
                                            : _displayAmount,
                                        style: const TextStyle(
                                          fontFamily: 'HelveticaNeue',
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: primaryDark,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (_quote != null &&
                                      _quote!.status != 'REJECTED' &&
                                      _quote!.items.isNotEmpty) ...[
                                    const SizedBox(height: 10),
                                    Divider(color: Colors.grey.shade200),
                                    const SizedBox(height: 6),
                                    ..._quote!.items.map(
                                      (item) => Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 4),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                '${item.name}${item.quantity > 1 ? ' x${item.quantity}' : ''}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 12.5,
                                                  color: Colors.grey.shade700,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              '₹${item.totalPrice.toStringAsFixed(0)}',
                                              style: const TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w600,
                                                color: primaryDark,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 10),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _isPaid
                                              ? 'Paid via Razorpay (Online)'
                                              : 'Settled (${widget.paymentMethod})',
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.success,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Icon(
                                        Icons.check_circle_rounded,
                                        color: AppColors.success,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    ),

                    // Action Buttons (Pay Now, View Invoice & Go Home)
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          if (!_isPaid &&
                              _resolvedAmount > 0 &&
                              widget.bookingId != null &&
                              widget.bookingId!.trim().isNotEmpty) ...[
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: OutlinedButton.icon(
                                onPressed:
                                    _isPaying ? null : _startRazorpayCheckout,
                                icon: const Icon(
                                  Icons.payment_rounded,
                                  color: primaryDark,
                                  size: 18,
                                ),
                                label: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    _isPaying
                                        ? 'Opening Razorpay...'
                                        : 'Pay Now ($_displayAmount)',
                                    maxLines: 1,
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.bold,
                                      color: primaryDark,
                                    ),
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                    color: primaryDark,
                                    width: 1.4,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                          // View Invoice / 7-Day Warranty Button
                          if (widget.bookingId != null &&
                              widget.bookingId!.isNotEmpty) ...[
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: OutlinedButton.icon(
                                key: _warrantyBtnKey,
                                onPressed: _showWarrantySheet,
                                icon: const Icon(Icons.verified_user_outlined,
                                    color: primaryDark, size: 18),
                                label: const FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    '7-Day Warranty & Claim',
                                    maxLines: 1,
                                    style: TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: primaryDark,
                                    ),
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: primaryDark, width: 1.2),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],

                          // View Invoice Button
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                final code = (_bookingCode != null &&
                                        _bookingCode!.trim().isNotEmpty)
                                    ? _bookingCode!.trim()
                                    : (widget.bookingId ?? 'MECH');
                                final items = (_quote != null &&
                                        _quote!.items.isNotEmpty)
                                    ? _quote!.items
                                        .map((e) => ReceiptLineItem(
                                              label: e.quantity > 1
                                                  ? '${e.name} (x${e.quantity})'
                                                  : e.name,
                                              amount: e.totalPrice > 0
                                                  ? e.totalPrice
                                                  : e.unitPrice,
                                            ))
                                        .toList()
                                    : <ReceiptLineItem>[
                                        ReceiptLineItem(
                                          label: widget.serviceTitle,
                                          amount: _resolvedAmount,
                                        ),
                                      ];
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => CartReceiptScreen(
                                      useBackButton: true,
                                      orderId: code,
                                      amount: _resolvedAmount,
                                      customReceiptData: ReceiptData(
                                        title: 'Service Receipt & Invoice',
                                        serviceType: 'Book Mechanic',
                                        bookingCode: code,
                                        bookingId: widget.bookingId,
                                        dateTime: DateTime.now(),
                                        crewName: 'OBCREW Mechanic',
                                        locationSummary:
                                            'Doorstep / Garage Service',
                                        serviceDetail: widget.serviceTitle,
                                        items: items,
                                        totalAmount: _resolvedAmount,
                                        paymentStatus:
                                            _isPaid ? 'PAID' : 'COMPLETED',
                                        paymentMethod: widget.paymentMethod,
                                      ),
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.receipt_long_rounded,
                                color: AppColors.brandContrast,
                                size: 18,
                              ),
                              label: const Text(
                                'View Invoice',
                                style: TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.brandContrast,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.white,
                                side: const BorderSide(
                                  color: AppColors.brandContrast,
                                  width: 1.2,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Go Home Button (triggers animated Review popup)
                          Pressable(
                            onTap: _showReviewPopupAndGoHome,
                            child: Container(
                              width: double.infinity,
                              height: 54,
                              decoration: AppColors.skeuomorphicCtaDecoration(
                                borderRadius: 10,
                              ),
                              child: const Center(
                                child: Text(
                                  'Go Home',
                                  style: TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.brandContrast,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      ),
    );
  }
}

class _MechanicReviewSheet extends StatefulWidget {
  final String serviceTitle;
  final Future<void> Function(int rating, String comment) onSubmit;
  final VoidCallback onSkip;

  const _MechanicReviewSheet({
    required this.serviceTitle,
    required this.onSubmit,
    required this.onSkip,
  });

  @override
  State<_MechanicReviewSheet> createState() => _MechanicReviewSheetState();
}

class _MechanicReviewSheetState extends State<_MechanicReviewSheet> {
  final TextEditingController _commentController = TextEditingController();
  int _rating = 5;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Color get _activeStarColor {
    if (_rating <= 2) return AppColors.error;
    if (_rating == 3) return const Color(0xFFD97706);
    return AppColors.success;
  }

  String get _moodLabel {
    switch (_rating) {
      case 1:
        return 'Needs Improvement';
      case 2:
        return 'Fair Experience';
      case 3:
        return 'Good Service';
      case 4:
        return 'Great Service!';
      case 5:
      default:
        return 'Excellent Service!';
    }
  }

  IconData get _moodIcon {
    if (_rating <= 2) return Icons.sentiment_dissatisfied_rounded;
    if (_rating == 3) return Icons.sentiment_satisfied_rounded;
    return Icons.sentiment_very_satisfied_rounded;
  }

  Future<void> _handleSubmit() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);
    try {
      await widget.onSubmit(_rating, _commentController.text);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Rate Your Service',
              style: TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.serviceTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),

            // Reactive Animated Stars
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                final starValue = index + 1;
                final isSelected = starValue <= _rating;
                final isExactTap = starValue == _rating;

                return GestureDetector(
                  onTap: () => setState(() => _rating = starValue),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: AnimatedScale(
                      scale: isExactTap ? 1.22 : (isSelected ? 1.06 : 0.92),
                      duration: Duration(milliseconds: 180 + (index * 35)),
                      curve: Curves.easeOutBack,
                      child: AnimatedRotation(
                        turns: isExactTap ? 0.03 : 0.0,
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutBack,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: _activeStarColor
                                          .withValues(alpha: 0.25),
                                      blurRadius: 12,
                                      spreadRadius: 1,
                                    ),
                                  ]
                                : null,
                          ),
                          child: Icon(
                            isSelected
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: 40,
                            color: isSelected
                                ? _activeStarColor
                                : Colors.grey.shade400,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 14),

            // Reactive Mood Badge
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: ScaleTransition(scale: anim, child: child),
              ),
              child: Container(
                key: ValueKey(_rating),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: _activeStarColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_moodIcon, size: 16, color: _activeStarColor),
                    const SizedBox(width: 6),
                    Text(
                      _moodLabel,
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: _activeStarColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Optional Feedback Field
            Container(
              decoration: BoxDecoration(
                color: AppColors.formCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: TextField(
                controller: _commentController,
                maxLines: 2,
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
                decoration: const InputDecoration(
                  hintText: 'Share a quick note about your mechanic (optional)',
                  hintStyle: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                  border: InputBorder.none,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _handleSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandPrimary,
                  foregroundColor: AppColors.brandContrast,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.brandContrast,
                        ),
                      )
                    : const Text(
                        'Submit & Go Home',
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: _isSubmitting ? null : widget.onSkip,
              child: const Text(
                'Skip & Go Home',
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
    );
  }
}
