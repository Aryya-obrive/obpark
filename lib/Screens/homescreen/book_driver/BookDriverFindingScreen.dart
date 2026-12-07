import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ob_park/data/services/active_driver_trip_store.dart';
import 'package:ob_park/data/services/customer_garage_service.dart';
import 'package:ob_park/data/services/driver_booking_service.dart';
import '../HomeScreen.dart';
import 'BookDriverFoundScreen.dart';
import 'BookDriverPreferenceScreen.dart';

class BookDriverFindingScreen extends StatefulWidget {
  final DriverPreferenceOption driverPreference;
  final String pickupLocation;
  final String dropoffLocation;
  final double? pickupLat;
  final double? pickupLng;
  final double? dropoffLat;
  final double? dropoffLng;
  final double? estimatedFare;
  final String tripType;
  final bool isImmediate;
  final String? timeEstimate;
  final DateTime? scheduledDateTime;
  final String? existingBookingId;
  final String? existingBookingCode;
  final String? existingStartOtp;

  const BookDriverFindingScreen({
    super.key,
    required this.driverPreference,
    required this.pickupLocation,
    required this.dropoffLocation,
    this.pickupLat,
    this.pickupLng,
    this.dropoffLat,
    this.dropoffLng,
    this.estimatedFare,
    required this.tripType,
    required this.isImmediate,
    this.timeEstimate,
    this.scheduledDateTime,
    this.existingBookingId,
    this.existingBookingCode,
    this.existingStartOtp,
  });

  @override
  State<BookDriverFindingScreen> createState() =>
      _BookDriverFindingScreenState();
}

