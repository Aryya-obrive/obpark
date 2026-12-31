import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:ob_park/widgets/liquid_glass_bottom_sheet.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:ob_park/data/services/active_driver_trip_store.dart';
import 'package:ob_park/data/services/api_client.dart';
import 'package:ob_park/data/services/media_upload_service.dart';
import '../HomeScreen.dart';
import 'package:ob_park/data/services/driver_booking_service.dart';
import 'package:ob_park/services/driver_tracking_service.dart';
import 'package:ob_park/services/google_maps_service.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/widgets/DriverAvatar.dart';
import 'package:ob_park/widgets/seat_belt_loader.dart';
import 'BookDriverPreferenceScreen.dart';
import 'BookDriverTripCompletedScreen.dart';
import '../book_mechanic/mechanic_cancelled_dialog.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class BookDriverTrackDriverScreen extends StatefulWidget {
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
  final String? initialStatus;

  const BookDriverTrackDriverScreen({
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
    this.initialStatus,
  });

  @override
  State<BookDriverTrackDriverScreen> createState() =>
      _BookDriverTrackDriverScreenState();
}

class _BookDriverTrackDriverScreenState
    extends State<BookDriverTrackDriverScreen> {
  static const Color primaryDark = AppColors.textPrimary;
  static const Color accentGreen = AppColors.secondarySurface;
  static const Color borderColor = AppColors.border;

  static const LatLng _fallbackPickup = LatLng(12.9352, 77.6245);
  static const LatLng _driverInitialFallback = LatLng(12.9510, 77.6180);

  GoogleMapController? _mapController;

  final GlobalKey _incidentBtnKey = GlobalKey();
  final GlobalKey _rateBtnKey = GlobalKey();

  late final DriverTrackingService _trackingService;
  late final DriverBookingService _bookingService;
  late final GoogleMapsService _mapsService;
  late final ApiClient _apiClient;

  late LatLng _pickupCoords;
  LatLng? _dropoffCoords;
  LatLng? _driverCurrentLocation;
  double _driverHeading = 0.0;

  String _tripStatus = 'ACCEPTED';
  String? _driverName;
  String? _driverPhone;
  double? _driverRating;
  String? _driverPhotoUrl;
  String? _startOtp;
  String? _bookingCode;
  String? _cancelReason;
  String _etaText = 'Calculating...';
  bool _isSocketConnected = false;
  bool _hasCenteredOnDriver = false;
  bool _hasShownRatingSheet = false;
  bool _hasSubmittedRating = false;
  bool _hasHandledCancellation = false;
  bool _isBottomSheetOpen = false;
  bool _isPaying = false;
  bool _isPaid = false;
  String? _activeOrderId;
  late final Razorpay _razorpay;

  DateTime? _lastRouteFetch;
  List<LatLng> _activePolylinePoints = [];

  Timer? _driverMovementTimer;
  Timer? _fallbackPollTimer;
  StreamSubscription<DriverLocationUpdate>? _locationSub;
  StreamSubscription<DriverJobStatusUpdate>? _statusSub;
  StreamSubscription<bool>? _connectionSub;

  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};

  bool get _hasRealBooking =>
      widget.bookingId != null && widget.bookingId!.trim().isNotEmpty;

  String get _displayDriverName =>
      (_driverName != null && _driverName!.trim().isNotEmpty)
          ? _driverName!.trim()
          : 'OBCREW Driver';

  String get _displayDriverPhone =>
      (_driverPhone != null && _driverPhone!.trim().isNotEmpty)
          ? _driverPhone!.trim()
          : '';

  String get _displayDriverRating =>
      _driverRating != null ? _driverRating!.toStringAsFixed(1) : '—';

  String get _statusSubtitle {
    switch (_tripStatus) {
      case 'ARRIVED':
        return _startOtp != null
            ? 'Driver arrived • Share OTP $_startOtp'
            : 'Driver has arrived at pickup';
      case 'IN_PROGRESS':
        return 'Trip in progress to drop-off';
      case 'COMPLETED':
        return 'Trip completed';
      case 'CANCELLED':
        return 'Booking cancelled';
      default:
        return _isSocketConnected
            ? 'Live GPS tracking active'
            : 'Live tracking of your driver';
    }
  }

  String get _vehicleModelText => widget.driverPreference.title;

  @override
  void initState() {
    super.initState();
    _trackingService = DriverTrackingService();
    _bookingService = DriverBookingService();
    _apiClient = ApiClient();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, (_) {});
    final envKey = dotenv.isInitialized
        ? (dotenv.maybeGet('MAPS_API_KEY')?.trim() ?? '')
        : '';
    final apiKey = envKey.isNotEmpty
        ? envKey
        : const String.fromEnvironment('MAPS_API_KEY');
    _mapsService = GoogleMapsService(apiKey);

    _driverName = widget.driverName;
    _driverPhone = widget.driverPhone;
    _driverRating = widget.driverRating;
    _driverPhotoUrl = widget.driverPhotoUrl;
    _startOtp = widget.startOtp;
    _bookingCode = widget.bookingCode;
    _tripStatus = (widget.initialStatus ?? 'ACCEPTED').toUpperCase();

    _pickupCoords = (widget.pickupLat != null && widget.pickupLng != null)
        ? LatLng(widget.pickupLat!, widget.pickupLng!)
        : _fallbackPickup;
    if (widget.dropoffLat != null && widget.dropoffLng != null) {
      _dropoffCoords = LatLng(widget.dropoffLat!, widget.dropoffLng!);
    }

    if (widget.timeEstimate != null && widget.timeEstimate!.trim().isNotEmpty) {
      _etaText = widget.timeEstimate!.replaceAll('~', '').trim();
    } else if (!_hasRealBooking) {
      _etaText = '25 mins';
    }

    if (_hasRealBooking) {
      _syncActiveTripStore();
      _refreshMapOverlays();
      _refreshOsrmRoute(force: true);
      _startLiveTracking();
      _checkPaymentStatus();
    } else {
      _driverCurrentLocation = _driverInitialFallback;
      _refreshMapOverlays();
      _startSimulatedDriverMovement();
    }
  }

  @override
  void dispose() {
    _razorpay.clear();
    _driverMovementTimer?.cancel();
    _fallbackPollTimer?.cancel();
    _locationSub?.cancel();
    _statusSub?.cancel();
    _connectionSub?.cancel();
    _trackingService.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  void _syncActiveTripStore() {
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
        bookingCode: _bookingCode,
        startOtp: _startOtp,
        driverName: _driverName,
        driverPhone: _driverPhone,
        driverRating: _driverRating,
        driverPhotoUrl: _driverPhotoUrl,
        estimatedFare: widget.estimatedFare,
        pickupLat: _pickupCoords.latitude,
        pickupLng: _pickupCoords.longitude,
        dropoffLat: _dropoffCoords?.latitude,
        dropoffLng: _dropoffCoords?.longitude,
        status: _tripStatus,
      ),
    );
  }

  void _goHomeWithActiveTrip() {
    if (_hasRealBooking) {
      _syncActiveTripStore();
    }
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const ObparkHomeScreen()),
      (route) => false,
    );
  }

  Future<void> _startLiveTracking() async {
    _connectionSub = _trackingService.connectionStream.listen((connected) {
      if (!mounted) return;
      setState(() => _isSocketConnected = connected);
    });

    _locationSub = _trackingService.locationStream.listen((update) {
      if (!mounted) return;
      final newPos = LatLng(update.latitude, update.longitude);
      setState(() {
        _driverCurrentLocation = newPos;
        _driverHeading = update.heading;
      });
      _refreshMapOverlays();
      _refreshOsrmRoute();

      if (!_hasCenteredOnDriver) {
        _hasCenteredOnDriver = true;
        _fitBounds();
      }
    });

    _statusSub = _trackingService.statusStream.listen((event) {
      if (!mounted) return;
      _applyStatusTransition(event.status);
    });

    final token = await _apiClient.getAccessToken();
    if (!mounted) return;
    _trackingService.connectAndJoin(
      bookingId: widget.bookingId!,
      accessToken: token,
    );

    // Initial sync + fallback polling every 8s in case WebSocket disconnects
    await _pollBookingStatus();
    _fallbackPollTimer = Timer.periodic(const Duration(seconds: 8), (_) {
      _pollBookingStatus();
    });
  }

  Future<void> _pollBookingStatus() async {
    if (!_hasRealBooking || !mounted) return;
    try {
      final latest = await _bookingService.getBookingById(widget.bookingId!);
      if (!mounted) return;

      final previousStatus = _tripStatus;
      setState(() {
        _driverName = latest.crewName ?? _driverName;
        _driverPhone = latest.crewPhone ?? _driverPhone;
        _driverRating = latest.crewRating ?? _driverRating;
        _driverPhotoUrl = latest.crewPhotoUrl ?? _driverPhotoUrl;
        _startOtp = latest.startOtp ?? _startOtp;
        _bookingCode =
            latest.bookingCode.isNotEmpty ? latest.bookingCode : _bookingCode;
        if (latest.cancelReason != null &&
            latest.cancelReason!.trim().isNotEmpty) {
          _cancelReason = latest.cancelReason;
        }

        if (latest.pickupLat != null && latest.pickupLng != null) {
          _pickupCoords = LatLng(latest.pickupLat!, latest.pickupLng!);
        }
        if (latest.dropoffLat != null && latest.dropoffLng != null) {
          _dropoffCoords = LatLng(latest.dropoffLat!, latest.dropoffLng!);
        }
        if (_driverCurrentLocation == null &&
            latest.crewLat != null &&
            latest.crewLng != null) {
          _driverCurrentLocation = LatLng(latest.crewLat!, latest.crewLng!);
          _refreshMapOverlays();
          _refreshOsrmRoute();
          _fitBounds();
        }
      });

      if (latest.status != previousStatus) {
        _applyStatusTransition(latest.status);
      }
    } catch (_) {
      // Keep running seamlessly on transient polling errors
    }
  }

  void _applyStatusTransition(String nextStatus) {
    if (!mounted) return;
    final normalized = nextStatus.toUpperCase();
    if (_tripStatus == normalized) return;

    setState(() {
      _tripStatus = normalized;
      if (normalized == 'ARRIVED') {
        _etaText = 'Arrived';
      } else if (normalized == 'COMPLETED') {
        _etaText = 'Done';
      }
    });
    _syncActiveTripStore();

    String? bannerText;
    if (normalized == 'ARRIVED') {
      bannerText = _startOtp != null
          ? 'Your chauffeur has arrived! Share OTP $_startOtp'
          : 'Your chauffeur has arrived at pickup!';
    } else if (normalized == 'IN_PROGRESS') {
      bannerText = 'Trip started! Navigating toward drop-off.';
      _refreshOsrmRoute(force: true);
    } else if (normalized == 'COMPLETED') {
      bannerText = 'Trip completed! Thank you for riding with OBPARK.';
      _fallbackPollTimer?.cancel();
      if (_hasRealBooking && !_hasShownRatingSheet && !_hasSubmittedRating) {
        _hasShownRatingSheet = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => BookDriverTripCompletedScreen(
                driverPreference: widget.driverPreference,
                pickupLocation: widget.pickupLocation,
                dropoffLocation: widget.dropoffLocation,
                tripType: widget.tripType,
                bookingId: widget.bookingId,
                bookingCode: _bookingCode,
                driverName: _displayDriverName,
                estimatedFare: widget.estimatedFare,
              ),
            ),
          );
        });
      }
    } else if (normalized == 'CANCELLED' && !_hasHandledCancellation) {
      _hasHandledCancellation = true;
      _fallbackPollTimer?.cancel();
      _locationSub?.cancel();
      _statusSub?.cancel();
      showMechanicCancelledDialog(
        context,
        serviceTitle: '${widget.pickupLocation} → ${widget.dropoffLocation}',
        bookingCode: _bookingCode,
        mechanicName: _driverName,
        cancelReason: _cancelReason,
        title: 'Driver Cancelled Ride',
        fallbackCrewName: 'The driver',
        jobLabel: 'ride',
        detailLabel: 'Trip',
      );
      return;
    }

    if (bannerText != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(bannerText),
          backgroundColor: AppColors.darkBackground,
        ),
      );
    }
  }

  Future<void> _refreshOsrmRoute({bool force = false}) async {
    final now = DateTime.now();
    if (!force &&
        _lastRouteFetch != null &&
        now.difference(_lastRouteFetch!).inSeconds < 10) {
      return;
    }

    LatLng? origin;
    LatLng? destination;
    if (_tripStatus == 'IN_PROGRESS' && _dropoffCoords != null) {
      origin = _driverCurrentLocation ?? _pickupCoords;
      destination = _dropoffCoords;
    } else if (_driverCurrentLocation != null) {
      origin = _driverCurrentLocation;
      destination = _pickupCoords;
    } else if (_dropoffCoords != null) {
      origin = _pickupCoords;
      destination = _dropoffCoords;
    }

    if (origin == null || destination == null) return;
    _lastRouteFetch = now;

    final route = await _mapsService.getRoute(
      origin: origin,
      destination: destination,
    );
    if (!mounted || route == null || route.polylinePoints.isEmpty) return;

    setState(() {
      _activePolylinePoints = route.polylinePoints;
      if (_tripStatus != 'ARRIVED' && _tripStatus != 'COMPLETED') {
        _etaText = route.duration;
      }
    });
    _refreshMapOverlays();
  }

  void _refreshMapOverlays() {
    final markers = <Marker>{
      Marker(
        markerId: const MarkerId('pickup'),
        position: _pickupCoords,
        infoWindow: InfoWindow(
          title: 'Your Pickup',
          snippet: widget.pickupLocation,
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      ),
    };

    if (_dropoffCoords != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('dropoff'),
          position: _dropoffCoords!,
          infoWindow: InfoWindow(
            title: 'Drop-off',
            snippet: widget.dropoffLocation,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ),
      );
    }

    if (_driverCurrentLocation != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('driver'),
          position: _driverCurrentLocation!,
          rotation: _driverHeading,
          flat: true,
          anchor: const Offset(0.5, 0.5),
          infoWindow: InfoWindow(
            title: _displayDriverName,
            snippet: _statusSubtitle,
          ),
          icon:
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        ),
      );
    }

    List<LatLng> routePoints;
    if (_activePolylinePoints.isNotEmpty) {
      routePoints = _activePolylinePoints;
    } else if (_driverCurrentLocation != null) {
      routePoints = [_driverCurrentLocation!, _pickupCoords];
    } else if (_dropoffCoords != null) {
      routePoints = [_pickupCoords, _dropoffCoords!];
    } else {
      routePoints = [_pickupCoords];
    }

    setState(() {
      _markers = markers;
      _polylines = routePoints.length >= 2
          ? {
              Polyline(
                polylineId: const PolylineId('driver_route'),
                points: routePoints,
                color: primaryDark,
                width: 5,
                startCap: Cap.roundCap,
                endCap: Cap.roundCap,
                jointType: JointType.round,
              ),
            }
          : {};
    });
  }

  void _startSimulatedDriverMovement() {
    _driverMovementTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!mounted || _driverCurrentLocation == null) return;
      final newLat = _driverCurrentLocation!.latitude +
          (_pickupCoords.latitude - _driverCurrentLocation!.latitude) * 0.05;
      final newLng = _driverCurrentLocation!.longitude +
          (_pickupCoords.longitude - _driverCurrentLocation!.longitude) * 0.05;

      setState(() {
        _driverCurrentLocation = LatLng(newLat, newLng);
      });
      _refreshMapOverlays();
    });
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
        'description': 'Trip Fare (${_bookingCode ?? id})',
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

  void _fitBounds() {
    if (_mapController == null) return;
    final points = <LatLng>[
      _pickupCoords,
      if (_driverCurrentLocation != null) _driverCurrentLocation!,
      if (_dropoffCoords != null) _dropoffCoords!,
    ];

    if (points.length < 2) {
      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(_pickupCoords, 15),
      );
      return;
    }

    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;

    for (final p in points) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }

    final bounds = LatLngBounds(
      southwest: LatLng(minLat - 0.005, minLng - 0.005),
      northeast: LatLng(maxLat + 0.005, maxLng + 0.005),
    );

    _mapController?.animateCamera(CameraUpdate.newLatLngBounds(bounds, 55));
  }

  void _makePhoneCall() async {
    final phone = _displayDriverPhone;
    if (phone.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Phone number unavailable')),
        );
      }
      return;
    }
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Calling $_displayDriverName ($phone)...',
            ),
          ),
        );
      }
    }
  }

  void _openChat() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening live chat with driver $_displayDriverName...'),
        backgroundColor: AppColors.darkBackground,
      ),
    );
  }

  void _shareTrip() {
    final codePart =
        _bookingCode != null ? 'Booking $_bookingCode • ' : '';
    SharePlus.instance.share(
      ShareParams(
        text: '${codePart}Track my OBPARK driver trip with $_displayDriverName. '
            'ETA $_etaText. Pickup: ${widget.pickupLocation}, Drop-off: ${widget.dropoffLocation}',
      ),
    );
  }

  Future<void> _showRatingSheet() async {
    if (!_hasRealBooking || _isBottomSheetOpen || !mounted) return;
    _isBottomSheetOpen = true;
    try {
      Widget sheetBuilder(BuildContext _) => _RatingBottomSheet(
            driverName: _displayDriverName,
            bookingId: widget.bookingId!,
            bookingService: _bookingService,
          );
      final submitted = _rateBtnKey.currentContext != null
          ? await showAnchoredGlassMenu<bool>(
              context: context,
              anchorKey: _rateBtnKey,
              minWidth: 290,
              maxHeight: 360,
              builder: sheetBuilder,
            )
          : await showLiquidGlassBottomSheet<bool>(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.white,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              builder: sheetBuilder,
            );
      if (submitted == true && mounted) {
        setState(() => _hasSubmittedRating = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Thanks for rating your driver!'),
            backgroundColor: AppColors.darkBackground,
          ),
        );
      }
    } finally {
      _isBottomSheetOpen = false;
    }
  }

  Future<void> _showIncidentSheet() async {
    if (!_hasRealBooking || _isBottomSheetOpen || !mounted) return;
    _isBottomSheetOpen = true;
    try {
      Widget sheetBuilder(BuildContext _) => _IncidentBottomSheet(
            bookingId: widget.bookingId!,
            bookingService: _bookingService,
          );
      final submitted = _incidentBtnKey.currentContext != null
          ? await showAnchoredGlassMenu<bool>(
              context: context,
              anchorKey: _incidentBtnKey,
              minWidth: 300,
              maxHeight: 460,
              builder: sheetBuilder,
            )
          : await showLiquidGlassBottomSheet<bool>(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.white,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              builder: sheetBuilder,
            );
      if (submitted == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Incident report submitted. Our support team will review it.',
            ),
            backgroundColor: AppColors.darkBackground,
          ),
        );
      }
    } finally {
      _isBottomSheetOpen = false;
    }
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  children: [
                    CustomBackButton(
                      onPressed:
                          _hasRealBooking ? _goHomeWithActiveTrip : null,
                    ),
                  Expanded(
                    child: Column(
                      children: [
                        const Text(
                          'Track Your Driver',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 19,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _statusSubtitle,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 11,
                            color: AppColors.brandContrast,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _hasRealBooking
                      ? IconButton(
                          key: _incidentBtnKey,
                          onPressed: _showIncidentSheet,
                          tooltip: 'Report Issue',
                          icon: const Icon(
                            Icons.shield_outlined,
                            color: AppColors.brandContrast,
                          ),
                        )
                      : const SizedBox(width: 48), // Balance back button
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Seat belt buckle-in animation strip (plays once when the ride starts, then dismisses).
            AnimatedSize(
              duration: const Duration(milliseconds: 360),
              curve: Curves.easeOutCubic,
              child: (_tripStatus == 'IN_PROGRESS' &&
                      !SeatBeltRideHeader.hasPlayed(
                          'driver_start_${widget.bookingId ?? 'local'}'))
                  ? SeatBeltRideHeader(
                      onceKey: 'driver_start_${widget.bookingId ?? 'local'}',
                      title: 'Buckled in, ride started',
                      stripHeight: 74,
                      showMetaBar: true,
                      autoDismiss: true,
                      dismissDelay: const Duration(milliseconds: 1100),
                    )
                  : const SizedBox.shrink(),
            ),

            // Google Map View (Upper portion)
            Expanded(
              flex: 5,
              child: Stack(
                children: [
                  GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: _pickupCoords,
                      zoom: 14.5,
                    ),
                    markers: _markers,
                    polylines: _polylines,
                    myLocationEnabled: true,
                    myLocationButtonEnabled: false,
                    zoomControlsEnabled: false,
                    mapToolbarEnabled: false,
                    onMapCreated: (controller) {
                      _mapController = controller;
                      _fitBounds();
                    },
                  ),

                  // Floating ETA Badge
                  Positioned(
                    right: 20,
                    top: 140,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: borderColor, width: 1.2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _tripStatus == 'IN_PROGRESS'
                                ? 'Trip ETA'
                                : 'Arriving in',
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _etaText,
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: primaryDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Bottom Rounded Driver Details Sheet
            Expanded(
              flex: 3,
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
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Driver Profile & Action Row
                    Row(
                      children: [
                        // Avatar
                        DriverAvatar(
                          photoUrl: _driverPhotoUrl,
                          driverName: _displayDriverName,
                          size: 54,
                          backgroundColor: accentGreen,
                          borderColor: borderColor,
                          borderWidth: 1.5,
                        ),
                        const SizedBox(width: 14),

                        // Name, Rating, OTP/Code, Model
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _displayDriverName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: primaryDark,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  const Icon(Icons.star,
                                      color: Colors.amber, size: 14),
                                  const SizedBox(width: 4),
                                  Text(
                                    _displayDriverRating,
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                _startOtp != null
                                    ? 'Start OTP: $_startOtp${_bookingCode != null ? ' • $_bookingCode' : ''}'
                                    : (_bookingCode ?? widget.driverPreference.title),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: primaryDark,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _vehicleModelText,
                                style: const TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 10,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Call Action Button
                        InkWell(
                          onTap: _makePhoneCall,
                          borderRadius: BorderRadius.circular(24),
                          child: Container(
                            width: 42,
                            height: 42,
                            decoration: const BoxDecoration(
                              color: accentGreen,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.call,
                                color: primaryDark, size: 18),
                          ),
                        ),
                        const SizedBox(width: 10),

                        // Chat Action Button
                        InkWell(
                          onTap: _openChat,
                          borderRadius: BorderRadius.circular(24),
                          child: Container(
                            width: 42,
                            height: 42,
                            decoration: const BoxDecoration(
                              color: accentGreen,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.chat_bubble_outline,
                                color: primaryDark, size: 18),
                          ),
                        ),
                      ],
                    ),

                    if (_hasRealBooking && _tripStatus == 'IN_PROGRESS') ...[
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton.icon(
                          onPressed: (_isPaid || _isPaying)
                              ? null
                              : _startRazorpayCheckout,
                          icon: Icon(
                            _isPaid ? Icons.verified : Icons.payment_rounded,
                            color: _isPaid ? AppColors.success : primaryDark,
                            size: 18,
                          ),
                          label: Text(
                            _isPaid
                                ? 'Fare Paid${widget.estimatedFare != null && widget.estimatedFare! > 0 ? ' (₹${widget.estimatedFare!.toStringAsFixed(0)})' : ''}'
                                : (_isPaying
                                    ? 'Opening Razorpay...'
                                    : 'Pay Fare Online${widget.estimatedFare != null && widget.estimatedFare! > 0 ? ' (₹${widget.estimatedFare!.toStringAsFixed(0)})' : ''}'),
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                              color: _isPaid ? AppColors.success : primaryDark,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: _isPaid ? AppColors.success : primaryDark,
                              width: 1.3,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Share Trip Details / Rate Driver Row
                    Row(
                      children: [
                        if (_hasRealBooking &&
                            _tripStatus == 'COMPLETED' &&
                            !_hasSubmittedRating) ...[
                          Expanded(
                            child: SizedBox(
                              height: 50,
                              child: ElevatedButton(
                                key: _rateBtnKey,
                                onPressed: _showRatingSheet,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.brandPrimary,
                                  foregroundColor: AppColors.brandContrast,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: const Text(
                                  'Rate Driver',
                                  style: TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: SizedBox(
                            height: 50,
                            child: OutlinedButton(
                              onPressed: _shareTrip,
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                    color: borderColor, width: 1.2),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text(
                                'Share Trip Details',
                                style: TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: primaryDark,
                                ),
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
            ],
          ),
        ),
      ),
    );
  }
}

class _RatingBottomSheet extends StatefulWidget {
  final String driverName;
  final String bookingId;
  final DriverBookingService bookingService;

  const _RatingBottomSheet({
    required this.driverName,
    required this.bookingId,
    required this.bookingService,
  });

  @override
  State<_RatingBottomSheet> createState() => _RatingBottomSheetState();
}

class _RatingBottomSheetState extends State<_RatingBottomSheet> {
  static const Color primaryDark = AppColors.textPrimary;
  static const Color borderColor = AppColors.border;

  int _selectedStars = 5;
  bool _isSubmitting = false;
  late final TextEditingController _commentController;

  @override
  void initState() {
    super.initState();
    _commentController = TextEditingController();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _isSubmitting = true);
    try {
      await widget.bookingService.rateBooking(
        bookingId: widget.bookingId,
        ratingStars: _selectedStars,
        feedbackComment: _commentController.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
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
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rate ${widget.driverName}',
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: primaryDark,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'How was your trip? Your feedback helps us maintain great service.',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              final starValue = index + 1;
              final filled = starValue <= _selectedStars;
              return IconButton(
                onPressed: _isSubmitting
                    ? null
                    : () => setState(() => _selectedStars = starValue),
                icon: Icon(
                  filled ? Icons.star : Icons.star_border,
                  color: Colors.amber,
                  size: 36,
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
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: borderColor),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandPrimary,
                foregroundColor: AppColors.brandContrast,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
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
                      'Submit Rating',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IncidentBottomSheet extends StatefulWidget {
  final String bookingId;
  final DriverBookingService bookingService;

  const _IncidentBottomSheet({
    required this.bookingId,
    required this.bookingService,
  });

  @override
  State<_IncidentBottomSheet> createState() => _IncidentBottomSheetState();
}

class _IncidentBottomSheetState extends State<_IncidentBottomSheet> {
  static const Color primaryDark = AppColors.textPrimary;
  static const Color accentGreen = AppColors.secondarySurface;
  static const Color borderColor = AppColors.border;

  static const List<String> _quickShortcuts = [
    'Rash driving',
    'Unexpected detour',
    'Rude behaviour',
    'Extra charges requested',
    'Driver arrived late',
  ];

  IncidentType _selectedType = IncidentType.safetyConcern;
  String? _selectedShortcut;
  bool _isSubmitting = false;
  bool _isUploadingEvidence = false;
  String? _errorText;
  final List<String> _evidenceUrls = [];
  late final TextEditingController _descController;

  @override
  void initState() {
    super.initState();
    _descController = TextEditingController();
  }

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  Future<void> _attachEvidencePhoto() async {
    if (_isUploadingEvidence || _isSubmitting) return;
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _isUploadingEvidence = true;
      _errorText = null;
    });
    try {
      final publicUrl = await MediaUploadService().uploadGeneralMedia(File(picked.path));
      if (!mounted) return;
      setState(() {
        _evidenceUrls.add(publicUrl);
        _isUploadingEvidence = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isUploadingEvidence = false;
        _errorText = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _submit() async {
    final typed = _descController.text.trim();
    final effectiveDesc = typed.isNotEmpty
        ? typed
        : (_selectedShortcut ?? _selectedType.label);

    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });
    try {
      await widget.bookingService.fileIncident(
        bookingId: widget.bookingId,
        type: _selectedType,
        description: effectiveDesc,
        evidenceUrls: _evidenceUrls,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorText = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Report Safety or Trip Issue',
              style: TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: primaryDark,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Select an issue category and describe what happened.',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: IncidentType.values.map((type) {
                final isSelected = type == _selectedType;
                return ChoiceChip(
                  label: Text(type.label),
                  selected: isSelected,
                  selectedColor: accentGreen,
                  onSelected: _isSubmitting
                      ? null
                      : (_) => setState(() => _selectedType = type),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            const Text(
              'Quick shortcuts (optional)',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: primaryDark),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _quickShortcuts.map((s) {
                final selected = _selectedShortcut == s;
                return ChoiceChip(
                  label: Text(s, style: const TextStyle(fontSize: 11.5)),
                  selected: selected,
                  selectedColor: accentGreen,
                  onSelected: _isSubmitting
                      ? null
                      : (_) {
                          setState(() {
                            _selectedShortcut = selected ? null : s;
                            if (!selected && _descController.text.trim().isEmpty) {
                              _descController.text = s;
                            }
                          });
                        },
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descController,
              maxLines: 3,
              maxLength: 2000,
              enabled: !_isSubmitting,
              decoration: InputDecoration(
                hintText: 'Describe the issue (optional if shortcut selected)...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: borderColor),
                ),
              ),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 6),
              Text(
                _errorText!,
                style: TextStyle(fontSize: 12, color: Colors.red.shade700),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: (_isUploadingEvidence || _isSubmitting)
                      ? null
                      : _attachEvidencePhoto,
                  icon: _isUploadingEvidence
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.add_a_photo_outlined, size: 16),
                  label: Text(
                    _isUploadingEvidence
                        ? 'Uploading...'
                        : (_evidenceUrls.isEmpty
                            ? 'Attach Evidence Photo (Optional)'
                            : 'Attached (${_evidenceUrls.length}) • Add More'),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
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
                        'Submit Incident Report',
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontWeight: FontWeight.bold,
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
