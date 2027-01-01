import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:ob_park/data/services/active_driver_trip_store.dart';
import 'package:ob_park/data/services/api_client.dart';
import 'package:ob_park/data/services/driver_booking_service.dart';
import 'package:ob_park/data/services/mechanic_service.dart';
import 'package:ob_park/services/driver_tracking_service.dart';
import 'package:ob_park/services/google_maps_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'BookMechanicCompletedScreen.dart';
import 'BookMechanicServiceInProgressScreen.dart';
import 'BookMechanicTrackScreen.dart';
import 'mechanic_cancelled_dialog.dart';
import '../HomeScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';

class BookMechanicAssignedScreen extends StatefulWidget {
  final String serviceTitle;
  final String registrationNumber;
  final String? bookingId;
  final String? startOtp;
  final String? mechanicName;
  final String? mechanicPhone;
  final double? mechanicRating;
  final String? pickupAddress;
  final double? pickupLat;
  final double? pickupLng;

  const BookMechanicAssignedScreen({
    super.key,
    this.serviceTitle = 'General Service',
    this.registrationNumber = '',
    this.bookingId,
    this.startOtp,
    this.mechanicName,
    this.mechanicPhone,
    this.mechanicRating,
    this.pickupAddress,
    this.pickupLat,
    this.pickupLng,
  });

  @override
  State<BookMechanicAssignedScreen> createState() =>
      _BookMechanicAssignedScreenState();
}

