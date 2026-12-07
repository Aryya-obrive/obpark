import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ob_park/data/services/active_driver_trip_store.dart';
import 'package:ob_park/data/services/customer_garage_service.dart';
import 'package:ob_park/data/services/driver_booking_service.dart';
import 'package:ob_park/data/services/mechanic_service.dart';
import '../HomeScreen.dart';
import 'BookMechanicAssignedScreen.dart';
import 'BookMechanicConfirmedScreen.dart';
import 'mechanic_cancelled_dialog.dart';

class BookMechanicFindingScreen extends StatefulWidget {
  final String serviceTitle;
  final String registrationNumber;
  final String locationType;
  final String? pickupAddress;
  final double? pickupLat;
  final double? pickupLng;
  final MechanicIssueSymptom? issueSymptom;
  final String? customerProblemDesc;
  final List<String>? problemMediaUrls;
  final String? existingBookingId;
  final String? existingStartOtp;
  final bool isImmediate;
  final DateTime? scheduledDateTime;

  const BookMechanicFindingScreen({
    super.key,
    this.serviceTitle = 'Mechanic Service',
    this.registrationNumber = 'KA 05 AB 1234',
    this.locationType = 'Home',
    this.pickupAddress,
    this.pickupLat,
    this.pickupLng,
    this.issueSymptom,
    this.customerProblemDesc,
    this.problemMediaUrls,
    this.existingBookingId,
    this.existingStartOtp,
    this.isImmediate = true,
    this.scheduledDateTime,
  });

  @override
  State<BookMechanicFindingScreen> createState() =>
      _BookMechanicFindingScreenState();
}

