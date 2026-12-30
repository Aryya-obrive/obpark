// lib/Screens/navigation/ActiveNavigationScreen.dart
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:ob_park/widgets/liquid_glass_bottom_sheet.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../services/google_maps_service.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class ActiveNavigationScreen extends StatefulWidget {
  final NearbyPlace destination;
  final RouteInfo routeInfo;
  final LatLng startLocation;

  const ActiveNavigationScreen({
    super.key,
    required this.destination,
    required this.routeInfo,
    required this.startLocation,
  });

  @override
  State<ActiveNavigationScreen> createState() => _ActiveNavigationScreenState();
}

class _ActiveNavigationScreenState extends State<ActiveNavigationScreen>
    with SingleTickerProviderStateMixin {
  GoogleMapController? _mapController;
  StreamSubscription<Position>? _positionStream;

  LatLng? _currentLatLng;
  double _currentHeading = 0.0;
  double _currentSpeed = 0.0; // m/s

  int _currentStepIndex = 0;
  int _remainingDistanceMeters = 0;
  int _remainingDurationSeconds = 0;
  double _distanceToNextStepMeters = 0.0;

  bool _isFollowingUser = true;
  bool _isVoiceMuted = false;
  bool _hasArrived = false;
  bool _is3DView = true;

  late final FlutterTts _tts;
  String? _lastSpokenInstruction;

  final Set<Polyline> _polylines = {};
  final Set<Marker> _markers = {};

  late RouteInfo _routeInfo;

  @override
  void initState() {
    super.initState();
    _routeInfo = widget.routeInfo;
    _currentLatLng = widget.startLocation;
    _remainingDistanceMeters = _routeInfo.distanceMeters;
    _remainingDurationSeconds = _routeInfo.durationSeconds;
    if (_routeInfo.steps.isNotEmpty) {
      _distanceToNextStepMeters = _routeInfo.steps.first.distanceMeters.toDouble();
    }

    _initTts();
    _buildInitialRoute();
    _startLocationTracking();
    if (_routeInfo.steps.isEmpty || _routeInfo.polylinePoints.length <= 2) {
      _upgradeRouteWithSteps();
    }
  }

  Future<void> _upgradeRouteWithSteps() async {
    try {
      final envKey = dotenv.isInitialized
          ? (dotenv.maybeGet('MAPS_API_KEY')?.trim() ?? '')
          : '';
      final apiKey = envKey.isNotEmpty
          ? envKey
          : const String.fromEnvironment('MAPS_API_KEY');
      if (apiKey.trim().isEmpty) return;

      final upgraded = await GoogleMapsService(apiKey).getRoute(
        origin: _currentLatLng ?? widget.startLocation,
        destination: widget.destination.location,
        includeSteps: true,
      );
      if (!mounted || upgraded == null) return;
      setState(() {
        _routeInfo = upgraded;
        _currentStepIndex = 0;
        _remainingDistanceMeters = upgraded.distanceMeters;
        _remainingDurationSeconds = upgraded.durationSeconds;
        if (upgraded.steps.isNotEmpty) {
          _distanceToNextStepMeters =
              upgraded.steps.first.distanceMeters.toDouble();
        }
        _buildInitialRoute();
      });
      if (!_isVoiceMuted && upgraded.steps.isNotEmpty) {
        _speakStep(
          upgraded.steps.first,
          prefix: 'Head towards ${widget.destination.name}. ',
        );
      }
    } catch (e) {
      debugPrint('Route upgrade error: $e');
    }
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    _mapController?.dispose();
    _tts.stop();
    super.dispose();
  }

  // ─── TTS / Voice Guidance ──────────────────────────────────────────────────

  Future<void> _initTts() async {
    _tts = FlutterTts();
    try {
      // 1. Android only: switch to Google TTS engine for best English voice
      if (defaultTargetPlatform == TargetPlatform.android) {
        try {
          await _tts.setEngine('com.google.android.tts');
        } catch (_) {}
      }

      // 2. Set language explicitly to English
      await _tts.setLanguage('en-US');

      // 3. Scan available voices to pick a high quality English voice
      try {
        final voices = await _tts.getVoices;
        if (voices is List && voices.isNotEmpty) {
          for (final v in voices) {
            if (v is Map) {
              final locale = (v['locale'] as String? ?? '').toLowerCase();
              final name = (v['name'] as String? ?? '').toLowerCase();
              if (locale.contains('en-us') ||
                  locale.contains('en_us') ||
                  locale.contains('en-gb') ||
                  name.contains('en-us') ||
                  locale.startsWith('en')) {
                await _tts.setVoice({
                  'name': v['name'].toString(),
                  'locale': v['locale'].toString(),
                });
                break;
              }
            }
          }
        }
      } catch (_) {}

      await _tts.setSpeechRate(0.48);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      try {
        await _tts.awaitSpeakCompletion(true);
      } catch (_) {}
    } catch (e) {
      debugPrint('TTS init error: $e');
    }

    // Initial voice prompt
    if (_routeInfo.steps.isNotEmpty) {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted && !_isVoiceMuted && _routeInfo.steps.isNotEmpty) {
          _speakStep(_routeInfo.steps.first, prefix: 'Head towards ${widget.destination.name}. ');
        }
      });
    }
  }

  Future<void> _speakStep(NavigationStep step, {String prefix = ''}) async {
    if (_isVoiceMuted) return;
    final cleanInstruction = _prepareForSpeech(step.instruction);
    final message = '$prefix$cleanInstruction';
    if (_lastSpokenInstruction == message) return;
    _lastSpokenInstruction = message;
    try {
      await _tts.stop();
      await _tts.speak(message);
    } catch (e) {
      debugPrint('TTS speak error: $e');
    }
  }

  String _prepareForSpeech(String text) {
    return text
        .replaceAll(RegExp(r'\bRd\b', caseSensitive: false), 'Road')
        .replaceAll(RegExp(r'\bSt\b', caseSensitive: false), 'Street')
        .replaceAll(RegExp(r'\bAve\b', caseSensitive: false), 'Avenue')
        .replaceAll(RegExp(r'\bBlvd\b', caseSensitive: false), 'Boulevard')
        .replaceAll(RegExp(r'\bHwy\b', caseSensitive: false), 'Highway')
        .replaceAll(RegExp(r'\bDr\b', caseSensitive: false), 'Drive')
        .replaceAll(RegExp(r'\bLn\b', caseSensitive: false), 'Lane')
        .replaceAll(RegExp(r'\bExt\b', caseSensitive: false), 'Extension')
        .replaceAll(RegExp(r'\bkm\b', caseSensitive: false), 'kilometers')
        .replaceAll(RegExp(r'\bm\b', caseSensitive: false), 'meters')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  // ─── Route & Markers Setup ─────────────────────────────────────────────────

  void _buildInitialRoute() {
    _polylines.clear();
    _markers.clear();

    // Outer glow casing
    _polylines.add(
      Polyline(
        polylineId: const PolylineId('route_casing'),
        points: _routeInfo.polylinePoints,
        color: AppColors.brandPrimary,
        width: 10,
        zIndex: 1,
      ),
    );

    // Inner bright active route line
    _polylines.add(
      Polyline(
        polylineId: const PolylineId('route_inner'),
        points: _routeInfo.polylinePoints,
        color: AppColors.success,
        width: 6,
        zIndex: 2,
      ),
    );

    // Destination Marker
    _markers.add(
      Marker(
        markerId: const MarkerId('destination'),
        position: widget.destination.location,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: InfoWindow(
          title: widget.destination.name,
          snippet: widget.destination.address,
        ),
        zIndexInt: 3,
      ),
    );

    // Vehicle Marker
    _updateVehicleMarker(widget.startLocation, 0.0);
  }

  void _updateVehicleMarker(LatLng position, double heading) {
    _markers.removeWhere((m) => m.markerId.value == 'vehicle');
    _markers.add(
      Marker(
        markerId: const MarkerId('vehicle'),
        position: position,
        rotation: heading,
        flat: true,
        anchor: const Offset(0.5, 0.5),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        zIndexInt: 10,
      ),
    );
  }

  // ─── Real-Time GPS Tracking & Progress ─────────────────────────────────────

  void _startLocationTracking() {
    const settings = LocationSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      distanceFilter: 3,
    );

    _positionStream = Geolocator.getPositionStream(locationSettings: settings).listen(
      (Position position) {
        if (!mounted || _hasArrived) return;

        final newLatLng = LatLng(position.latitude, position.longitude);
        final heading = position.heading > 0 ? position.heading : _currentHeading;

        setState(() {
          _currentLatLng = newLatLng;
          _currentHeading = heading;
          _currentSpeed = position.speed;
        });

        _updateVehicleMarker(newLatLng, heading);
        _updateNavigationProgress(newLatLng);

        if (_isFollowingUser && _mapController != null) {
          _animateCameraToDrivingView(newLatLng, heading);
        }
      },
      onError: (err) {
        debugPrint('GPS stream error: $err');
      },
    );
  }

  void _updateNavigationProgress(LatLng userLoc) {
    // Check arrival to destination
    final distToDest = Geolocator.distanceBetween(
      userLoc.latitude,
      userLoc.longitude,
      widget.destination.location.latitude,
      widget.destination.location.longitude,
    );

    if (distToDest <= 30.0 && !_hasArrived) {
      setState(() {
        _hasArrived = true;
        _remainingDistanceMeters = 0;
        _remainingDurationSeconds = 0;
      });
      _tts.speak('You have arrived at your destination: ${widget.destination.name}');
      _showArrivalDialog();
      return;
    }

    if (_routeInfo.steps.isEmpty) {
      final speed = _currentSpeed > 2.0 ? _currentSpeed : 8.33;
      setState(() {
        _remainingDistanceMeters = distToDest.round();
        _remainingDurationSeconds = (distToDest / speed).round();
      });
      return;
    }

    final currentStep = _routeInfo.steps[_currentStepIndex];

    // Distance to current step's end
    final distToStepEnd = Geolocator.distanceBetween(
      userLoc.latitude,
      userLoc.longitude,
      currentStep.endLocation.latitude,
      currentStep.endLocation.longitude,
    );

    setState(() {
      _distanceToNextStepMeters = distToStepEnd;
    });

    // Advance to next step if user is close enough (<= 25 meters)
    if (distToStepEnd <= 25.0 && _currentStepIndex < _routeInfo.steps.length - 1) {
      setState(() {
        _currentStepIndex++;
      });
      final nextStep = _routeInfo.steps[_currentStepIndex];
      _speakStep(nextStep);
    } else if (distToStepEnd <= 100.0 && distToStepEnd >= 70.0) {
      // Prompt upcoming turn when 100m away
      _speakStep(currentStep, prefix: 'In 100 meters, ');
    }

    // Recalculate remaining distance along remaining steps
    int remainingDist = distToStepEnd.round();
    for (int i = _currentStepIndex + 1; i < _routeInfo.steps.length; i++) {
      remainingDist += _routeInfo.steps[i].distanceMeters;
    }

    // Estimate remaining duration based on average driving speed
    final speed = _currentSpeed > 2.0 ? _currentSpeed : 8.33; // Default 30 km/h in m/s
    final remainingSeconds = (remainingDist / speed).round();

    setState(() {
      _remainingDistanceMeters = remainingDist;
      _remainingDurationSeconds = remainingSeconds;
    });
  }

  void _animateCameraToDrivingView(LatLng target, double heading) {
    if (_is3DView) {
      _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: target,
            zoom: 18.5,
            tilt: 50.0,
            bearing: heading,
          ),
        ),
      );
    } else {
      _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: target,
            zoom: 17.0,
            tilt: 0.0,
            bearing: heading,
          ),
        ),
      );
    }
  }

  void _showEntireRouteOverview() {
    setState(() {
      _isFollowingUser = false;
    });
    final points = _routeInfo.polylinePoints;
    if (points.isEmpty) return;

    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;

    for (final p in points) {
      minLat = math.min(minLat, p.latitude);
      maxLat = math.max(maxLat, p.latitude);
      minLng = math.min(minLng, p.longitude);
      maxLng = math.max(maxLng, p.longitude);
    }

    _mapController?.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat, minLng),
          northeast: LatLng(maxLat, maxLng),
        ),
        80.0,
      ),
    );
  }

  void _reCenterCamera() {
    setState(() {
      _isFollowingUser = true;
    });
    if (_currentLatLng != null) {
      _animateCameraToDrivingView(_currentLatLng!, _currentHeading);
    }
  }

  // ─── Formatters ────────────────────────────────────────────────────────────

  String _formatDistance(int meters) {
    if (meters < 1000) return '$meters m';
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }

  String _formatDuration(int seconds) {
    if (seconds < 60) return '< 1 min';
    final mins = seconds ~/ 60;
    if (mins < 60) return '$mins min';
    final hrs = mins ~/ 60;
    final rem = mins % 60;
    return rem == 0 ? '$hrs hr' : '$hrs hr $rem min';
  }

  String _getArrivalTime(int seconds) {
    final now = DateTime.now().add(Duration(seconds: seconds));
    final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final min = now.minute.toString().padLeft(2, '0');
    final period = now.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$min $period';
  }

  IconData _getManeuverIcon(String maneuver) {
    switch (maneuver) {
      case 'TURN_LEFT':
      case 'TURN_SHARP_LEFT':
        return Icons.turn_left_rounded;
      case 'TURN_SLIGHT_LEFT':
      case 'KEEP_LEFT':
        return Icons.turn_slight_left_rounded;
      case 'TURN_RIGHT':
      case 'TURN_SHARP_RIGHT':
        return Icons.turn_right_rounded;
      case 'TURN_SLIGHT_RIGHT':
      case 'KEEP_RIGHT':
        return Icons.turn_slight_right_rounded;
      case 'UTURN_LEFT':
      case 'UTURN_RIGHT':
      case 'UTURN':
        return Icons.u_turn_left_rounded;
      case 'ROUNDABOUT_LEFT':
      case 'ROUNDABOUT_RIGHT':
      case 'ROUNDABOUT':
        return Icons.roundabout_right_rounded;
      case 'RAMP_LEFT':
      case 'RAMP_RIGHT':
      case 'RAMP':
      case 'FORK_LEFT':
      case 'FORK_RIGHT':
        return Icons.fork_right_rounded;
      case 'MERGE':
        return Icons.merge_type_rounded;
      case 'STRAIGHT':
      default:
        return Icons.straight_rounded;
    }
  }

  // ─── Arrival Modal ─────────────────────────────────────────────────────────

  void _showArrivalDialog() {
    showLiquidGlassBottomSheet<void>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor: Colors.white,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.brandPrimary,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.brandPrimary.withValues(alpha: 0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.check_rounded, color: AppColors.brandContrast, size: 36),
              ),
              const SizedBox(height: 16),
              const Text(
                'You Have Arrived!',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.destination.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.destination.address,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Dismiss bottom sheet
                    Navigator.of(context).pop(); // Return to Navigation screen
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Done',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandContrast,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ─── Build UI ──────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final currentStep = _routeInfo.steps.isNotEmpty &&
            _currentStepIndex < _routeInfo.steps.length
        ? _routeInfo.steps[_currentStepIndex]
        : null;

    return Scaffold(
      body: Stack(
        children: [
          // 1. Google Map View
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: widget.startLocation,
              zoom: 18.5,
              tilt: 50.0,
              bearing: 0.0,
            ),
            mapType: MapType.normal,
            myLocationEnabled: false, // Using our vehicle marker
            myLocationButtonEnabled: false,
            compassEnabled: false,
            mapToolbarEnabled: false,
            zoomControlsEnabled: false,
            trafficEnabled: true,
            buildingsEnabled: true,
            polylines: _polylines,
            markers: _markers,
            onMapCreated: (controller) {
              _mapController = controller;
              if (_currentLatLng != null) {
                _animateCameraToDrivingView(_currentLatLng!, _currentHeading);
              }
            },
            onCameraMoveStarted: () {
              // If user manually drags the map, stop auto-centering
              if (_isFollowingUser) {
                setState(() => _isFollowingUser = false);
              }
            },
          ),

          // 2. Top Turn-by-Turn Maneuver HUD Banner
          SafeArea(
        bottom: false,
        child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
              child: Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryBannerGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.textPrimary.withValues(alpha: 0.16),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Big Maneuver Icon
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.brandContrast.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.success.withValues(alpha: 0.5),
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        currentStep != null
                            ? _getManeuverIcon(currentStep.maneuver)
                            : Icons.straight_rounded,
                        color: AppColors.success,
                        size: 36,
                      ),
                    ),
                    const SizedBox(width: 14),

                    // Distance & Instruction Text
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            currentStep != null
                                ? _formatDistance(_distanceToNextStepMeters.round())
                                : (_remainingDistanceMeters > 0
                                    ? _formatDistance(_remainingDistanceMeters)
                                    : 'On Route'),
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppColors.brandContrast,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            currentStep?.instruction ??
                                'Head towards ${widget.destination.name}',
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.brandContrast,
                              height: 1.2,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                    // Quick Voice Mute / Unmute
                    IconButton(
                      icon: Icon(
                        _isVoiceMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                        color: _isVoiceMuted
                            ? AppColors.brandContrast.withValues(alpha: 0.45)
                            : AppColors.success,
                        size: 24,
                      ),
                      onPressed: () {
                        setState(() {
                          _isVoiceMuted = !_isVoiceMuted;
                        });
                        if (!_isVoiceMuted && currentStep != null) {
                          _speakStep(currentStep);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 3. Floating Quick Action Controls (Re-Center & 2D/3D Toggle)
          Positioned(
            right: 16,
            bottom: 180,
            child: Column(
              children: [
                // 2D / 3D Mode Toggle
                FloatingActionButton.small(
                  heroTag: 'toggle_3d',
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.brandContrast,
                  elevation: 4,
                  onPressed: () {
                    setState(() {
                      _is3DView = !_is3DView;
                    });
                    if (_currentLatLng != null) {
                      _animateCameraToDrivingView(_currentLatLng!, _currentHeading);
                    }
                  },
                  child: Text(
                    _is3DView ? '3D' : '2D',
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Route Overview Button
                FloatingActionButton.small(
                  heroTag: 'route_overview',
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.brandContrast,
                  elevation: 4,
                  onPressed: _showEntireRouteOverview,
                  child: const Icon(Icons.alt_route_rounded, size: 20),
                ),
                const SizedBox(height: 10),

                // Re-center Floating Button (highlighted when user panned away)
                if (!_isFollowingUser)
                  FloatingActionButton.extended(
                    heroTag: 'recenter',
                    backgroundColor: AppColors.brandPrimary,
                    foregroundColor: AppColors.brandContrast,
                    elevation: 6,
                    icon: const Icon(Icons.my_location_rounded, color: AppColors.success, size: 18),
                    label: const Text(
                      'Re-center',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: _reCenterCamera,
                  ),
              ],
            ),
          ),

          // 4. Bottom Trip Stats HUD & End Navigation Bar (Floating Liquid Glass)
          Positioned(
            left: 12,
            right: 12,
            bottom: MediaQuery.of(context).padding.bottom + 10,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                  decoration: AppColors.liquidGlassDecoration(
                    borderRadius: 16,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Destination header
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.secondarySurfaceBadge,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.location_on_rounded,
                              color: AppColors.brandContrast,
                              size: 18,
                            ),
                          ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            widget.destination.name,
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // ETA Stats Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Remaining Duration
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _formatDuration(_remainingDurationSeconds),
                              style: const TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: AppColors.success,
                              ),
                            ),
                            const Text(
                              'Remaining Time',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 11,
                                color: Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),

                        // Distance
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              _formatDistance(_remainingDistanceMeters),
                              style: const TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: Colors.black87,
                              ),
                            ),
                            const Text(
                              'Distance',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 11,
                                color: Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),

                        // Estimated Arrival Time
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              _getArrivalTime(_remainingDurationSeconds),
                              style: const TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: Colors.black87,
                              ),
                            ),
                            const Text(
                              'Arrival Time',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 11,
                                color: Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // End Navigation Button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          _tts.stop();
                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade50,
                          foregroundColor: Colors.red.shade700,
                          elevation: 0,
                            shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(color: Colors.red.shade200),
                          ),
                        ),
                        icon: const Icon(Icons.close_rounded, size: 20),
                        label: const Text(
                          'End Navigation',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