class _BookDriverFindingScreenState extends State<BookDriverFindingScreen>
    with SingleTickerProviderStateMixin {
  static const Color primaryDark = Color(0xFF00392F);
  static const Color accentGreen = Color(0xFF00E676);
  static const Color ringColor = Color(0xFF26A69A);

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  int _currentStep = 1;
  Timer? _stepTimer;
  Timer? _navigationTimer;
  Timer? _pollTimer;
  final DriverBookingService _bookingService = DriverBookingService();
  String? _bookingId;
  String? _bookingCode;
  String? _startOtp;
  String? _errorMessage;
  bool _isCancelling = false;
  bool _isScheduledConfirmed = false;

  final List<String> _steps = [
    'Sending request with coordinates',
    'Searching for nearby drivers',
    'Waiting for driver acceptance',
    'Confirming driver match',
  ];

  @override
  void initState() {
    super.initState();

    // Pulse animation for radar rings
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.92, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    if (widget.existingBookingId != null &&
        widget.existingBookingId!.trim().isNotEmpty) {
      _bookingId = widget.existingBookingId;
      _bookingCode = widget.existingBookingCode;
      _startOtp = widget.existingStartOtp;
      _currentStep = 3;
      _startPolling();
    } else if (widget.pickupLat != null && widget.pickupLng != null) {
      _dispatchRealBooking();
    } else {
      // Fallback preview timer if coordinates were not passed
      _stepTimer = Timer.periodic(const Duration(milliseconds: 1000), (timer) {
        if (_currentStep < 4 && mounted) {
          setState(() => _currentStep++);
        }
      });
      _navigationTimer = Timer(const Duration(seconds: 4), () {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => BookDriverFoundScreen(
              driverPreference: widget.driverPreference,
              pickupLocation: widget.pickupLocation,
              dropoffLocation: widget.dropoffLocation,
              tripType: widget.tripType,
              isImmediate: widget.isImmediate,
              timeEstimate: widget.timeEstimate,
              scheduledDateTime: widget.scheduledDateTime,
            ),
          ),
        );
      });
    }
  }

  Future<void> _dispatchRealBooking() async {
    try {
      final autoFill = await CustomerGarageService().getBookingAutoFill();
      final created = await _bookingService.createBooking(
        pickupAddress: widget.pickupLocation,
        pickupLat: widget.pickupLat!,
        pickupLng: widget.pickupLng!,
        dropoffAddress: widget.dropoffLocation,
        dropoffLat: widget.dropoffLat,
        dropoffLng: widget.dropoffLng,
        vehicleId: autoFill?.id,
        scheduledAt: widget.isImmediate ? null : widget.scheduledDateTime,
      );
      if (!mounted) return;
      if (created.status == 'SCHEDULED') {
        _pulseController.stop();
        setState(() {
          _bookingId = created.id;
          _bookingCode = created.bookingCode;
          _startOtp = created.startOtp;
          _currentStep = 4;
          _isScheduledConfirmed = true;
        });
        return;
      }

      setState(() {
        _bookingId = created.id;
        _bookingCode = created.bookingCode;
        _startOtp = created.startOtp;
        _currentStep = 3;
      });

      ActiveDriverTripStore.instance.setActiveTrip(
        ActiveDriverTrip(
          driverPreference: widget.driverPreference,
          pickupLocation: widget.pickupLocation,
          dropoffLocation: widget.dropoffLocation,
          tripType: widget.tripType,
          isImmediate: widget.isImmediate,
          timeEstimate: widget.timeEstimate,
          scheduledDateTime: widget.scheduledDateTime,
          bookingId: created.id,
          bookingCode: created.bookingCode,
          startOtp: created.startOtp,
          estimatedFare: created.estimatedFare,
          pickupLat: widget.pickupLat,
          pickupLng: widget.pickupLng,
          dropoffLat: widget.dropoffLat,
          dropoffLng: widget.dropoffLng,
          status: 'PENDING',
        ),
      );

      _startPolling();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
      });
    }
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
      if (!mounted || _bookingId == null) return;
      try {
        final latest = await _bookingService.getBookingById(_bookingId!);
        if (!mounted) return;

        if (latest.status == 'ACCEPTED' ||
            latest.status == 'ARRIVED' ||
            latest.status == 'IN_PROGRESS') {
          _pollTimer?.cancel();
          setState(() => _currentStep = 4);
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => BookDriverFoundScreen(
                driverPreference: widget.driverPreference,
                pickupLocation: widget.pickupLocation,
                dropoffLocation: widget.dropoffLocation,
                tripType: widget.tripType,
                isImmediate: widget.isImmediate,
                timeEstimate: widget.timeEstimate,
                scheduledDateTime: widget.scheduledDateTime,
                bookingId: latest.id,
                bookingCode: latest.bookingCode,
                startOtp: latest.startOtp ?? _startOtp,
                driverName: latest.crewName,
                driverPhone: latest.crewPhone,
                driverRating: latest.crewRating,
                driverPhotoUrl: latest.crewPhotoUrl,
                estimatedFare: latest.estimatedFare,
                pickupLat: latest.pickupLat ?? widget.pickupLat,
                pickupLng: latest.pickupLng ?? widget.pickupLng,
                dropoffLat: latest.dropoffLat ?? widget.dropoffLat,
                dropoffLng: latest.dropoffLng ?? widget.dropoffLng,
              ),
            ),
          );
        } else if (latest.status == 'CANCELLED') {
          _pollTimer?.cancel();
          ActiveDriverTripStore.instance.clear();
          setState(() {
            _errorMessage = latest.cancelReason == 'NO_CREW_AVAILABLE_TIMEOUT'
                ? 'No drivers were available nearby. Please try again.'
                : (latest.cancelReason != null &&
                        latest.cancelReason!.trim().isNotEmpty)
                    ? 'Booking was cancelled: ${latest.cancelReason!.trim()}'
                    : 'Booking was cancelled.';
          });
        }
      } catch (_) {
        // Ignore transient poll errors and keep trying
      }
    });
  }

  Future<void> _handleCancelSearch() async {
    if (_isCancelling) return;
    setState(() => _isCancelling = true);
    _pollTimer?.cancel();
    if (_bookingId != null) {
      try {
        await _bookingService.cancelBooking(_bookingId!, 'Cancelled by customer');
      } catch (_) {}
    }
    ActiveDriverTripStore.instance.clear();
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _stepTimer?.cancel();
    _navigationTimer?.cancel();
    _pollTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isScheduledConfirmed) {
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
                  'Booking Scheduled!',
                  style: TextStyle(
                    fontFamily: 'Microgramma',
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Your ride is confirmed${widget.scheduledDateTime != null ? ' for ${widget.scheduledDateTime!.day}/${widget.scheduledDateTime!.month} at ${widget.scheduledDateTime!.hour}:${widget.scheduledDateTime!.minute.toString().padLeft(2, '0')}' : ''}.\nA nearby driver will be matched ~25 minutes before pickup.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Microgramma',
                    fontSize: 12,
                    color: Colors.white70,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                if (_bookingCode != null)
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
                  onPressed: _isCancelling ? null : _handleCancelSearch,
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

              // Title & Subtitle
              const Text(
                'Finding your driver...',
                style: TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Please wait while we find the best match for you',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 12,
                  color: Colors.white70,
                ),
              ),

              const Spacer(),

              // Center Animated Radar & Avatar
              AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (context, child) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      // Outer Radar Ring 3
                      Container(
                        width: 220 * _pulseAnimation.value,
                        height: 220 * _pulseAnimation.value,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: ringColor.withValues(alpha: 0.2),
                            width: 1.5,
                          ),
                        ),
                      ),
                      // Middle Radar Ring 2
                      Container(
                        width: 175 * _pulseAnimation.value,
                        height: 175 * _pulseAnimation.value,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: ringColor.withValues(alpha: 0.4),
                            width: 2.0,
                          ),
                        ),
                      ),
                      // Inner Radar Ring 1
                      Container(
                        width: 135 * _pulseAnimation.value,
                        height: 135 * _pulseAnimation.value,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: accentGreen.withValues(alpha: 0.6),
                            width: 2.5,
                          ),
                        ),
                      ),
                      // Driver Center Avatar
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFE8F7F0),
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.25),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: Container(
                            color: const Color(0xFFE0ECEB),
                            child: const Icon(
                              Icons.person,
                              size: 60,
                              color: primaryDark,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),

              const Spacer(),

              // Checklist Section
              Column(
                children: List.generate(_steps.length, (index) {
                  final isCompleted = _currentStep > index + 1;
                  final isCurrent = _currentStep == index + 1;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isCompleted || isCurrent
                                  ? const Color(0xFF00E676)
                                  : Colors.white38,
                              width: 2,
                            ),
                            color: isCompleted
                                ? const Color(0xFF00E676).withValues(alpha: 0.2)
                                : Colors.transparent,
                          ),
                          child: isCompleted
                              ? const Icon(
                                  Icons.check,
                                  size: 14,
                                  color: Color(0xFF00E676),
                                )
                              : (isCurrent
                                  ? const Center(
                                      child: SizedBox(
                                        width: 10,
                                        height: 10,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Color(0xFF00E676),
                                        ),
                                      ),
                                    )
                                  : null),
                        ),
                        const SizedBox(width: 14),
                        Text(
                          _steps[index],
                          style: TextStyle(
                            fontFamily: 'Microgramma',
                            fontSize: 13,
                            fontWeight: isCurrent || isCompleted
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isCurrent || isCompleted
                                ? Colors.white
                                : Colors.white60,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),

              const SizedBox(height: 24),

              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.redAccent),
                  ),
                  child: Text(
                    _errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 11,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ] else if (_bookingCode != null) ...[
                Text(
                  'Booking $_bookingCode • Share OTP $_startOtp on arrival',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Microgramma',
                    fontSize: 11,
                    color: Color(0xFF00E676),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
              ] else
                const Text(
                  'This may take up to 30 seconds',
                  style: TextStyle(
                    fontFamily: 'Microgramma',
                    fontSize: 11,
                    color: Colors.white54,
                  ),
                ),

              const SizedBox(height: 12),
              TextButton(
                onPressed: _isCancelling ? null : _handleCancelSearch,
                child: Text(
                  _errorMessage != null ? 'Go Back' : 'Cancel Request',
                  style: const TextStyle(
                    fontFamily: 'Microgramma',
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.white70,
                  ),
                ),
              ),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }
}
