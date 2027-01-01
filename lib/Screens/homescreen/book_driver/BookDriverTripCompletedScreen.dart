import 'package:flutter/material.dart';
import 'package:ob_park/data/services/active_driver_trip_store.dart';
import 'package:ob_park/data/services/driver_booking_service.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../HomeScreen.dart';
import 'BookDriverPreferenceScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/Screens/stores/CartReceiptScreen.dart';
import 'package:ob_park/services/receipt_service.dart';

class BookDriverTripCompletedScreen extends StatefulWidget {
  final DriverPreferenceOption driverPreference;
  final String pickupLocation;
  final String dropoffLocation;
  final String tripType;
  final String? bookingId;
  final String? bookingCode;
  final String? driverName;
  final double? estimatedFare;

  const BookDriverTripCompletedScreen({
    super.key,
    required this.driverPreference,
    required this.pickupLocation,
    required this.dropoffLocation,
    required this.tripType,
    this.bookingId,
    this.bookingCode,
    this.driverName,
    this.estimatedFare,
  });

  @override
  State<BookDriverTripCompletedScreen> createState() =>
      _BookDriverTripCompletedScreenState();
}

class _BookDriverTripCompletedScreenState
    extends State<BookDriverTripCompletedScreen> {
  static const Color primaryDark = AppColors.textPrimary;
  static const Color accentGreen = AppColors.secondarySurface;
  static const Color borderColor = AppColors.border;

  final DriverBookingService _bookingService = DriverBookingService();

  bool _isPaid = false;
  bool _isPaying = false;
  String? _activeOrderId;
  late final Razorpay _razorpay;

  String get _displayDriverName =>
      (widget.driverName != null && widget.driverName!.trim().isNotEmpty)
          ? widget.driverName!.trim()
          : 'OBCREW Driver';

  String get _displayFare {
    if (widget.estimatedFare != null && widget.estimatedFare! > 0) {
      return '₹${widget.estimatedFare!.toStringAsFixed(0)}';
    }
    return widget.driverPreference.priceText;
  }

  @override
  void initState() {
    super.initState();
    ActiveDriverTripStore.instance.clear();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, (_) {});
    _checkPaymentStatus();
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
        'description': 'Trip Fare (${widget.bookingCode ?? id})',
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

  Future<void> _checkPaymentStatus() async {
    final id = widget.bookingId;
    if (id == null || id.trim().isEmpty) return;
    final status = await _bookingService.getBookingPaymentStatus(id);
    if (!mounted || status == null) return;
    if (status.isPaid) {
      setState(() => _isPaid = true);
    }
  }

  void _goHome() {
    ActiveDriverTripStore.instance.clear();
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
      builder: (sheetContext) => _DriverReviewSheet(
        driverName: _displayDriverName,
        tripSummary: '${widget.tripType} • ${widget.driverPreference.title}',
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
          _goHome();
        },
        onSkip: () {
          Navigator.of(sheetContext).pop();
          _goHome();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goHome();
      },
      child: Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              child: Column(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.success,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 36,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Trip Completed!',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.bookingCode != null
                        ? 'Booking ${widget.bookingCode} • Thank you for riding with OBPARK'
                        : 'Thank you for riding with OBPARK',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 11,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            // Neumorphic Rounded Summary Sheet + Bottom Pinned Actions
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                      // Trip Summary Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: AppColors.neumorphicDecoration(borderRadius: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Trip Summary',
                                  style: TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: primaryDark,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accentGreen,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    _displayFare,
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: primaryDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 20, color: borderColor),
                            _summaryRow(
                              Icons.person_outline,
                              'Driver',
                              _displayDriverName,
                            ),
                            const SizedBox(height: 10),
                            _summaryRow(
                              Icons.my_location,
                              'Pickup',
                              widget.pickupLocation,
                            ),
                            const SizedBox(height: 10),
                            _summaryRow(
                              Icons.location_on_outlined,
                              'Drop-off',
                              widget.dropoffLocation,
                            ),
                            const SizedBox(height: 10),
                            _summaryRow(
                              Icons.alt_route,
                              'Trip Type',
                              '${widget.tripType} • ${widget.driverPreference.title}',
                            ),
                            const SizedBox(height: 10),
                            _summaryRow(
                              Icons.verified_outlined,
                              'Payment',
                              _isPaid
                                  ? 'Paid via Razorpay (Online)'
                                  : 'Settled (Cash / Online)',
                            ),
                          ],
                        ),
                      ),
                          ],
                        ),
                      ),
                    ),

                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (!_isPaid &&
                                widget.bookingId != null &&
                                widget.bookingId!.trim().isNotEmpty) ...[
                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: OutlinedButton.icon(
                                  onPressed: _isPaying
                                      ? null
                                      : _startRazorpayCheckout,
                                  icon: const Icon(
                                    Icons.payment_rounded,
                                    color: AppColors.brandContrast,
                                    size: 18,
                                  ),
                                  label: Text(
                                    _isPaying
                                        ? 'Opening Razorpay...'
                                        : 'Pay Fare Online${widget.estimatedFare != null && widget.estimatedFare! > 0 ? ' ($_displayFare)' : ''}',
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.brandContrast,
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(
                                      color: AppColors.brandContrast,
                                      width: 1.3,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  final code = (widget.bookingCode != null &&
                                          widget.bookingCode!.trim().isNotEmpty)
                                      ? widget.bookingCode!.trim()
                                      : (widget.bookingId ?? 'TRIP');
                                  final fare = widget.estimatedFare ?? 0;
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => CartReceiptScreen(
                                        useBackButton: true,
                                        orderId: code,
                                        amount: fare,
                                        customReceiptData: ReceiptData(
                                          title: 'Trip Receipt & Invoice',
                                          serviceType: 'Book Driver',
                                          bookingCode: code,
                                          bookingId: widget.bookingId,
                                          dateTime: DateTime.now(),
                                          crewName: _displayDriverName,
                                          locationSummary:
                                              '${widget.pickupLocation} -> ${widget.dropoffLocation}',
                                          serviceDetail:
                                              '${widget.tripType} (${widget.driverPreference.title})',
                                          items: [
                                            ReceiptLineItem(
                                              label:
                                                  'Driver Trip Fare (${widget.driverPreference.title})',
                                              amount: fare,
                                            ),
                                          ],
                                          totalAmount: fare,
                                          paymentStatus:
                                              _isPaid ? 'PAID' : 'COMPLETED',
                                          paymentMethod: _isPaid
                                              ? 'Razorpay'
                                              : 'Cash / Online',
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
                                    fontSize: 13,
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
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                onPressed: _showReviewPopupAndGoHome,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.brandPrimary,
                                  foregroundColor: AppColors.brandContrast,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: const Text(
                                  'Go Home',
                                  style: TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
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
          ],
        ),
      ),
      ),
    );
  }

  Widget _summaryRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: primaryDark),
        const SizedBox(width: 10),
        SizedBox(
          width: 72,
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: primaryDark,
            ),
          ),
        ),
      ],
    );
  }
}

class _DriverReviewSheet extends StatefulWidget {
  final String driverName;
  final String tripSummary;
  final Future<void> Function(int rating, String comment) onSubmit;
  final VoidCallback onSkip;

  const _DriverReviewSheet({
    required this.driverName,
    required this.tripSummary,
    required this.onSubmit,
    required this.onSkip,
  });

  @override
  State<_DriverReviewSheet> createState() => _DriverReviewSheetState();
}

class _DriverReviewSheetState extends State<_DriverReviewSheet> {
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
        return 'Fair Trip';
      case 3:
        return 'Good Trip';
      case 4:
        return 'Great Ride!';
      case 5:
      default:
        return 'Excellent Ride!';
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
            Text(
              'Rate ${widget.driverName}',
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.tripSummary,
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
                  hintText: 'Share a quick note about your driver (optional)',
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
