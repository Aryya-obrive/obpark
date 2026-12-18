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
import '../HomeScreen.dart';
import 'BookMechanicCompletedScreen.dart';
import 'BookMechanicServiceInProgressScreen.dart';
import 'mechanic_cancelled_dialog.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class BookMechanicTrackScreen extends StatefulWidget {
  final String? bookingId;
  final String serviceTitle;
  final String registrationNumber;
  final String? startOtp;
  final String? mechanicName;
  final String? mechanicPhone;
  final double? mechanicRating;
  final String? pickupAddress;
  final double? pickupLat;
  final double? pickupLng;
  final LatLng? initialMechanicLocation;

  const BookMechanicTrackScreen({
    super.key,
    this.bookingId,
    this.serviceTitle = 'Mechanic Service',
    this.registrationNumber = 'KA 05 AB 1234',
    this.startOtp,
    this.mechanicName,
    this.mechanicPhone,
    this.mechanicRating,
    this.pickupAddress,
    this.pickupLat,
    this.pickupLng,
    this.initialMechanicLocation,
  });

  @override
  State<BookMechanicTrackScreen> createState() =>
      _BookMechanicTrackScreenState();
}

class _BookMechanicTrackScreenState extends State<BookMechanicTrackScreen> {
  static const Color primaryDark = AppColors.textPrimary;
  static const LatLng _defaultCenter = LatLng(20.5937, 78.9629);

  GoogleMapController? _mapController;
  final DriverTrackingService _trackingService = DriverTrackingService();
  final DriverBookingService _bookingService = DriverBookingService();
  final ApiClient _apiClient = ApiClient();
  late final GoogleMapsService _mapsService;

  LatLng? _repairLocation;
  LatLng? _mechanicLocation;
  double _mechanicHeading = 0.0;
  List<LatLng> _routePoints = const [];

  String? _mechanicName;
  String? _mechanicPhone;
  double? _mechanicRating;
  String? _startOtp;
  String? _bookingCode;
  String? _cancelReason;
  bool _hasHandledCancellation = false;
  String _status = 'ACCEPTED';
  String _etaText = 'Calculating...';
  String _distanceText = 'Waiting for live GPS';
  bool _hasCentered = false;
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

    _mechanicName = widget.mechanicName;
    _mechanicPhone = widget.mechanicPhone;
    _mechanicRating = widget.mechanicRating;
    _startOtp = widget.startOtp;
    if (widget.pickupLat != null && widget.pickupLng != null) {
      _repairLocation = LatLng(widget.pickupLat!, widget.pickupLng!);
    }
    _mechanicLocation = widget.initialMechanicLocation;

