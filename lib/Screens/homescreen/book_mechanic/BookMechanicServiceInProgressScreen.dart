import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ob_park/data/services/driver_booking_service.dart';
import 'package:ob_park/data/services/mechanic_service.dart';
import 'package:ob_park/services/notification_service.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../HomeScreen.dart';
import 'BookMechanicCompletedScreen.dart';
import 'mechanic_cancelled_dialog.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class BookMechanicServiceInProgressScreen extends StatefulWidget {
  final String mechanicName;
  final String mechanicRating;
  final String serviceTitle;
  final String? bookingId;

  const BookMechanicServiceInProgressScreen({
    super.key,
    this.mechanicName = 'Amit Kumar',
    this.mechanicRating = '4.8 (520 jobs)',
    this.serviceTitle = 'Full Car Service',
    this.bookingId,
  });

  @override
  State<BookMechanicServiceInProgressScreen> createState() =>
      _BookMechanicServiceInProgressScreenState();
}

class _BookMechanicServiceInProgressScreenState
    extends State<BookMechanicServiceInProgressScreen> {
  static const Color primaryDark = AppColors.textPrimary;

  int _currentStepIndex = 1; // 0: Inspection, 1: Progress, 2: Quality Check, 3: Completed
  Timer? _stepTimer;
  Timer? _completionTimer;
  Timer? _pollTimer;
  StreamSubscription<void>? _notifSub;
  final MechanicService _mechanicService = MechanicService();
  final DriverBookingService _bookingService = DriverBookingService();

  MechanicQuoteDto? _quote;
  String? _bookingCode;
  String? _mechanicName;
  double? _estimatedFare;
  double? _finalFare;
  bool _isSubmittingQuote = false;
  bool _hasHandledCancellation = false;
  bool _isPaying = false;
  bool _isPaid = false;
  String? _activeOrderId;
  late final Razorpay _razorpay;

  double get _resolvedQuoteAmount {
    if (_quote != null &&
        _quote!.status != 'REJECTED' &&
        _quote!.totalAmount > 0) {
      return _quote!.totalAmount;
    }
    return _resolvedTotalAmount;
  }

  double get _resolvedTotalAmount {
    if (_finalFare != null && _finalFare! > 0) {
      return _finalFare!;
    }
    if (_quote != null &&
        _quote!.status != 'REJECTED' &&
        _quote!.totalAmount > 0) {
      return _quote!.totalAmount;
    }
    if (_estimatedFare != null && _estimatedFare! > 0) {
      return _estimatedFare!;
    }
    return 0;
  }

  @override
  void initState() {
    super.initState();
    _mechanicName = widget.mechanicName;
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, (_) {});
    if (widget.bookingId != null && widget.bookingId!.isNotEmpty) {
      _syncBookingAndQuote();
      _notifSub = NotificationService.instance.onHistoryUpdated.listen((_) {
        _syncBookingAndQuote();
      });
      _startRealStatusSync();
    } else {
      _startServiceProgression();
    }
  }

  Future<void> _syncBookingAndQuote() async {
    if (!mounted || widget.bookingId == null) return;
    try {
      final latest = await _bookingService.getBookingById(widget.bookingId!);
      MechanicQuoteDto? quote = latest.rawQuote != null
          ? MechanicQuoteDto.fromJson(latest.rawQuote!)
          : await _mechanicService.getQuote(widget.bookingId!);
      final paymentStatus =
          await _bookingService.getBookingPaymentStatus(widget.bookingId!);
      debugPrint(
        '[MECHANIC_QUOTE] booking=${widget.bookingId} status=${latest.status} '
        'hasRawQuote=${latest.rawQuote != null} fetchedQuote=${quote != null} '
        'quoteStatus=${quote?.status}',
      );
      if (!mounted) return;
      setState(() {
        if (latest.crewName != null && latest.crewName!.trim().isNotEmpty) {
          _mechanicName = latest.crewName;
        }
        if (latest.bookingCode.isNotEmpty) {
          _bookingCode = latest.bookingCode;
        }
        if (latest.finalFare != null && latest.finalFare! > 0) {
          _finalFare = latest.finalFare;
        }
        if (latest.estimatedFare > 0) {
          _estimatedFare = latest.estimatedFare;
        }
        if (quote != null) {
          _quote = quote;
        }
        if (paymentStatus != null && paymentStatus.isPaid) {
          _isPaid = true;
        }
      });
      if (latest.status == 'COMPLETED') {
        _pollTimer?.cancel();
        final resolvedAmount = (latest.finalFare != null && latest.finalFare! > 0)
            ? latest.finalFare!
            : (quote != null &&
                    quote.status != 'REJECTED' &&
                    quote.status == 'APPROVED' &&
                    quote.totalAmount > 0
                ? quote.totalAmount
                : (latest.estimatedFare > 0
                    ? latest.estimatedFare
                    : _resolvedTotalAmount));
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => BookMechanicCompletedScreen(
              serviceTitle: widget.serviceTitle,
              bookingId: widget.bookingId,
              totalPaid: resolvedAmount.round(),
              paymentMethod: _isPaid ? 'Razorpay (Online)' : 'Pay After Service',
            ),
          ),
        );
      } else if (latest.status == 'CANCELLED' && !_hasHandledCancellation) {
        _hasHandledCancellation = true;
        _pollTimer?.cancel();
        showMechanicCancelledDialog(
          context,
          serviceTitle: widget.serviceTitle,
          bookingCode: latest.bookingCode,
          mechanicName: _mechanicName ?? latest.crewName,
          cancelReason: latest.cancelReason,
        );
      }
    } catch (_) {}
  }

  void _startRealStatusSync() {
    _pollTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      _syncBookingAndQuote();
    });
  }

  Future<void> _approveQuote() async {
    final bookingId = widget.bookingId;
    final quote = _quote;
    if (bookingId == null || quote == null || _isSubmittingQuote) return;
    setState(() => _isSubmittingQuote = true);
    try {
      await _mechanicService.approveQuote(bookingId: bookingId);
      if (!mounted) return;
      final refreshedQuote = await _mechanicService.getQuote(bookingId);
      if (!mounted) return;
      setState(() {
        _quote = refreshedQuote ??
            MechanicQuoteDto(
              status: 'APPROVED',
              approvalOtp: quote.approvalOtp,
              totalAmount: quote.totalAmount,
              partsTotal: quote.partsTotal,
              laborTotal: quote.laborTotal,
              items: quote.items,
              notes: quote.notes,
            );
      });
      await _syncBookingAndQuote();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Quotation approved successfully.'),
          backgroundColor: AppColors.darkBackground,
        ),
      );
    } catch (e) {
      debugPrint('[MECHANIC_QUOTE] approve failed: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _isSubmittingQuote = false);
    }
  }

  Future<void> _showRejectQuoteDialog() async {
    if (widget.bookingId == null || _quote == null || _isSubmittingQuote) return;
    final reasonController = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reject Quotation'),
        content: TextField(
          controller: reasonController,
          maxLines: 2,
          decoration: const InputDecoration(
            hintText: 'Optional reason for rejecting quote',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final text = reasonController.text.trim();
              Navigator.of(dialogContext).pop(
                text.isEmpty ? 'Customer rejected quotation' : text,
              );
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Reject Quote'),
          ),
        ],
      ),
    );
    reasonController.dispose();
    if (reason != null) {
      await _rejectQuote(reason);
    }
  }

  Future<void> _rejectQuote(String reason) async {
    final bookingId = widget.bookingId;
    final quote = _quote;
    if (bookingId == null || quote == null || _isSubmittingQuote) return;
    setState(() => _isSubmittingQuote = true);
    try {
      await _mechanicService.rejectQuote(
        bookingId: bookingId,
        rejectionReason: reason,
      );
      if (!mounted) return;
      setState(() {
        _quote = MechanicQuoteDto(
          status: 'REJECTED',
          approvalOtp: quote.approvalOtp,
          totalAmount: quote.totalAmount,
          partsTotal: quote.partsTotal,
          laborTotal: quote.laborTotal,
          items: quote.items,
          notes: quote.notes,
        );
      });
      await _syncBookingAndQuote();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quotation rejected.')),
      );
    } catch (e) {
      debugPrint('[MECHANIC_QUOTE] reject failed: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _isSubmittingQuote = false);
    }
  }

  void _startServiceProgression() {
    _stepTimer = Timer(const Duration(milliseconds: 2000), () {
      if (mounted) setState(() => _currentStepIndex = 2);
    });

    _completionTimer = Timer(const Duration(milliseconds: 4000), () {
      if (mounted) {
        setState(() => _currentStepIndex = 3);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => BookMechanicCompletedScreen(
              serviceTitle: widget.serviceTitle,
            ),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _razorpay.clear();
    _notifSub?.cancel();
    _pollTimer?.cancel();
    _stepTimer?.cancel();
    _completionTimer?.cancel();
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
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top Header Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ObparkHomeScreen(),
                            ),
                            (route) => false,
                          );
                        },
                        icon: const Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const Expanded(
                        child: Center(
                          child: Text(
                            'Service in Progress',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 48), // Balance back button
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'We\'ll notify you once it\'s done',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),

            // Main White Container Body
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
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Mechanic Profile Header
                            Row(
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.grey.shade200,
                                    border: Border.all(
                                      color: primaryDark.withOpacity(0.15),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.engineering_rounded,
                                      size: 32,
                                      color: primaryDark,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _mechanicName ?? widget.mechanicName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily: 'HelveticaNeue',
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: primaryDark,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.star_rounded,
                                            color: Colors.amber,
                                            size: 16,
                                          ),
                                          const SizedBox(width: 3),
                                          Flexible(
                                            child: Text(
                                              widget.mechanicRating,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.black87,
                                              ),
                                            ),
                                          ),
                                          if (_bookingCode != null &&
                                              _bookingCode!.isNotEmpty) ...[
                                            const SizedBox(width: 8),
                                            Flexible(
                                              child: Text(
                                                _bookingCode!,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  color: Colors.grey.shade600,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 18),

                            // Hero Service Inspection Image Container
                            Container(
                              height: 180,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                image: const DecorationImage(
                                  image: AssetImage('assets/images/Car1-3.jpg'),
                                  fit: BoxFit.cover,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.08),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.black.withOpacity(0.4),
                                      Colors.transparent,
                                    ],
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                  ),
                                ),
                                padding: const EdgeInsets.all(16),
                                alignment: Alignment.bottomLeft,
                                child: Text(
                                  widget.serviceTitle,
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 24),

                            // Service Progress Timeline Section
                            const Text(
                              'Service Progress',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: primaryDark,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Stepper / Timeline List
                            _buildTimelineStep(
                              title: 'Vehicle Inspection',
                              status: _currentStepIndex > 0 ? 'Completed' : 'In Progress',
                              isCompleted: _currentStepIndex > 0,
                              isInProgress: _currentStepIndex == 0,
                              isFirst: true,
                              isLast: false,
                            ),
                            _buildTimelineStep(
                              title: 'Service in Progress',
                              status: _currentStepIndex > 1
                                  ? 'Completed'
                                  : (_currentStepIndex == 1 ? 'In Progress' : 'Pending'),
                              isCompleted: _currentStepIndex > 1,
                              isInProgress: _currentStepIndex == 1,
                              isFirst: false,
                              isLast: false,
                            ),
                            _buildTimelineStep(
                              title: 'Quality Check',
                              status: _currentStepIndex > 2
                                  ? 'Completed'
                                  : (_currentStepIndex == 2 ? 'In Progress' : 'Pending'),
                              isCompleted: _currentStepIndex > 2,
                              isInProgress: _currentStepIndex == 2,
                              isFirst: false,
                              isLast: false,
                            ),
                            _buildTimelineStep(
                              title: 'Service Complete',
                              status: _currentStepIndex >= 3 ? 'Completed' : 'Pending',
                              isCompleted: _currentStepIndex >= 3,
                              isInProgress: false,
                              isFirst: false,
                              isLast: true,
                            ),

                            if (widget.bookingId != null &&
                                widget.bookingId!.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              if (_quote != null) ...[
                                _buildQuoteCard(),
                                if (_quote!.status != 'APPROVED' &&
                                    _quote!.status != 'REJECTED') ...[
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: SizedBox(
                                          height: 46,
                                          child: OutlinedButton(
                                            onPressed: _isSubmittingQuote
                                                ? null
                                                : _showRejectQuoteDialog,
                                            style: OutlinedButton.styleFrom(
                                              side: const BorderSide(
                                                color: AppColors.error,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                            ),
                                            child: const FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Text(
                                                'Reject Quote',
                                                maxLines: 1,
                                                style: TextStyle(
                                                  fontFamily: 'HelveticaNeue',
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.error,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: SizedBox(
                                          height: 46,
                                          child: ElevatedButton(
                                            onPressed: _isSubmittingQuote
                                                ? null
                                                : _approveQuote,
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: AppColors.brandPrimary,
                                              foregroundColor: AppColors.brandContrast,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                            ),
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Text(
                                                _isSubmittingQuote
                                                    ? 'Approving...'
                                                    : 'Approve Quote',
                                                maxLines: 1,
                                                style: const TextStyle(
                                                  fontFamily: 'HelveticaNeue',
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                              const SizedBox(height: 12),
                              if (_resolvedTotalAmount > 0 &&
                                  (_quote == null ||
                                      _quote!.status == 'APPROVED'))
                                SizedBox(
                                  width: double.infinity,
                                  height: 48,
                                  child: OutlinedButton.icon(
                                    onPressed: (_isPaid ||
                                            _isPaying ||
                                            _isSubmittingQuote)
                                        ? null
                                        : _startRazorpayCheckout,
                                    icon: Icon(
                                      _isPaid
                                          ? Icons.verified
                                          : Icons.payment_rounded,
                                      color: _isPaid
                                          ? AppColors.success
                                          : primaryDark,
                                      size: 18,
                                    ),
                                    label: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        _isPaid
                                            ? 'Paid Online (₹${_resolvedTotalAmount.toStringAsFixed(0)})'
                                            : (_isSubmittingQuote
                                                ? 'Approving Quote...'
                                                : (_isPaying
                                                    ? 'Opening Razorpay...'
                                                    : 'Pay Now (₹${_resolvedTotalAmount.toStringAsFixed(0)})')),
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
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),
                            ],

                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),

                    // Chat with Mechanic Button
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: GestureDetector(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Opening chat with ${widget.mechanicName}...'),
                            ),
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
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(
                                Icons.chat_bubble_outline_rounded,
                                color: AppColors.brandContrast,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Chat with Mechanic',
                                style: TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.brandContrast,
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
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildTimelineStep({
    required String title,
    required String status,
    required bool isCompleted,
    required bool isInProgress,
    required bool isFirst,
    required bool isLast,
  }) {
    Color indicatorColor;
    Color statusTextColor;

    if (isCompleted) {
      indicatorColor = primaryDark;
      statusTextColor = AppColors.success;
    } else if (isInProgress) {
      indicatorColor = primaryDark;
      statusTextColor = primaryDark;
    } else {
      indicatorColor = Colors.grey.shade400;
      statusTextColor = Colors.grey.shade500;
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Left Line & Indicator Column
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isInProgress || isCompleted ? Colors.white : Colors.white,
                    border: Border.all(
                      color: indicatorColor,
                      width: isInProgress ? 4 : 2,
                    ),
                  ),
                  child: isCompleted
                      ? Center(
                          child: Icon(
                            Icons.check,
                            size: 13,
                            color: indicatorColor,
                          ),
                        )
                      : null,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: isCompleted ? primaryDark : Colors.grey.shade300,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Title & Status Row
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 14.5,
                        fontWeight: isInProgress || isCompleted
                            ? FontWeight.bold
                            : FontWeight.w500,
                        color: isInProgress || isCompleted
                            ? primaryDark
                            : Colors.grey.shade700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    status,
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: statusTextColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuoteCard() {
    final quote = _quote;
    final status = quote?.status ?? 'PENDING_APPROVAL';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD5E9E2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Repair Quotation',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: primaryDark,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: status == 'APPROVED'
                      ? AppColors.secondarySurface
                      : (status == 'REJECTED'
                          ? const Color(0xFFFFEBEE)
                          : const Color(0xFFFFF8E1)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status.replaceAll('_', ' '),
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    color: status == 'APPROVED'
                        ? primaryDark
                        : (status == 'REJECTED'
                            ? AppColors.error
                            : Colors.orange.shade800),
                  ),
                ),
              ),
            ],
          ),
          if (quote != null && quote.items.isNotEmpty) ...[
            const SizedBox(height: 10),
            ...quote.items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${item.name}${item.quantity > 1 ? ' x${item.quantity}' : ''}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: Colors.black87,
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
          if (_resolvedQuoteAmount > 0 && quote?.status != 'REJECTED') ...[
            const Divider(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Quotation',
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: primaryDark,
                  ),
                ),
                Text(
                  '₹${_resolvedQuoteAmount.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: primaryDark,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
