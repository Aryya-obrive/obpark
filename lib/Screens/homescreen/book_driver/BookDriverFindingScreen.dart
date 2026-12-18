import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ob_park/data/services/active_driver_trip_store.dart';
import 'package:ob_park/data/services/customer_garage_service.dart';
import 'package:ob_park/data/services/driver_booking_service.dart';
import '../HomeScreen.dart';
import 'BookDriverFoundScreen.dart';
import 'BookDriverPreferenceScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/searching_crew_view.dart';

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

class _BookDriverFindingScreenState extends State<BookDriverFindingScreen> {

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
          Navigator.pushAndRemoveUntil(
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
            (route) => false,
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
    _stepTimer?.cancel();
    _navigationTimer?.cancel();
    _pollTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isScheduledConfirmed) {
      return Scaffold(
        backgroundColor: AppColors.brandPrimary,
        body: SafeArea(
        bottom: false,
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
                    color: AppColors.success,
                  ),
                  child: const Icon(Icons.event_available, color: AppColors.brandContrast, size: 46),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Booking Scheduled!',
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.brandContrast,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Your ride is confirmed${widget.scheduledDateTime != null ? ' for ${widget.scheduledDateTime!.day}/${widget.scheduledDateTime!.month} at ${widget.scheduledDateTime!.hour}:${widget.scheduledDateTime!.minute.toString().padLeft(2, '0')}' : ''}.\nA nearby driver will be matched ~25 minutes before pickup.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 12,
                    color: AppColors.brandContrast,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                if (_bookingCode != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.brandContrast.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Text(
                      'Booking $_bookingCode${_startOtp != null ? ' • Start OTP: $_startOtp' : ''}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.success,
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
                      foregroundColor: AppColors.brandContrast,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Back to Home',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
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
                      fontFamily: 'HelveticaNeue',
                      fontSize: 12,
                      color: AppColors.brandContrast,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final activeStepIndex = (_currentStep - 1).clamp(0, _steps.length - 1);

    return SearchingCrewView(
      title: 'Finding your driver',
      statusText: _steps[activeStepIndex],
      subtitle: 'This may take up to 30 seconds',
      icon: Icons.directions_car_filled_rounded,
      locationLabel: widget.pickupLocation,
      dropoffLabel: widget.dropoffLocation,
      bookingCode: _bookingCode,
      startOtp: _startOtp,
      errorMessage: _errorMessage,
      isCancelling: _isCancelling,
      onBack: _isCancelling ? null : _handleCancelSearch,
      onCancel: _handleCancelSearch,
    );
  }
}
