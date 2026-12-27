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
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/searching_crew_view.dart';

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
    this.registrationNumber = '',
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

class _BookMechanicFindingScreenState extends State<BookMechanicFindingScreen> {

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
  String? _errorMessage;
  bool _isCancelling = false;
  bool _isScheduledConfirmed = false;

  @override
  void initState() {
    super.initState();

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
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '').trim();
      });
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
          Navigator.pushAndRemoveUntil(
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
            (route) => false,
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

  void _goHomePreservingSearch() {
    _pollTimer?.cancel();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const ObparkHomeScreen()),
      (route) => false,
    );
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
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
            child: Column(
              children: [
                const Spacer(),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: AppColors.neumorphicDecoration(borderRadius: 14),
                  child: Column(
                    children: [
                      Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.brandPrimary.withValues(alpha: 0.25),
                        ),
                        child: const Icon(
                          Icons.event_available,
                          color: AppColors.brandContrast,
                          size: 40,
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Mechanic Scheduled!',
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your mechanic service is confirmed${dateLabel.isNotEmpty ? ' for $dateLabel' : ''}.\nA nearby mechanic will be matched ~25 minutes before your slot.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      if (_bookingCode != null && _bookingCode!.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE9EEEC),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Booking $_bookingCode${_startOtp != null ? ' • Start OTP: $_startOtp' : ''}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.brandContrast,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: DecoratedBox(
                    decoration: AppColors.skeuomorphicCtaDecoration(
                      borderRadius: 10,
                    ),
                    child: ElevatedButton(
                      onPressed: _goHomePreservingSearch,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        foregroundColor: AppColors.brandContrast,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Back to Home',
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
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
                      fontFamily: 'HelveticaNeue',
                      fontSize: 12.5,
                      color: AppColors.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 56,
                  color: AppColors.error,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Could not submit request',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _errorMessage = null;
                        _step1Done = false;
                        _step2Done = false;
                      });
                      _dispatchRealMechanicRequest();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandPrimary,
                      foregroundColor: AppColors.brandContrast,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Retry',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () {
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    }
                  },
                  child: const Text(
                    'Go Back',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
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

    final String statusText;
    if (_step4Done) {
      statusText = 'Matching the best mechanic for you';
    } else if (_step3Done) {
      statusText = 'Verifying location & ETA';
    } else if (_step2Done) {
      statusText = 'Checking experience & ratings';
    } else if (_step1Done) {
      statusText = 'Scanning nearby workshops';
    } else {
      statusText = 'Finding available mechanics';
    }

    return SearchingCrewView(
      title: 'Finding your mechanic',
      statusText: statusText,
      subtitle: 'This may take up to 30 seconds',
      icon: Icons.engineering_rounded,
      locationLabel: widget.pickupAddress ?? widget.locationType,
      bookingCode: _bookingCode,
      startOtp: _startOtp,
      errorMessage: _errorMessage,
      isCancelling: _isCancelling,
      onBack: _isCancelling ? null : _goHomePreservingSearch,
      onCancel: _cancelSearch,
      onGoHome: _isCancelling ? null : _goHomePreservingSearch,
    );
  }
}
