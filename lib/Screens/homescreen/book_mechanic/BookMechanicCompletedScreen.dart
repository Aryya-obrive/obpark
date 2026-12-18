import 'package:flutter/material.dart';
import 'package:ob_park/widgets/liquid_glass_bottom_sheet.dart';
import 'package:ob_park/data/services/active_driver_trip_store.dart';
import 'package:ob_park/data/services/driver_booking_service.dart';
import 'package:ob_park/data/services/mechanic_service.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../HomeScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/services/receipt_service.dart';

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

  int _rating = 5;
  final MechanicService _mechanicService = MechanicService();
  final DriverBookingService _bookingService = DriverBookingService();
  late final Razorpay _razorpay;

  MechanicWarrantyDto? _warranty;
  MechanicQuoteDto? _quote;
  double? _bookingFinalFare;
  double? _bookingEstimatedFare;
  double? _paymentStatusAmount;
  String? _bookingCode;
  bool _isSubmittingRating = false;
  bool _ratingSubmitted = false;
  bool _isLoadingBilling = false;
  bool _isPaying = false;
  bool _isPaid = false;
  String? _activeOrderId;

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

  Future<void> _submitRating() async {
    if (widget.bookingId == null || _isSubmittingRating || _ratingSubmitted) {
      return;
    }
    setState(() => _isSubmittingRating = true);
    try {
      await _bookingService.rateBooking(
        bookingId: widget.bookingId!,
        ratingStars: _rating,
      );
      if (!mounted) return;
      setState(() {
        _ratingSubmitted = true;
        _isSubmittingRating = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thank you! Your rating has been submitted.')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmittingRating = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> _showWarrantySheet() async {
    if (widget.bookingId == null) return;
    final reasonCtrl = TextEditingController();
    await showLiquidGlassBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          20 + MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '7-Day Workmanship Warranty',
              style: TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: primaryDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Status: ${_warranty?.status ?? 'ACTIVE'}${_warranty?.expiresAt != null ? ' • Expires: ${_warranty!.expiresAt}' : ''}',
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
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

  String get _ratingLabel {
    switch (_rating) {
      case 1:
        return 'Poor';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
        return 'Very Good!';
      case 5:
      default:
        return 'Excellent!';
    }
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
      backgroundColor: AppColors.brandPrimary,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top Header Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  const Text(
                    'Service Completed!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      color: AppColors.brandContrast,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'We hope you\'re satisfied with our service',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      color: AppColors.brandContrast.withOpacity(0.85),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),

            // Main White Container Card Body
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(28),
                    topRight: Radius.circular(28),
                  ),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24.0),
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
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.grey.shade200),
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
                                  const SizedBox(height: 8),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _isPaid
                                              ? 'Paid via Razorpay (Online)'
                                              : 'Payment pending • Pay in-app',
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w500,
                                            color: _isPaid
                                                ? const Color(0xFF008944)
                                                : Colors.orange.shade800,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Icon(
                                        _isPaid
                                            ? Icons.check_circle_rounded
                                            : Icons.schedule_rounded,
                                        color: _isPaid
                                            ? AppColors.success
                                            : Colors.orange.shade700,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                  if (widget.bookingId != null &&
                                      widget.bookingId!.trim().isNotEmpty) ...[
                                    const SizedBox(height: 14),
                                    SizedBox(
                                      width: double.infinity,
                                      height: 46,
                                      child: OutlinedButton.icon(
                                        onPressed: (_isPaid || _isPaying)
                                            ? null
                                            : _startRazorpayCheckout,
                                        icon: Icon(
                                          _isPaid
                                              ? Icons.verified
                                              : Icons.payment,
                                          color: _isPaid
                                              ? AppColors.success
                                              : primaryDark,
                                          size: 18,
                                        ),
                                        label: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            _isPaid
                                                ? 'Paid ($_displayAmount)'
                                                : (_isPaying
                                                    ? 'Opening Razorpay...'
                                                    : 'Pay Now ($_displayAmount)'),
                                            maxLines: 1,
                                            style: TextStyle(
                                              fontFamily: 'HelveticaNeue',
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                              color: _isPaid
                                                  ? AppColors.success
                                                  : primaryDark,
                                            ),
                                          ),
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          side: BorderSide(
                                            color: _isPaid
                                                ? AppColors.success
                                                : primaryDark,
                                            width: 1.4,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),

                            const SizedBox(height: 28),

                            // Rate Your Experience Section
                            const Text(
                              'Rate your experience',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: primaryDark,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Star Rating Bar
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(5, (index) {
                                final starValue = index + 1;
                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _rating = starValue;
                                    });
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 6.0),
                                    child: Icon(
                                      starValue <= _rating
                                          ? Icons.star_rounded
                                          : Icons.star_outline_rounded,
                                      color: starValue <= _rating
                                          ? AppColors.success
                                          : Colors.grey.shade300,
                                      size: 38,
                                    ),
                                  ),
                                );
                              }),
                            ),
                            const SizedBox(height: 10),

                            Text(
                              _ratingLabel,
                              style: const TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: primaryDark,
                              ),
                            ),

                            if (widget.bookingId != null &&
                                widget.bookingId!.isNotEmpty) ...[
                              const SizedBox(height: 14),
                              SizedBox(
                                width: 200,
                                height: 40,
                                child: ElevatedButton(
                                  onPressed: (_isSubmittingRating || _ratingSubmitted)
                                      ? null
                                      : _submitRating,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.brandPrimary,
                                    foregroundColor: AppColors.brandContrast,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: Text(
                                    _ratingSubmitted
                                        ? 'Rating Submitted'
                                        : (_isSubmittingRating
                                            ? 'Submitting...'
                                            : 'Submit Rating'),
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],

                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),

                    // Action Buttons (View Invoice & Book Again)
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          // View Invoice / 7-Day Warranty Button
                          if (widget.bookingId != null &&
                              widget.bookingId!.isNotEmpty) ...[
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: OutlinedButton.icon(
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
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],

                          // Download Receipt & Invoice Button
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
                                ReceiptService.downloadAndPreviewReceipt(
                                  context,
                                  ReceiptData(
                                    title: 'Service Receipt & Invoice',
                                    serviceType: 'Book Mechanic',
                                    bookingCode: code,
                                    bookingId: widget.bookingId,
                                    dateTime: DateTime.now(),
                                    crewName: 'OBCREW Mechanic',
                                    locationSummary: 'Doorstep / Garage Service',
                                    serviceDetail: widget.serviceTitle,
                                    items: items,
                                    totalAmount: _resolvedAmount,
                                    paymentStatus:
                                        _isPaid ? 'Paid' : 'Completed',
                                    paymentMethod: widget.paymentMethod,
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.receipt_long_rounded,
                                color: AppColors.brandContrast,
                                size: 18,
                              ),
                              label: const Text(
                                'Download Receipt & Invoice',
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
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Book Again Gradient Button
                          GestureDetector(
                            onTap: () {
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const ObparkHomeScreen(),
                                ),
                                (route) => false,
                              );
                            },
                            child: Container(
                              width: double.infinity,
                              height: 52,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [AppColors.brandPrimary, AppColors.brandPrimary],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.brandPrimary.withOpacity(0.3),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Center(
                                child: Text(
                                  'Book Again',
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
            ),
          ],
        ),
      ),
      ),
    );
  }
}
