import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ob_park/widgets/liquid_glass_bottom_sheet.dart';
import 'package:ob_park/data/services/active_driver_trip_store.dart';
import 'package:ob_park/data/services/api_client.dart';
import 'package:ob_park/data/services/driver_booking_service.dart';
import 'package:ob_park/services/driver_tracking_service.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/widgets/DriverAvatar.dart';
import 'BookDriverPreferenceScreen.dart';
import 'BookDriverBookingSummaryScreen.dart';
import 'BookDriverTrackDriverScreen.dart';
import '../book_mechanic/mechanic_cancelled_dialog.dart';
import '../HomeScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class BookDriverFoundScreen extends StatefulWidget {
  final DriverPreferenceOption driverPreference;
  final String pickupLocation;
  final String dropoffLocation;
  final String tripType;
  final bool isImmediate;
  final String? timeEstimate;
  final DateTime? scheduledDateTime;
  final String? bookingId;
  final String? bookingCode;
  final String? startOtp;
  final String? driverName;
  final String? driverPhone;
  final double? driverRating;
  final String? driverPhotoUrl;
  final double? estimatedFare;
  final double? pickupLat;
  final double? pickupLng;
  final double? dropoffLat;
  final double? dropoffLng;

  const BookDriverFoundScreen({
    super.key,
    required this.driverPreference,
    required this.pickupLocation,
    required this.dropoffLocation,
    required this.tripType,
    required this.isImmediate,
    this.timeEstimate,
    this.scheduledDateTime,
    this.bookingId,
    this.bookingCode,
    this.startOtp,
    this.driverName,
    this.driverPhone,
    this.driverRating,
    this.driverPhotoUrl,
    this.estimatedFare,
    this.pickupLat,
    this.pickupLng,
    this.dropoffLat,
    this.dropoffLng,
  });

  @override
  State<BookDriverFoundScreen> createState() => _BookDriverFoundScreenState();
}

class _BookDriverFoundScreenState extends State<BookDriverFoundScreen> {
  static const Color primaryDark = AppColors.textPrimary;
  static const Color accentGreen = AppColors.secondarySurface;
  static const Color borderColor = AppColors.border;

  final GlobalKey _fareDetailsKey = GlobalKey();
  final DriverBookingService _bookingService = DriverBookingService();
  final DriverTrackingService _trackingService = DriverTrackingService();
  final ApiClient _apiClient = ApiClient();

  Timer? _statusPollTimer;
  StreamSubscription<DriverJobStatusUpdate>? _statusSub;
  bool _hasAutoNavigated = false;