class _BookMechanicFindingScreenState extends State<BookMechanicFindingScreen>
    with SingleTickerProviderStateMixin {
  static const Color primaryDark = Color(0xFF074139);
  static const Color accentGreen = Color(0xFF00E676);

  late AnimationController _rippleController;

  bool _step1Done = false;
  bool _step2Done = false;
  bool _step3Done = false;
  bool _step4Done = false;

  Timer? _t1;
  Timer? _t2;
  Timer? _t3;
  Timer? _t4;
  Timer? _tCompletion;
  Timer? _pollTimer;

  final MechanicService _mechanicService = MechanicService();
  final DriverBookingService _bookingService = DriverBookingService();
  String? _activeBookingId;
  String? _bookingCode;
  String? _startOtp;
  bool _isCancelling = false;
  bool _isScheduledConfirmed = false;

  @override
  void initState() {
    super.initState();

    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    if (widget.existingBookingId != null &&
        widget.existingBookingId!.isNotEmpty) {
      _activeBookingId = widget.existingBookingId;
      _step1Done = true;
      _step2Done = true;
      _startPollingBooking(
        widget.existingBookingId!,
        fallbackOtp: widget.existingStartOtp,
      );
    } else if (widget.pickupLat != null && widget.pickupLng != null) {
      _dispatchRealMechanicRequest();
    } else {
      _startDynamicMatching();
    }
  }

  Future<void> _dispatchRealMechanicRequest() async {
    try {
      if (!widget.isImmediate && widget.scheduledDateTime != null) {
        final autoFill = await CustomerGarageService().getBookingAutoFill();
        final created = await _mechanicService.createScheduledMechanicBooking(
          pickupAddress: widget.pickupAddress ?? widget.locationType,
          pickupLat: widget.pickupLat!,
          pickupLng: widget.pickupLng!,
          scheduledAt: widget.scheduledDateTime!,
          vehicleId: autoFill?.id,
        );
        if (!mounted) return;
        _activeBookingId = created.id;
        _bookingCode = created.bookingCode;
        _startOtp = created.startOtp;
        if (created.status == 'SCHEDULED') {
          _rippleController.stop();
          setState(() {
            _step1Done = true;
            _step2Done = true;
            _step3Done = true;
            _step4Done = true;
            _isScheduledConfirmed = true;
          });
          return;
        }
        setState(() {
          _step1Done = true;
          _step2Done = true;
        });
        _startPollingBooking(created.id, fallbackOtp: created.startOtp);
        return;
      }

      await _mechanicService.findNearbyMechanics(
        latitude: widget.pickupLat!,
        longitude: widget.pickupLng!,
      );
      if (mounted) setState(() => _step1Done = true);
      final created = await _mechanicService.createBreakdownRequest(
        pickupAddress: widget.pickupAddress ?? widget.locationType,
        pickupLat: widget.pickupLat!,
        pickupLng: widget.pickupLng!,
        issueSymptom: widget.issueSymptom ?? MechanicIssueSymptom.notSure,
        customerProblemDesc: widget.customerProblemDesc ?? widget.serviceTitle,
        vehicleModelInfo: widget.registrationNumber,
        problemMediaUrls: widget.problemMediaUrls,
      );
      if (!mounted) return;
      _activeBookingId = created.id;
      ActiveDriverTripStore.instance.setActiveTrip(
        ActiveDriverTrip(
          preferenceId: 'mechanic',
          preferenceTitle: widget.serviceTitle,
          preferenceSubtitle: widget.registrationNumber,
          preferencePriceText: created.estimatedFare > 0
              ? '₹${created.estimatedFare.toStringAsFixed(0)}'
              : '₹0',
          pickupLocation: widget.pickupAddress ?? widget.locationType,
          dropoffLocation: '',
          tripType: 'Roadside Repair',
          isImmediate: true,
          bookingId: created.id,
          bookingCode: created.bookingCode,
          startOtp: created.startOtp,
          estimatedFare: created.estimatedFare,
          pickupLat: widget.pickupLat,
          pickupLng: widget.pickupLng,
          status: created.status.toUpperCase(),
          serviceType: 'MECHANIC',
        ),
      );
      setState(() {
        _step2Done = true;
      });
      _startPollingBooking(created.id, fallbackOtp: created.startOtp);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  void _startPollingBooking(String bookingId, {String? fallbackOtp}) {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
      if (!mounted) return;
      try {
        final latest = await _bookingService.getBookingById(bookingId);
        if (!mounted) return;
        ActiveDriverTripStore.instance.updateFromBooking(latest);
        if (latest.status == 'ACCEPTED' ||
            latest.status == 'ARRIVED' ||
            latest.status == 'IN_PROGRESS') {
          _pollTimer?.cancel();
          setState(() {
            _step3Done = true;
            _step4Done = true;
          });
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => BookMechanicAssignedScreen(
                serviceTitle: widget.serviceTitle,
                registrationNumber: widget.registrationNumber,
                bookingId: latest.id,
                startOtp: latest.startOtp ?? fallbackOtp,
                mechanicName: latest.crewName,
                mechanicPhone: latest.crewPhone,
                mechanicRating: latest.crewRating,
                pickupAddress: widget.pickupAddress ?? latest.pickupAddress,
                pickupLat: widget.pickupLat ?? latest.pickupLat,
                pickupLng: widget.pickupLng ?? latest.pickupLng,
              ),
            ),
          );
        } else if (latest.status == 'CANCELLED') {
          _pollTimer?.cancel();
          showMechanicCancelledDialog(
            context,
            serviceTitle: widget.serviceTitle,
            bookingCode: latest.bookingCode,
            mechanicName: latest.crewName,
            cancelReason: latest.cancelReason,
          );
        }
      } catch (_) {}
    });
  }

  Future<void> _cancelSearch() async {
    if (_isCancelling) return;
    setState(() => _isCancelling = true);
    _pollTimer?.cancel();
    if (_activeBookingId != null && _activeBookingId!.isNotEmpty) {
      try {
        await _bookingService.cancelBooking(
          _activeBookingId!,
          'Cancelled by customer',
        );
      } catch (_) {}
    }
    ActiveDriverTripStore.instance.clear();
    if (!mounted) return;
    Navigator.pop(context);
  }

  void _startDynamicMatching() {
    // 4-second total sequence: 1 sec per step
    _t1 = Timer(const Duration(milliseconds: 1000), () {
      if (mounted) setState(() => _step1Done = true);
    });

    _t2 = Timer(const Duration(milliseconds: 2000), () {
      if (mounted) setState(() => _step2Done = true);
    });

    _t3 = Timer(const Duration(milliseconds: 3000), () {
      if (mounted) setState(() => _step3Done = true);
    });

    _t4 = Timer(const Duration(milliseconds: 4000), () {
      if (mounted) setState(() => _step4Done = true);
    });

    _tCompletion = Timer(const Duration(milliseconds: 4400), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => BookMechanicConfirmedScreen(
              serviceTitle: widget.serviceTitle,
              locationType: widget.locationType,
            ),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _rippleController.dispose();
    _t1?.cancel();
    _t2?.cancel();
    _t3?.cancel();
    _t4?.cancel();
    _tCompletion?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isScheduledConfirmed) {
      final dt = widget.scheduledDateTime;
      final dateLabel = dt != null
          ? '${dt.day}/${dt.month} at ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}'
          : '';
      return Scaffold(
        backgroundColor: primaryDark,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
            child: Column(
              children: [
                const Spacer(),
                Container(
                  width: 88,
                  height: 88,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF00C853),
                  ),
                  child: const Icon(Icons.event_available, color: Colors.white, size: 46),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Mechanic Scheduled!',
                  style: TextStyle(
                    fontFamily: 'Microgramma',
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Your mechanic service is confirmed${dateLabel.isNotEmpty ? ' for $dateLabel' : ''}.\nA nearby mechanic will be matched ~25 minutes before your slot.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Microgramma',
                    fontSize: 12,
                    color: Colors.white70,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                if (_bookingCode != null && _bookingCode!.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Text(
                      'Booking $_bookingCode${_startOtp != null ? ' • Start OTP: $_startOtp' : ''}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Microgramma',
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF00E676),
                      ),
                    ),
                  ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => const ObparkHomeScreen()),
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: primaryDark,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Back to Home',
                      style: TextStyle(
                        fontFamily: 'Microgramma',
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: _isCancelling ? null : _cancelSearch,
                  child: const Text(
                    'Cancel Scheduled Booking',
                    style: TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: primaryDark,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            children: [
              const SizedBox(height: 20),

              // Title Header
              const Text(
                'Finding the Best Mechanic...',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'This may take up to 30 seconds',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),

              const Spacer(),

              // Animated Radar Scanning Avatar
              SizedBox(
                width: 240,
                height: 240,
                child: AnimatedBuilder(
                  animation: _rippleController,
                  builder: (context, child) {
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        // Outer Animated Ripple Ring 1
                        Transform.scale(
                          scale: 1.0 + (_rippleController.value * 0.45),
                          child: Container(
                            width: 170,
                            height: 170,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: accentGreen.withOpacity(
                                  (1.0 - _rippleController.value).clamp(0.0, 1.0),
                                ),
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),

                        // Animated Ripple Ring 2
                        Transform.scale(
                          scale: 1.0 + (((_rippleController.value + 0.5) % 1.0) * 0.45),
                          child: Container(
                            width: 170,
                            height: 170,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: accentGreen.withOpacity(
                                  (1.0 - ((_rippleController.value + 0.5) % 1.0))
                                      .clamp(0.0, 1.0),
                                ),
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),

                        // Static Inner Border Circle
                        Container(
                          width: 170,
                          height: 170,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                        ),

                        // Center Mechanic Avatar Card
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            border: Border.all(
                              color: accentGreen,
                              width: 3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: accentGreen.withOpacity(0.4),
                                blurRadius: 16,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: const ClipOval(
                            child: Center(
                              child: Icon(
                                Icons.engineering_rounded,
                                size: 64,
                                color: primaryDark,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              const Spacer(),

              // Checklist Section
              Column(
                children: [
                  _buildChecklistItem(
                    text: 'Finding available mechanics',
                    isDone: _step1Done,
                  ),
                  const SizedBox(height: 16),
                  _buildChecklistItem(
                    text: 'Checking experience & ratings',
                    isDone: _step2Done,
                  ),
                  const SizedBox(height: 16),
                  _buildChecklistItem(
                    text: 'Verifying location & ETA',
                    isDone: _step3Done,
                  ),
                  const SizedBox(height: 16),
                  _buildChecklistItem(
                    text: 'Matching the best for you',
                    isDone: _step4Done,
                  ),
                ],
              ),

              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isCancelling ? null : _cancelSearch,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.5),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        _isCancelling ? 'Cancelling...' : 'Cancel Request',
                        style: const TextStyle(
                          fontFamily: 'Microgramma',
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: primaryDark,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Go Home',
                        style: TextStyle(
                          fontFamily: 'Microgramma',
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChecklistItem({
    required String text,
    required bool isDone,
  }) {
    return Row(
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, animation) {
            return ScaleTransition(scale: animation, child: child);
          },
          child: isDone
              ? const Icon(
                  Icons.check_circle_rounded,
                  key: ValueKey('done'),
                  color: accentGreen,
                  size: 26,
                )
              : Icon(
                  Icons.radio_button_unchecked_rounded,
                  key: const ValueKey('pending'),
                  color: Colors.white.withOpacity(0.35),
                  size: 26,
                ),
        ),
        const SizedBox(width: 16),
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 300),
          style: TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 15,
            fontWeight: isDone ? FontWeight.bold : FontWeight.normal,
            color: isDone ? Colors.white : Colors.white.withOpacity(0.5),
          ),
          child: Text(text),
        ),
      ],
    );
  }
}
