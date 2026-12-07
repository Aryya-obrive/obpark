import 'package:flutter/material.dart';
import 'package:ob_park/data/services/active_driver_trip_store.dart';
import 'package:ob_park/data/services/driver_booking_service.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../HomeScreen.dart';
import 'BookDriverPreferenceScreen.dart';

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
  static const Color primaryDark = Color(0xFF00392F);
  static const Color accentGreen = Color(0xFFE8F7F0);
  static const Color borderColor = Color(0xFFE5ECE9);

  final DriverBookingService _bookingService = DriverBookingService();
  final TextEditingController _commentController = TextEditingController();
  late final Razorpay _razorpay;

  int _selectedStars = 5;
  bool _isSubmitting = false;
  bool _isPaying = false;
  bool _isPaid = false;
  String? _activeOrderId;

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
    _commentController.dispose();
    super.dispose();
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
          backgroundColor: primaryDark,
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

  void _goHome() {
    ActiveDriverTripStore.instance.clear();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const ObparkHomeScreen()),
      (route) => false,
    );
  }

  Future<void> _submitRatingAndGoHome() async {
    if (widget.bookingId == null || widget.bookingId!.trim().isEmpty) {
      _goHome();
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await _bookingService.rateBooking(
        bookingId: widget.bookingId!,
        ratingStars: _selectedStars,
        feedbackComment: _commentController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Thanks for rating your driver!'),
          backgroundColor: primaryDark,
        ),
      );
      _goHome();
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
    return Scaffold(
      backgroundColor: primaryDark,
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
                      color: Color(0xFF00C853),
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
                      fontFamily: 'Microgramma',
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
                      fontFamily: 'Microgramma',
                      fontSize: 11,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            // White Rounded Summary & Rating Card
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Trip Summary Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FBFB),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: borderColor, width: 1.2),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Trip Summary',
                                  style: TextStyle(
                                    fontFamily: 'Microgramma',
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
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    _displayFare,
                                    style: const TextStyle(
                                      fontFamily: 'Microgramma',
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
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Rate Your Driver Section
                      Text(
                        'Rate $_displayDriverName',
                        style: const TextStyle(
                          fontFamily: 'Microgramma',
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: primaryDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Tap a star to rate your trip experience',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF607D8B),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (index) {
                          final starValue = index + 1;
                          final filled = starValue <= _selectedStars;
                          return IconButton(
                            onPressed: _isSubmitting
                                ? null
                                : () =>
                                    setState(() => _selectedStars = starValue),
                            icon: Icon(
                              filled ? Icons.star : Icons.star_border,
                              color: Colors.amber,
                              size: 38,
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _commentController,
                        maxLines: 3,
                        enabled: !_isSubmitting,
                        decoration: InputDecoration(
                          hintText: 'Optional feedback comment...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: borderColor),
                          ),
                        ),
                      ),

                      const SizedBox(height: 22),

                      if (widget.bookingId != null &&
                          widget.bookingId!.trim().isNotEmpty) ...[
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: OutlinedButton.icon(
                            onPressed:
                                (_isPaid || _isPaying) ? null : _startRazorpayCheckout,
                            icon: Icon(
                              _isPaid ? Icons.verified : Icons.payment,
                              color: _isPaid ? const Color(0xFF00C853) : primaryDark,
                              size: 18,
                            ),
                            label: Text(
                              _isPaid
                                  ? 'Fare Paid ($_displayFare)'
                                  : (_isPaying
                                      ? 'Opening Razorpay...'
                                      : 'Pay Fare Online ($_displayFare)'),
                              style: TextStyle(
                                fontFamily: 'Microgramma',
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: _isPaid
                                    ? const Color(0xFF00C853)
                                    : primaryDark,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                color: _isPaid
                                    ? const Color(0xFF00C853)
                                    : primaryDark,
                                width: 1.2,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed:
                              _isSubmitting ? null : _submitRatingAndGoHome,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryDark,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Submit Rating & Go Home',
                                  style: TextStyle(
                                    fontFamily: 'Microgramma',
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton(
                          onPressed: _isSubmitting ? null : _goHome,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                                color: borderColor, width: 1.2),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Skip & Back to Home',
                            style: TextStyle(
                              fontFamily: 'Microgramma',
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: primaryDark,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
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
              fontFamily: 'Microgramma',
              fontSize: 11,
              color: Color(0xFF78909C),
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontFamily: 'Microgramma',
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