class _BookMechanicAssignedScreenState
    extends State<BookMechanicAssignedScreen> {
  static const Color primaryDark = AppColors.textPrimary;
  static const LatLng _fallbackCenter = LatLng(20.5937, 78.9629);

  GoogleMapController? _mapController;
  final DriverTrackingService _trackingService = DriverTrackingService();
  final DriverBookingService _bookingService = DriverBookingService();
  final MechanicService _mechanicService = MechanicService();
  final ApiClient _apiClient = ApiClient();
  late final GoogleMapsService _mapsService;

  LatLng? _repairLocation;
  LatLng? _mechanicLocation;
  double _mechanicHeading = 0.0;
  List<LatLng> _routePoints = const [];

  String? _mechanicContactName;
  String? _mechanicContactPhone;
  double? _mechanicRating;
  String? _startOtp;
  String? _bookingCode;
  String? _cancelReason;
  bool _hasHandledCancellation = false;
  String _status = 'ACCEPTED';
  String _etaText = 'Calculating...';
  String _distanceText = 'Locating mechanic...';
  DateTime? _lastRouteFetch;

  StreamSubscription<DriverLocationUpdate>? _locSub;
  StreamSubscription<DriverJobStatusUpdate>? _statusSub;
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    final envKey = dotenv.isInitialized
        ? (dotenv.maybeGet('MAPS_API_KEY')?.trim() ?? '')
        : '';
    final apiKey = envKey.isNotEmpty
        ? envKey
        : const String.fromEnvironment('MAPS_API_KEY');
    _mapsService = GoogleMapsService(apiKey);

    _mechanicContactName = widget.mechanicName;
    _mechanicContactPhone = widget.mechanicPhone;
    _mechanicRating = widget.mechanicRating;
    _startOtp = widget.startOtp;
    if (widget.pickupLat != null && widget.pickupLng != null) {
      _repairLocation = LatLng(widget.pickupLat!, widget.pickupLng!);
    }

    if (widget.bookingId != null && widget.bookingId!.isNotEmpty) {
      _initLiveData(widget.bookingId!);
    }
  }

  Future<void> _initLiveData(String bookingId) async {
    await Future.wait([
      _syncBooking(bookingId),
      _fetchEmergencyContact(bookingId),
    ]);
    if (!mounted) return;

    final token = await _apiClient.getAccessToken();
    _trackingService.connectAndJoin(bookingId: bookingId, accessToken: token);

    _locSub = _trackingService.locationStream.listen((update) {
      if (!mounted) return;
      setState(() {
        _mechanicLocation = LatLng(update.latitude, update.longitude);
        _mechanicHeading = update.heading;
      });
      _refreshRouteAndEta();
      _fitCamera();
    });

    _statusSub = _trackingService.statusStream.listen((update) {
      if (!mounted) return;
      _handleStatusTransition(update.status);
    });

    _pollTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      _syncBooking(bookingId);
    });
  }

  Future<void> _fetchEmergencyContact(String bookingId) async {
    try {
      final c = await _mechanicService.getEmergencyContact(bookingId);
      if (!mounted) return;
      setState(() {
        if ((_mechanicContactName == null ||
                _mechanicContactName!.trim().isEmpty ||
                _mechanicContactName == 'Assigned Mechanic') &&
            c.name.trim().isNotEmpty &&
            c.name != 'Assigned Mechanic') {
          _mechanicContactName = c.name;
        }
        if ((_mechanicContactPhone == null ||
                _mechanicContactPhone!.trim().isEmpty) &&
            c.phoneNumber.trim().isNotEmpty) {
          _mechanicContactPhone = c.phoneNumber;
        }
      });
    } catch (_) {}
  }

  Future<void> _syncBooking(String bookingId) async {
    try {
      final latest = await _bookingService.getBookingById(bookingId);
      if (!mounted) return;
      ActiveDriverTripStore.instance.updateFromBooking(latest);
      setState(() {
        if (latest.crewName != null && latest.crewName!.trim().isNotEmpty) {
          _mechanicContactName = latest.crewName;
        }
        if (latest.crewPhone != null && latest.crewPhone!.trim().isNotEmpty) {
          _mechanicContactPhone = latest.crewPhone;
        }
        if (latest.crewRating != null) {
          _mechanicRating = latest.crewRating;
        }
        if (latest.startOtp != null && latest.startOtp!.isNotEmpty) {
          _startOtp = latest.startOtp;
        }
        if (latest.bookingCode.isNotEmpty) {
          _bookingCode = latest.bookingCode;
        }
        if (latest.cancelReason != null &&
            latest.cancelReason!.trim().isNotEmpty) {
          _cancelReason = latest.cancelReason;
        }
        if (_repairLocation == null &&
            latest.pickupLat != null &&
            latest.pickupLng != null) {
          _repairLocation = LatLng(latest.pickupLat!, latest.pickupLng!);
          _fitCamera();
        }
        if (_mechanicLocation == null &&
            latest.crewLat != null &&
            latest.crewLng != null) {
          _mechanicLocation = LatLng(latest.crewLat!, latest.crewLng!);
          _refreshRouteAndEta();
          _fitCamera();
        }
      });
      _handleStatusTransition(latest.status);
    } catch (_) {}
  }

  void _handleStatusTransition(String rawStatus) {
    final normalized = rawStatus.toUpperCase();
    if (!mounted) return;
    setState(() => _status = normalized);
    if (normalized == 'IN_PROGRESS') {
      _pollTimer?.cancel();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => BookMechanicServiceInProgressScreen(
            serviceTitle: widget.serviceTitle,
            mechanicName: _mechanicContactName ?? 'Assigned Mechanic',
            mechanicRating: _mechanicRating != null
                ? '${_mechanicRating!.toStringAsFixed(1)} rating'
                : 'Verified Mechanic',
            bookingId: widget.bookingId,
          ),
        ),
      );
    } else if (normalized == 'COMPLETED') {
      _pollTimer?.cancel();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => BookMechanicCompletedScreen(
            serviceTitle: widget.serviceTitle,
            bookingId: widget.bookingId,
          ),
        ),
      );
    } else if (normalized == 'CANCELLED' && !_hasHandledCancellation) {
      _hasHandledCancellation = true;
      _pollTimer?.cancel();
      showMechanicCancelledDialog(
        context,
        serviceTitle: widget.serviceTitle,
        bookingCode: _bookingCode,
        mechanicName: _mechanicContactName,
        cancelReason: _cancelReason,
      );
    }
  }

  Future<void> _refreshRouteAndEta({bool force = false}) async {
    if (_mechanicLocation == null || _repairLocation == null) return;
    final now = DateTime.now();
    if (!force &&
        _lastRouteFetch != null &&
        now.difference(_lastRouteFetch!).inSeconds < 10) {
      return;
    }
    _lastRouteFetch = now;

    final route = await _mapsService.getRoute(
      origin: _mechanicLocation!,
      destination: _repairLocation!,
    );
    if (!mounted) return;
    if (route != null) {
      setState(() {
        _etaText = route.duration;
        _distanceText = 'Distance: ${route.distance} away';
        _routePoints = route.polylinePoints;
      });
      return;
    }

    final km = _haversineKm(_mechanicLocation!, _repairLocation!);
    final mins = math.max(1, (km * 2.5).round());
    setState(() {
      _etaText = '$mins min${mins == 1 ? '' : 's'}';
      _distanceText = 'Distance: ${km.toStringAsFixed(1)} km away';
      _routePoints = [_mechanicLocation!, _repairLocation!];
    });
  }

  double _haversineKm(LatLng a, LatLng b) {
    const r = 6371.0;
    final dLat = (b.latitude - a.latitude) * math.pi / 180;
    final dLon = (b.longitude - a.longitude) * math.pi / 180;
    final lat1 = a.latitude * math.pi / 180;
    final lat2 = b.latitude * math.pi / 180;
    final h = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1) *
            math.cos(lat2) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    return 2 * r * math.atan2(math.sqrt(h), math.sqrt(1 - h));
  }

  void _fitCamera() {
    final controller = _mapController;
    if (controller == null) return;
    if (_repairLocation != null && _mechanicLocation != null) {
      final bounds = LatLngBounds(
        southwest: LatLng(
          math.min(_repairLocation!.latitude, _mechanicLocation!.latitude),
          math.min(_repairLocation!.longitude, _mechanicLocation!.longitude),
        ),
        northeast: LatLng(
          math.max(_repairLocation!.latitude, _mechanicLocation!.latitude),
          math.max(_repairLocation!.longitude, _mechanicLocation!.longitude),
        ),
      );
      controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 48));
    } else if (_repairLocation != null) {
      controller.animateCamera(
        CameraUpdate.newLatLngZoom(_repairLocation!, 14.5),
      );
    } else if (_mechanicLocation != null) {
      controller.animateCamera(
        CameraUpdate.newLatLngZoom(_mechanicLocation!, 14.5),
      );
    }
  }

  Future<void> _callMechanic() async {
    final phone = _mechanicContactPhone?.trim() ?? '';
    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mechanic phone number unavailable.')),
      );
      return;
    }
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _openFullScreenTrack() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookMechanicTrackScreen(
          bookingId: widget.bookingId,
          serviceTitle: widget.serviceTitle,
          registrationNumber: widget.registrationNumber,
          startOtp: _startOtp,
          mechanicName: _mechanicContactName,
          mechanicPhone: _mechanicContactPhone,
          mechanicRating: _mechanicRating,
          pickupAddress: widget.pickupAddress,
          pickupLat: _repairLocation?.latitude ?? widget.pickupLat,
          pickupLng: _repairLocation?.longitude ?? widget.pickupLng,
          initialMechanicLocation: _mechanicLocation,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _locSub?.cancel();
    _statusSub?.cancel();
    _trackingService.dispose();
    _mapController?.dispose();
    super.dispose();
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
        leading: IconButton(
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
            color: AppColors.textPrimary,
            size: 24,
          ),
        ),
        centerTitle: true,
        title: const Text(
          'Mechanic Assigned',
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
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Text(
                _status == 'ARRIVED'
                    ? 'Your mechanic has arrived'
                    : 'Your mechanic is on the way',
                style: const TextStyle(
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
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                      child: Container(
                        decoration: AppColors.neumorphicDecoration(borderRadius: 12),
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Mechanic Profile Section
                            Row(
                              children: [
                                Container(
                                  width: 72,
                                  height: 72,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.grey.shade200,
                                    border: Border.all(
                                      color: primaryDark.withValues(alpha: 0.2),
                                      width: 2,
                                    ),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.engineering_rounded,
                                      size: 42,
                                      color: primaryDark,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        (_mechanicContactName != null &&
                                                _mechanicContactName!.trim().isNotEmpty)
                                            ? _mechanicContactName!.trim()
                                            : 'Assigned Mechanic',
                                        style: const TextStyle(
                                          fontFamily: 'HelveticaNeue',
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: primaryDark,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      if (_mechanicRating != null)
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.star_rounded,
                                              color: Colors.amber,
                                              size: 18,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              _mechanicRating!.toStringAsFixed(1),
                                              style: const TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.black87,
                                              ),
                                            ),
                                          ],
                                        ),
                                      const SizedBox(height: 2),
                                      Text(
                                        widget.serviceTitle,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: Colors.grey,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      if (_startOtp != null &&
                                          _startOtp!.isNotEmpty) ...[
                                        const SizedBox(height: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.secondarySurface,
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            'Start OTP: $_startOtp',
                                            style: const TextStyle(
                                              fontFamily: 'HelveticaNeue',
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: primaryDark,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 18),

                            // Verification Badges Row
                            Row(
                              children: [
                                Expanded(
                                  child: _buildBadge(
                                    icon: Icons.verified_user_outlined,
                                    title: 'Background Verified',
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _buildBadge(
                                    icon: Icons.workspace_premium_outlined,
                                    title: 'Top Rated Mechanic',
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 22),

                            // ETA & Distance Section
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'ETA',
                                      style: TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _etaText,
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: primaryDark,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _distanceText,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: Colors.grey,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),

                            const SizedBox(height: 14),

                            // Live Map Preview
                            Container(
                              height: 160,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(18),
                                child: GoogleMap(
                                  initialCameraPosition: CameraPosition(
                                    target: _repairLocation ??
                                        _mechanicLocation ??
                                        _fallbackCenter,
                                    zoom: (_repairLocation ?? _mechanicLocation) !=
                                            null
                                        ? 14.0
                                        : 5.0,
                                  ),
                                  markers: {
                                    if (_mechanicLocation != null)
                                      Marker(
                                        markerId: const MarkerId('mechanic'),
                                        position: _mechanicLocation!,
                                        rotation: _mechanicHeading,
                                        infoWindow: InfoWindow(
                                          title:
                                              _mechanicContactName ?? 'Mechanic',
                                        ),
                                        icon: BitmapDescriptor
                                            .defaultMarkerWithHue(
                                                BitmapDescriptor.hueCyan),
                                      ),
                                    if (_repairLocation != null)
                                      Marker(
                                        markerId: const MarkerId('user'),
                                        position: _repairLocation!,
                                        infoWindow: InfoWindow(
                                          title: 'Repair Location',
                                          snippet: widget.pickupAddress,
                                        ),
                                        icon: BitmapDescriptor
                                            .defaultMarkerWithHue(
                                                BitmapDescriptor.hueGreen),
                                      ),
                                  },
                                  polylines: {
                                    if (_routePoints.length >= 2)
                                      Polyline(
                                        polylineId:
                                            const PolylineId('mechanic_route'),
                                        points: _routePoints,
                                        color: primaryDark,
                                        width: 4,
                                        patterns: [
                                          PatternItem.dash(16),
                                          PatternItem.gap(8),
                                        ],
                                      ),
                                  },
                                  zoomControlsEnabled: false,
                                  myLocationButtonEnabled: false,
                                  onMapCreated: (controller) {
                                    _mapController = controller;
                                    _fitCamera();
                                  },
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            // Action Buttons Row (Call, Message, Track)
                            Row(
                              children: [
                                Expanded(
                                  child: _buildActionButton(
                                    icon: Icons.phone_outlined,
                                    label: 'Call',
                                    onTap: _callMechanic,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _buildActionButton(
                                    icon: Icons.chat_bubble_outline_rounded,
                                    label: 'Message',
                                    onTap: () {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Opening chat with ${_mechanicContactName ?? 'Assigned Mechanic'}...',
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _buildActionButton(
                                    icon: Icons.near_me_outlined,
                                    label: 'Track',
                                    onTap: _openFullScreenTrack,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                    ),

                    // View Booking Pinned Button at Bottom
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Pressable(
                        onTap: _onViewBookingTap,
                        child: Container(
                          width: double.infinity,
                          height: 54,
                          decoration: AppColors.skeuomorphicCtaDecoration(
                            borderRadius: 10,
                          ),
                          child: const Center(
                            child: Text(
                              'View Booking',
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

  void _onViewBookingTap() {
    final normalized = _status.toUpperCase();
    if (normalized == 'IN_PROGRESS') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => BookMechanicServiceInProgressScreen(
            serviceTitle: widget.serviceTitle,
            mechanicName: _mechanicContactName ?? 'Assigned Mechanic',
            mechanicRating: _mechanicRating != null
                ? '${_mechanicRating!.toStringAsFixed(1)} rating'
                : 'Verified Mechanic',
            bookingId: widget.bookingId,
          ),
        ),
      );
      return;
    }
    if (normalized == 'COMPLETED') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => BookMechanicCompletedScreen(
            serviceTitle: widget.serviceTitle,
            bookingId: widget.bookingId,
          ),
        ),
      );
      return;
    }
    _showBookingDetailsSheet();
  }

  void _showBookingDetailsSheet() {
    final normalized = _status.toUpperCase();
    final isArrived = normalized == 'ARRIVED';
    final statusLabel = isArrived
        ? 'Mechanic arrived — share OTP to start'
        : 'Waiting for mechanic to start work';
    final otp = (_startOtp ?? widget.startOtp ?? '').trim();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Booking Details',
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.formCard,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.hourglass_top_rounded,
                        size: 15,
                        color: AppColors.brandContrast,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        statusLabel,
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: AppColors.neumorphicDecoration(borderRadius: 14),
                  child: Column(
                    children: [
                      _detailRow('Service', widget.serviceTitle),
                      if (widget.registrationNumber.trim().isNotEmpty) ...[
                        const Divider(color: AppColors.frostedDivider),
                        _detailRow('Vehicle', widget.registrationNumber.trim()),
                      ],
                      if ((_bookingCode ?? widget.bookingId ?? '').isNotEmpty) ...[
                        const Divider(color: AppColors.frostedDivider),
                        _detailRow(
                          'Booking ID',
                          _bookingCode ?? widget.bookingId!,
                        ),
                      ],
                      const Divider(color: AppColors.frostedDivider),
                      _detailRow(
                        'Mechanic',
                        _mechanicContactName ?? 'Assigned Mechanic',
                      ),
                      if ((widget.pickupAddress ?? '').trim().isNotEmpty) ...[
                        const Divider(color: AppColors.frostedDivider),
                        _detailRow('Location', widget.pickupAddress!.trim()),
                      ],
                    ],
                  ),
                ),
                if (otp.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.formCard,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Share this Start OTP with your mechanic to begin work',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          otp,
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 3,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandPrimary,
                      foregroundColor: AppColors.brandContrast,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    child: const Text(
                      'Got It',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 12.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge({
    required IconData icon,
    required String title,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: primaryDark.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 16,
            color: primaryDark,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: primaryDark,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: AppColors.neumorphicDecoration(borderRadius: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: primaryDark,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: primaryDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