    _initTracking();
    if (_mechanicLocation != null && _repairLocation != null) {
      _refreshRouteAndEta(force: true);
    }
  }

  Future<void> _initTracking() async {
    final bookingId = widget.bookingId;
    if (bookingId == null || bookingId.isEmpty) return;

    await _syncBookingDetails();
    if (!mounted) return;
    await _fetchEmergencyContact(bookingId);
    if (!mounted) return;

    final token = await _apiClient.getAccessToken();
    _trackingService.connectAndJoin(bookingId: bookingId, accessToken: token);

    _locSub = _trackingService.locationStream.listen((update) {
      if (!mounted) return;
      final next = LatLng(update.latitude, update.longitude);
      setState(() {
        _mechanicLocation = next;
        _mechanicHeading = update.heading;
      });
      _refreshRouteAndEta();
      _fitCamera();
    });

    _statusSub = _trackingService.statusStream.listen((update) {
      if (!mounted) return;
      _handleStatusChange(update.status);
    });

    _pollTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      _syncBookingDetails();
    });
  }

  Future<void> _fetchEmergencyContact(String bookingId) async {
    if (_mechanicPhone != null && _mechanicPhone!.trim().isNotEmpty) return;
    try {
      final c = await MechanicService().getEmergencyContact(bookingId);
      if (!mounted) return;
      setState(() {
        if ((_mechanicName == null || _mechanicName!.trim().isEmpty) &&
            c.name.trim().isNotEmpty &&
            c.name != 'Assigned Mechanic') {
          _mechanicName = c.name;
        }
        if ((_mechanicPhone == null || _mechanicPhone!.trim().isEmpty) &&
            c.phoneNumber.trim().isNotEmpty) {
          _mechanicPhone = c.phoneNumber;
        }
      });
    } catch (_) {}
  }

  Future<void> _syncBookingDetails() async {
    final bookingId = widget.bookingId;
    if (bookingId == null || bookingId.isEmpty || !mounted) return;
    try {
      final latest = await _bookingService.getBookingById(bookingId);
      if (!mounted) return;
      ActiveDriverTripStore.instance.updateFromBooking(latest);
      setState(() {
        if (latest.crewName != null && latest.crewName!.trim().isNotEmpty) {
          _mechanicName = latest.crewName;
        }
        if (latest.crewPhone != null && latest.crewPhone!.trim().isNotEmpty) {
          _mechanicPhone = latest.crewPhone;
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
        }
        if (_mechanicLocation == null &&
            latest.crewLat != null &&
            latest.crewLng != null) {
          _mechanicLocation = LatLng(latest.crewLat!, latest.crewLng!);
          _refreshRouteAndEta();
          _fitCamera();
        }
      });
      _handleStatusChange(latest.status);
    } catch (_) {}
  }

  void _handleStatusChange(String rawStatus) {
    final normalized = rawStatus.toUpperCase();
    if (!mounted) return;
    setState(() => _status = normalized);
    if (normalized == 'IN_PROGRESS') {
      _pollTimer?.cancel();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => BookMechanicServiceInProgressScreen(
            mechanicName: _mechanicName ?? 'Assigned Mechanic',
            mechanicRating: _mechanicRating != null
                ? '${_mechanicRating!.toStringAsFixed(1)} rating'
                : 'Verified Mechanic',
            serviceTitle: widget.serviceTitle,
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
        mechanicName: _mechanicName,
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
        _distanceText = '${route.distance} away';
        _routePoints = route.polylinePoints;
      });
      return;
    }

    final km = _haversineKm(_mechanicLocation!, _repairLocation!);
    final mins = math.max(1, (km * 2.5).round());
    setState(() {
      _etaText = '$mins min${mins == 1 ? '' : 's'}';
      _distanceText = '${km.toStringAsFixed(1)} km away';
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
      controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 70));
      _hasCentered = true;
    } else if (!_hasCentered && (_repairLocation ?? _mechanicLocation) != null) {
      controller.animateCamera(
        CameraUpdate.newLatLngZoom((_repairLocation ?? _mechanicLocation)!, 15),
      );
      _hasCentered = true;
    }
  }

  Future<void> _callMechanic() async {
    final phone = _mechanicPhone?.trim() ?? '';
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
    final markers = <Marker>{
      if (_repairLocation != null)
        Marker(
          markerId: const MarkerId('repair_location'),
          position: _repairLocation!,
          infoWindow: InfoWindow(
            title: 'Repair Location',
            snippet: widget.pickupAddress,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        ),
      if (_mechanicLocation != null)
        Marker(
          markerId: const MarkerId('mechanic_live'),
          position: _mechanicLocation!,
          rotation: _mechanicHeading,
          infoWindow: InfoWindow(
            title: _mechanicName ?? 'Assigned Mechanic',
            snippet: 'Live Location',
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueCyan),
        ),
    };

    final polylines = <Polyline>{
      if (_routePoints.length >= 2)
        Polyline(
          polylineId: const PolylineId('mechanic_live_route'),
          points: _routePoints,
          color: primaryDark,
          width: 5,
        ),
    };

    final target = _repairLocation ?? _mechanicLocation ?? _defaultCenter;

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
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: target,
              zoom: (_repairLocation ?? _mechanicLocation) != null ? 14.5 : 5.0,
            ),
            markers: markers,
            polylines: polylines,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            onMapCreated: (controller) {
              _mapController = controller;
              _fitCamera();
            },
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.white,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: primaryDark),
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ObparkHomeScreen(),
                          ),
                          (route) => false,
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: primaryDark,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Text(
                        _status == 'ARRIVED'
                            ? 'Mechanic has arrived'
                            : 'Mechanic on the way',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 20,
            child: SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.14),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.secondarySurface,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.engineering_rounded,
                            color: primaryDark,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _mechanicName ?? 'Assigned Mechanic',
                                style: const TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: primaryDark,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$_etaText • $_distanceText',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_startOtp != null && _startOtp!.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.secondarySurface,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'OTP $_startOtp',
                              style: const TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: primaryDark,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _callMechanic,
                            icon: const Icon(Icons.phone_outlined, size: 18),
                            label: const Text('Call'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: primaryDark,
                              side: const BorderSide(color: primaryDark),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _fitCamera,
                            icon: const Icon(Icons.my_location, size: 18),
                            label: const Text('Recenter'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.brandPrimary,
                              foregroundColor: AppColors.brandContrast,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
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
}