  bool get _hasRealBooking =>
      widget.bookingId != null && widget.bookingId!.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    if (_hasRealBooking) {
      _registerActiveTrip();
      _startLiveStatusSync();
    }
  }

  void _registerActiveTrip() {
    if (!_hasRealBooking) return;
    ActiveDriverTripStore.instance.setActiveTrip(
      ActiveDriverTrip(
        driverPreference: widget.driverPreference,
        pickupLocation: widget.pickupLocation,
        dropoffLocation: widget.dropoffLocation,
        tripType: widget.tripType,
        isImmediate: widget.isImmediate,
        timeEstimate: widget.timeEstimate,
        scheduledDateTime: widget.scheduledDateTime,
        bookingId: widget.bookingId!,
        bookingCode: widget.bookingCode,
        startOtp: widget.startOtp,
        driverName: widget.driverName,
        driverPhone: widget.driverPhone,
        driverRating: widget.driverRating,
        driverPhotoUrl: widget.driverPhotoUrl,
        estimatedFare: widget.estimatedFare,
        pickupLat: widget.pickupLat,
        pickupLng: widget.pickupLng,
        dropoffLat: widget.dropoffLat,
        dropoffLng: widget.dropoffLng,
      ),
    );
  }

  void _goHomeWithActiveTrip() {
    if (_hasRealBooking) {
      _registerActiveTrip();
    }
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const ObparkHomeScreen()),
      (route) => false,
    );
  }

  @override
  void dispose() {
    _statusPollTimer?.cancel();
    _statusSub?.cancel();
    _trackingService.dispose();
    super.dispose();
  }

  Future<void> _startLiveStatusSync() async {
    _statusSub = _trackingService.statusStream.listen((event) {
      if (!mounted) return;
      _handleStatusUpdate(event.status);
    });

    final token = await _apiClient.getAccessToken();
    if (!mounted) return;
    _trackingService.connectAndJoin(
      bookingId: widget.bookingId!,
      accessToken: token,
    );

    await _pollBookingStatus();
    _statusPollTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      _pollBookingStatus();
    });
  }

  Future<void> _pollBookingStatus() async {
    if (!_hasRealBooking || _hasAutoNavigated || !mounted) return;
    try {
      final latest = await _bookingService.getBookingById(widget.bookingId!);
      if (!mounted || _hasAutoNavigated) return;
      _handleStatusUpdate(latest.status, latest: latest);
    } catch (_) {}
  }

  void _handleStatusUpdate(String status, {CustomerBookingResult? latest}) {
    if (_hasAutoNavigated || !mounted) return;
    final normalized = status.toUpperCase();
    if (normalized == 'ARRIVED' ||
        normalized == 'IN_PROGRESS' ||
        normalized == 'COMPLETED') {
      _hasAutoNavigated = true;
      _statusPollTimer?.cancel();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => BookDriverTrackDriverScreen(
            driverPreference: widget.driverPreference,
            pickupLocation: widget.pickupLocation,
            dropoffLocation: widget.dropoffLocation,
            tripType: widget.tripType,
            isImmediate: widget.isImmediate,
            timeEstimate: widget.timeEstimate,
            scheduledDateTime: widget.scheduledDateTime,
            bookingId: widget.bookingId,
            bookingCode: latest?.bookingCode ?? widget.bookingCode,
            startOtp: latest?.startOtp ?? widget.startOtp,
            driverName: latest?.crewName ?? widget.driverName,
            driverPhone: latest?.crewPhone ?? widget.driverPhone,
            driverRating: latest?.crewRating ?? widget.driverRating,
            driverPhotoUrl: latest?.crewPhotoUrl ?? widget.driverPhotoUrl,
            estimatedFare: latest?.estimatedFare ?? widget.estimatedFare,
            pickupLat: latest?.pickupLat ?? widget.pickupLat,
            pickupLng: latest?.pickupLng ?? widget.pickupLng,
            dropoffLat: latest?.dropoffLat ?? widget.dropoffLat,
            dropoffLng: latest?.dropoffLng ?? widget.dropoffLng,
          ),
        ),
      );
    } else if (normalized == 'CANCELLED') {
      _hasAutoNavigated = true;
      _statusPollTimer?.cancel();
      showMechanicCancelledDialog(
        context,
        serviceTitle: '${widget.pickupLocation} → ${widget.dropoffLocation}',
        bookingCode: latest?.bookingCode ?? widget.bookingCode,
        mechanicName: latest?.crewName ?? widget.driverName,
        cancelReason: latest?.cancelReason,
        title: 'Driver Cancelled Ride',
        fallbackCrewName: 'The driver',
        jobLabel: 'ride',
        detailLabel: 'Trip',
      );
    }
  }

  String get _vehicleModelText => widget.driverPreference.title;

  void _showFareDetailsSheet() {
    showAnchoredGlassMenu(
      context: context,
      anchorKey: _fareDetailsKey,
      minWidth: 280,
      maxHeight: 280,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Fare Breakdown',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: primaryDark,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.close, color: primaryDark, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _buildFareRow('Base Driver Rate (${widget.driverPreference.title})', widget.driverPreference.priceText),
              const SizedBox(height: 8),
              _buildFareRow('Platform Service Fee', '₹30'),
              const SizedBox(height: 8),
              _buildFareRow('Taxes & GST (18%)', 'Included'),
              const Divider(height: 20, color: borderColor),
              _buildFareRow('Total Estimated Fare', widget.driverPreference.priceText, isTotal: true),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFareRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: isTotal ? 13 : 12,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isTotal ? primaryDark : AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: isTotal ? 16 : 13,
            fontWeight: isTotal ? FontWeight.w900 : FontWeight.bold,
            color: primaryDark,
          ),
        ),
      ],
    );
  }

  void _confirmBooking() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookDriverBookingSummaryScreen(
          driverPreference: widget.driverPreference,
          pickupLocation: widget.pickupLocation,
          dropoffLocation: widget.dropoffLocation,
          tripType: widget.tripType,
          isImmediate: widget.isImmediate,
          timeEstimate: widget.timeEstimate,
          scheduledDateTime: widget.scheduledDateTime,
          bookingId: widget.bookingId,
          bookingCode: widget.bookingCode,
          startOtp: widget.startOtp,
          driverName: widget.driverName,
          driverPhone: widget.driverPhone,
          driverRating: widget.driverRating,
          driverPhotoUrl: widget.driverPhotoUrl,
          estimatedFare: widget.estimatedFare,
          pickupLat: widget.pickupLat,
          pickupLng: widget.pickupLng,
          dropoffLat: widget.dropoffLat,
          dropoffLng: widget.dropoffLng,
        ),
      ),
    );
  }

  void _openLiveTracking() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookDriverTrackDriverScreen(
          driverPreference: widget.driverPreference,
          pickupLocation: widget.pickupLocation,
          dropoffLocation: widget.dropoffLocation,
          tripType: widget.tripType,
          isImmediate: widget.isImmediate,
          timeEstimate: widget.timeEstimate,
          scheduledDateTime: widget.scheduledDateTime,
          bookingId: widget.bookingId,
          bookingCode: widget.bookingCode,
          startOtp: widget.startOtp,
          driverName: widget.driverName,
          driverPhone: widget.driverPhone,
          driverRating: widget.driverRating,
          driverPhotoUrl: widget.driverPhotoUrl,
          estimatedFare: widget.estimatedFare,
          pickupLat: widget.pickupLat,
          pickupLng: widget.pickupLng,
          dropoffLat: widget.dropoffLat,
          dropoffLng: widget.dropoffLng,
        ),
      ),
    );
  }

  void _cancelBooking() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text(
            'Cancel Booking?',
            style: TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: primaryDark,
            ),
          ),
          content: const Text(
            'Are you sure you want to cancel this driver booking?',
            style: TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'No',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                if (widget.bookingId != null) {
                  try {
                    await DriverBookingService().cancelBooking(
                      widget.bookingId!,
                      'Cancelled by customer',
                    );
                  } catch (_) {}
                }
                if (!mounted) return;
                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(
                    content: Text('Driver booking cancelled'),
                    backgroundColor: AppColors.darkBackground,
                  ),
                );
                Navigator.pushAndRemoveUntil(
                  this.context,
                  MaterialPageRoute(builder: (context) => const ObparkHomeScreen()),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Yes',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_hasRealBooking,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _hasRealBooking) {
          _goHomeWithActiveTrip();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Top Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CustomBackButton(
                          onPressed:
                              _hasRealBooking ? _goHomeWithActiveTrip : null,
                        ),
                      const Expanded(
                        child: Text(
                          'Driver Found!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48), // Balance leading back button
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Here's your driver details",
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Neumorphic Rounded Details Sheet
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  border: Border(
                    top: BorderSide(color: Colors.white.withValues(alpha: 0.9), width: 1.5),
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 16,
                      offset: Offset(0, -4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Driver Profile Section
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Driver Avatar
                          DriverAvatar(
                            photoUrl: widget.driverPhotoUrl,
                            driverName: widget.driverName,
                            size: 60,
                            backgroundColor: AppColors.secondarySurface,
                            borderColor: borderColor,
                            borderWidth: 2,
                          ),
                          const SizedBox(width: 14),

                          // Name, Experience, Trips
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.driverName ?? 'OBCREW Driver',
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: primaryDark,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.star, color: Colors.amber, size: 14),
                                    const SizedBox(width: 4),
                                    Text(
                                      widget.driverPhone ?? 'Verified Partner',
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  widget.bookingCode != null
                                      ? 'Booking ${widget.bookingCode}'
                                      : '8+ Years Experience',
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Rating Badge
                          Row(
                            children: [
                              const Icon(Icons.star, color: primaryDark, size: 15),
                              const SizedBox(width: 3),
                              Text(
                                widget.driverRating != null
                                    ? widget.driverRating!.toStringAsFixed(1)
                                    : '—',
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
                      ),

                      if (widget.startOtp != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: accentGreen,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: primaryDark.withValues(alpha: 0.2)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Share Start OTP with Driver',
                                style: TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: primaryDark,
                                ),
                              ),
                              Text(
                                widget.startOtp!,
                                style: const TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 3,
                                  color: primaryDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 20),

                      // 2. Vehicle Card Container
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: AppColors.neumorphicDecoration(borderRadius: 12),
                        child: Column(
                          children: [
                            // Car Graphic / Icon
                            Container(
                              height: 80,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE9EEEC),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.directions_car,
                                  size: 54,
                                  color: primaryDark,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Booking / Driver Reference
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                widget.bookingId != null && widget.bookingId!.trim().isNotEmpty
                                    ? 'Booking #${widget.bookingId!.trim().substring(0, widget.bookingId!.trim().length > 8 ? 8 : widget.bookingId!.trim().length).toUpperCase()}'
                                    : 'OBCREW Driver',
                                style: const TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: primaryDark,
                                ),
                              ),
                            ),
                            const SizedBox(height: 3),

                            // Vehicle Model & Color
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                _vehicleModelText,
                                style: const TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // 3. Trust Badges Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildTrustBadge(Icons.timer_outlined, 'On-time'),
                          _buildTrustBadge(Icons.verified_user_outlined, 'Verified'),
                          _buildTrustBadge(Icons.workspace_premium_outlined, 'Experienced'),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // 4. Estimated Fare Section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Estimated Fare',
                                style: TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                widget.driverPreference.priceText,
                                style: const TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: primaryDark,
                                ),
                              ),
                            ],
                          ),

                          // "View Fare Details" Button
                          InkWell(
                            key: _fareDetailsKey,
                            onTap: _showFareDetailsSheet,
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE9EEEC),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.8)),
                              ),
                              child: const Text(
                                'View Fare Details',
                                style: TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: primaryDark,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // 5. Action Buttons
                      if (_hasRealBooking) ...[
                        // Primary action for live bookings: Track Live Driver
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: _openLiveTracking,
                            icon: const Icon(Icons.my_location, size: 18, color: AppColors.brandContrast),
                            label: const Text(
                              'Track Live Driver',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppColors.brandContrast,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.brandPrimary,
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: OutlinedButton(
                            onPressed: _confirmBooking,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: accentGreen,
                              side: BorderSide(color: primaryDark.withValues(alpha: 0.3), width: 1.2),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              'View Summary & Payment',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: primaryDark,
                              ),
                            ),
                          ),
                        ),
                      ] else ...[
                        // Confirm Booking Button (demo/offline flow)
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _confirmBooking,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.brandPrimary,
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              'Confirm Booking',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppColors.brandContrast,
                              ),
                            ),
                          ),
                        ),
                      ],

                      // Cancel Button (only allowed before a real driver accepts with OTP)
                      if (!_hasRealBooking)
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: OutlinedButton(
                            onPressed: _cancelBooking,
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: borderColor, width: 1.2),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 14,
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
    ),
    );
  }

  Widget _buildTrustBadge(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: primaryDark),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: primaryDark,
          ),
        ),
      ],
    );
  }
}
