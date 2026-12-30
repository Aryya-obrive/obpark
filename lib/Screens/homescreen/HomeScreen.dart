import 'dart:async';
import 'dart:ui';
import 'parking/NearbyParkingScreen.dart';
import 'pucc/PuccScreen.dart';
import 'challan/ChallanScreen.dart' as challan;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../providers/user_provider.dart';

import 'notifications/NotificationScreen.dart';
import '../qr/QrScannerScreen.dart';
import '../profile/ProfileScreen.dart';
import 'fastag/FastagScreen.dart';
import 'insurance/InsuranceScreen.dart';
import '../stores/StoreScreen.dart';
import '../../providers/store_provider.dart';
import 'vehicle_details/VehicleOwnerEntryScreen.dart';
import 'ev_station/EvStationFinderScreen.dart';
import 'book_mechanic/BookMechanicScreen.dart';
import 'book_mechanic/BookMechanicAssignedScreen.dart';
import 'book_mechanic/BookMechanicServiceInProgressScreen.dart';
import 'book_driver/BookDriverTripTypeScreen.dart';
import 'book_driver/BookDriverFindingScreen.dart';
import 'book_driver/BookDriverPreferenceScreen.dart';
import 'book_driver/BookDriverTrackDriverScreen.dart';
import '../../data/services/active_driver_trip_store.dart';
import '../../data/services/driver_booking_service.dart';
import '../bookings/MyBookingsScreen.dart';
import '../navigation/NavigationScreen.dart';
import '../../services/store_location_mismatch_service.dart';
import '../../services/deep_link_service.dart';
import '../../services/notification_service.dart';
import '../../services/notification_socket_service.dart';
import '../../data/services/api_client.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/ActiveDriverTripBanner.dart';
import '../../widgets/seat_belt_loader.dart';
import '../../widgets/mechanic_torque_loader.dart';
import '../../widgets/obpark_loader.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/liquid_glass_bottom_sheet.dart';
import 'package:ob_park/widgets/pressable.dart';

class ObparkHomeScreen extends ConsumerStatefulWidget {
  const ObparkHomeScreen({super.key});

  @override
  ConsumerState<ObparkHomeScreen> createState() => _ObparkHomeScreenState();
}

class _ObparkHomeScreenState extends ConsumerState<ObparkHomeScreen> {
  static bool _hasCheckedActiveTripOnLaunch = false;
  int _selectedIndex = 0;
  bool _isServicesExpanded = false;
  final List<bool> _loadedScreens = [true, false, false, false, false];
  final GlobalKey<StoreScreenState> _storeScreenKey = GlobalKey<StoreScreenState>();
  late ScrollController _scrollController;
  final ValueNotifier<double> _scrollOffsetNotifier = ValueNotifier<double>(0.0);
  StreamSubscription<void>? _notifHistorySub;
  StreamSubscription<Map<String, dynamic>>? _notifAlertSub;

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _searchQuery = '';
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;

  List<({String title, String subtitle, IconData icon, List<String> keywords, VoidCallback onTap})>
      get _searchCatalog => [
        (
          title: 'Pre-Book / Nearby Parking',
          subtitle: 'Find & book parking spots near you',
          icon: Icons.local_parking_rounded,
          keywords: ['parking', 'park', 'spot', 'mall', 'prebook', 'pre-book', 'nearby', 'obpark'],
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NearbyParkingScreen())),
        ),
        (
          title: 'Book Driver',
          subtitle: 'Hire a verified driver now or schedule later',
          icon: Icons.directions_car_outlined,
          keywords: ['driver', 'chauffeur', 'ride', 'cab', 'book driver'],
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BookDriverTripTypeScreen())),
        ),
        (
          title: 'Book Mechanic',
          subtitle: 'Doorstep or roadside car repair service',
          icon: Icons.build_circle_outlined,
          keywords: ['mechanic', 'repair', 'breakdown', 'service', 'garage', 'puncture', 'battery', 'ac'],
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BookMechanicScreen())),
        ),
        (
          title: 'E-Challan',
          subtitle: 'Check & pay pending traffic challans',
          icon: Icons.receipt_long_outlined,
          keywords: ['challan', 'e-challan', 'echallan', 'fine', 'traffic', 'ticket'],
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const challan.ChallanScreen())),
        ),
        (
          title: 'Check PUC',
          subtitle: 'Verify vehicle pollution certificate status',
          icon: Icons.eco_outlined,
          keywords: ['puc', 'pucc', 'pollution', 'certificate', 'emission'],
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PuccScreen())),
        ),
        (
          title: 'FASTag',
          subtitle: 'Verify FASTag & check wallet balance',
          icon: Icons.toll_outlined,
          keywords: ['fastag', 'toll', 'tag', 'balance', 'recharge'],
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FastagScreen())),
        ),
        (
          title: 'Vehicle Details',
          subtitle: 'Check RC owner, insurance & fitness info',
          icon: Icons.assignment_outlined,
          keywords: ['vehicle', 'rc', 'details', 'car details', 'registration'],
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VehicleOwnerEntryScreen())),
        ),
        (
          title: 'OBpark Store',
          subtitle: 'Car accessories & essentials',
          icon: Icons.storefront_outlined,
          keywords: ['store', 'shop', 'accessories', 'products', 'buy'],
          onTap: () => _setSelectedIndex(3),
        ),
        (
          title: 'EV Charging Station',
          subtitle: 'Locate nearby EV chargers',
          icon: Icons.ev_station_outlined,
          keywords: ['ev', 'charging', 'electric', 'station', 'charger'],
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EvStationFinderScreen())),
        ),
        (
          title: 'Car Insurance',
          subtitle: 'View or renew motor insurance',
          icon: Icons.verified_user_outlined,
          keywords: ['insurance', 'policy', 'claim', 'renew'],
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InsuranceScreen())),
        ),
        (
          title: 'My Bookings',
          subtitle: 'Current, upcoming & past bookings',
          icon: Icons.event_note_outlined,
          keywords: ['booking', 'bookings', 'my booking', 'schedule', 'scheduled'],
          onTap: () => _setSelectedIndex(4),
        ),
      ];

  List<({String title, String subtitle, IconData icon, List<String> keywords, VoidCallback onTap})>
      _matchingServices(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    final tokens = q.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();
    return _searchCatalog.where((item) {
      final haystack = '${item.title} ${item.subtitle} ${item.keywords.join(' ')}'.toLowerCase();
      return tokens.every(haystack.contains);
    }).toList();
  }

  void _clearSearch() {
    _searchController.clear();
    _searchFocusNode.unfocus();
    setState(() => _searchQuery = '');
  }

  Future<void> _toggleVoiceSearch() async {
    if (_isListening) {
      await _speech.stop();
      if (mounted) setState(() => _isListening = false);
      return;
    }

    var status = await Permission.microphone.status;
    if (status.isDenied) {
      status = await Permission.microphone.request();
    }
    if (status.isPermanentlyDenied) {
      openAppSettings();
      return;
    }
    if (!status.isGranted) return;

    final available = await _speech.initialize(
      onStatus: (s) {
        if ((s == 'done' || s == 'notListening') && mounted) {
          setState(() => _isListening = false);
        }
      },
      onError: (_) {
        if (mounted) setState(() => _isListening = false);
      },
    );

    if (!available) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Speech recognition is not available on this device.')),
        );
      }
      return;
    }

    if (mounted) setState(() => _isListening = true);
    await _speech.listen(
      listenOptions: stt.SpeechListenOptions(listenMode: stt.ListenMode.search),
      onResult: (result) {
        if (!mounted) return;
        final words = result.recognizedWords;
        setState(() {
          _searchController.text = words;
          _searchController.selection = TextSelection.fromPosition(
            TextPosition(offset: words.length),
          );
          _searchQuery = words;
        });
        if (result.finalResult) {
          setState(() => _isListening = false);
        }
      },
    );
  }

  Widget _buildSearchResultsOverlay(double shrinkPercent) {
    final topOffset = MediaQuery.of(context).padding.top + (128.0 - (48.0 * shrinkPercent)).clamp(76.0, 128.0);
    final matches = _matchingServices(_searchQuery);
    return Positioned(
      top: topOffset,
      left: 16,
      right: 16,
      child: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(14),
        color: Colors.white,
        child: Container(
          constraints: const BoxConstraints(maxHeight: 320),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: _isListening && _searchQuery.trim().isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.mic, color: Colors.red, size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Listening... try "Book driver", "PUC", or "Parking"',
                          style: TextStyle(fontSize: 13, color: AppColors.textPrimary),
                        ),
                      ),
                    ],
                  ),
                )
              : matches.isEmpty
                  ? ListTile(
                      leading: const Icon(Icons.local_parking_rounded, color: AppColors.brandContrast),
                      title: Text(
                        'Search parking near "${_searchQuery.trim()}"',
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      subtitle: const Text(
                        'No matching service found — tap to search parking spots',
                        style: TextStyle(fontSize: 11.5),
                      ),
                      onTap: () {
                        _clearSearch();
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const NearbyParkingScreen()),
                        );
                      },
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      itemCount: matches.length,
                      separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.border),
                      itemBuilder: (context, index) {
                        final item = matches[index];
                        return ListTile(
                          dense: true,
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.secondarySurface,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(item.icon, color: AppColors.brandContrast, size: 20),
                          ),
                          title: Text(
                            item.title,
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          subtitle: Text(
                            item.subtitle,
                            style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                          ),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 13, color: Colors.grey),
                          onTap: () {
                            _clearSearch();
                            item.onTap();
                          },
                        );
                      },
                    ),
        ),
      ),
    );
  }

  static const List<String> _heroBanners = [
    'assets/images/hero_banners/hero_1.jpg',
    'assets/images/hero_banners/hero_2.jpg',
    'assets/images/hero_banners/hero_3.jpg',
    'assets/images/hero_banners/hero_4.jpg',
  ];
  static const int _infinitePageOffset = 4000;
  late PageController _pageController;
  late PageController _tabPageController;
  late Timer _timer;
  int _currentPage = _infinitePageOffset;

  void _onBannerTap(int bannerIndex) {
    switch (bannerIndex) {
      case 0:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const BookDriverTripTypeScreen(),
          ),
        );
        break;
      case 1:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const BookMechanicScreen(),
          ),
        );
        break;
      case 2:
        _setSelectedIndex(3);
        break;
      case 3:
        final uri = Uri.parse('https://obrive.com');
        launchUrl(uri, mode: LaunchMode.externalApplication);
        break;
    }
  }

  int _tabIndexToPage(int index) {
    switch (index) {
      case 0:
        return 0;
      case 1:
        return 1;
      case 3:
        return 2;
      case 4:
        return 3;
      default:
        return 0;
    }
  }

  int _pageToTabIndex(int page) {
    switch (page) {
      case 0:
        return 0;
      case 1:
        return 1;
      case 2:
        return 3;
      case 3:
        return 4;
      default:
        return 0;
    }
  }

  void _setSelectedIndex(int index, {bool fromPageView = false}) {
    final prevIndex = _selectedIndex;
    setState(() {
      _selectedIndex = index;
      _loadedScreens[index] = true;
    });
    if (!fromPageView && _tabPageController.hasClients) {
      final targetPage = _tabIndexToPage(index);
      if (index == 1 || prevIndex == 1) {
        _tabPageController.jumpToPage(targetPage);
      } else {
        _tabPageController.animateToPage(
          targetPage,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      }
    }
    if (index == 3) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _storeScreenKey.currentState?.refreshStore();
        StoreLocationMismatchService.checkLocationMismatch(context, ref);
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _tabPageController = PageController(initialPage: 0);
    _pageController = PageController(
      initialPage: _currentPage,
      viewportFraction: 0.96,
    );
    _timer = Timer.periodic(const Duration(seconds: 4), (Timer timer) {
      if (_pageController.hasClients) {
        _currentPage++;
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
    _scrollController = ScrollController();
    _scrollController.addListener(() {
      if (mounted) {
        _scrollOffsetNotifier.value = _scrollController.offset;
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.microtask(() async {
        await ref.read(userProvider.notifier).fetchProfile();
        if (!mounted) return;
        final prefs = await SharedPreferences.getInstance();
        final resolvedUserId = ref.read(userProvider).id.trim().isNotEmpty
            ? ref.read(userProvider).id.trim()
            : (prefs.getString('userId') ?? '');
        final accessToken = await ApiClient().getAccessToken();
        if (resolvedUserId.isNotEmpty) {
          NotificationSocketService.instance.connect(
            userId: resolvedUserId,
            accessToken: accessToken,
          );
        }
      });
      // Pre-fetch store data in background to eliminate Store tab load delay
      ref.read(categoriesProvider);
      ref.read(featuredProductsProvider);
      // Pre-warm Navigation tab after first frame so switching Home <-> Navigate is instant
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted && !_loadedScreens[1]) {
          setState(() => _loadedScreens[1] = true);
        }
      });
      ref.read(productsProvider(const ProductFilter(limit: 100)));
      _restoreActiveDriverTripOnLaunch();
      DeepLinkService.instance.onHomeMounted(context);
      // Check location mismatch on app launch
      StoreLocationMismatchService.checkLocationMismatch(context, ref);
      // Request notification permission after first frame (avoid blocking main()
      // on fresh install), then register FCM token.
      Future.microtask(() async {
        await NotificationService.instance.requestPermissions();
        await NotificationService.instance.registerDeviceTokenIfLoggedIn();
      });
      ref.read(notificationProvider.notifier).reload();
      _notifHistorySub = NotificationService.instance.onHistoryUpdated.listen((_) {
        if (mounted) {
          ref.read(notificationProvider.notifier).reload();
        }
      });
      _notifAlertSub = NotificationSocketService.instance.onAlert.listen((_) {
        if (mounted) {
          ActiveDriverTripStore.instance.restoreAndSync(DriverBookingService());
        }
      });
    });
  }

  Future<void> _restoreActiveDriverTripOnLaunch() async {
    if (_hasCheckedActiveTripOnLaunch) return;
    _hasCheckedActiveTripOnLaunch = true;

    final trip = await ActiveDriverTripStore.instance.restoreAndSync(
      DriverBookingService(),
    );
    if (trip == null || !mounted) return;

    final status = trip.status.toUpperCase();
    // Never hijack app launch for PENDING searches — keep them in the bottom
    // floating banner so the user can resume or cancel from HomeScreen.
    if (status == 'PENDING') return;

    if (trip.serviceType.toUpperCase() == 'MECHANIC') {
      final serviceTitle = trip.preferenceTitle.isNotEmpty
          ? trip.preferenceTitle
          : 'Mechanic Service';
      final regNo = trip.preferenceSubtitle.isNotEmpty
          ? trip.preferenceSubtitle
          : 'Your Vehicle';
      if (status == 'IN_PROGRESS') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BookMechanicServiceInProgressScreen(
              mechanicName: trip.driverName ?? 'Assigned Mechanic',
              mechanicRating: trip.driverRating != null
                  ? '${trip.driverRating!.toStringAsFixed(1)} rating'
                  : 'Verified Mechanic',
              serviceTitle: serviceTitle,
              bookingId: trip.bookingId,
            ),
          ),
        );
      } else if (status == 'ACCEPTED' || status == 'ARRIVED') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BookMechanicAssignedScreen(
              serviceTitle: serviceTitle,
              registrationNumber: regNo,
              bookingId: trip.bookingId,
              startOtp: trip.startOtp,
              mechanicName: trip.driverName,
              mechanicPhone: trip.driverPhone,
              mechanicRating: trip.driverRating,
              pickupAddress: trip.pickupLocation,
              pickupLat: trip.pickupLat,
              pickupLng: trip.pickupLng,
            ),
          ),
        );
      }
      return;
    }

    final pref = trip.driverPreference is DriverPreferenceOption
        ? trip.driverPreference as DriverPreferenceOption
        : DriverPreferenceOption(
            id: trip.preferenceId,
            title: trip.preferenceTitle,
            subtitle: trip.preferenceSubtitle,
            priceText: trip.preferencePriceText,
            icon: Icons.directions_car,
          );

    if (status == 'PENDING') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => BookDriverFindingScreen(
            driverPreference: pref,
            pickupLocation: trip.pickupLocation,
            dropoffLocation: trip.dropoffLocation,
            pickupLat: trip.pickupLat,
            pickupLng: trip.pickupLng,
            dropoffLat: trip.dropoffLat,
            dropoffLng: trip.dropoffLng,
            estimatedFare: trip.estimatedFare,
            tripType: trip.tripType,
            isImmediate: trip.isImmediate,
            timeEstimate: trip.timeEstimate,
            scheduledDateTime: trip.scheduledDateTime,
            existingBookingId: trip.bookingId,
            existingBookingCode: trip.bookingCode,
            existingStartOtp: trip.startOtp,
          ),
        ),
      );
    } else if (status == 'ACCEPTED' ||
        status == 'ARRIVED' ||
        status == 'IN_PROGRESS') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => BookDriverTrackDriverScreen(
            driverPreference: pref,
            pickupLocation: trip.pickupLocation,
            dropoffLocation: trip.dropoffLocation,
            tripType: trip.tripType,
            isImmediate: trip.isImmediate,
            timeEstimate: trip.timeEstimate,
            scheduledDateTime: trip.scheduledDateTime,
            bookingId: trip.bookingId,
            bookingCode: trip.bookingCode,
            startOtp: trip.startOtp,
            driverName: trip.driverName,
            driverPhone: trip.driverPhone,
            driverRating: trip.driverRating,
            driverPhotoUrl: trip.driverPhotoUrl,
            estimatedFare: trip.estimatedFare,
            pickupLat: trip.pickupLat,
            pickupLng: trip.pickupLng,
            dropoffLat: trip.dropoffLat,
            dropoffLng: trip.dropoffLng,
            initialStatus: status,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    DeepLinkService.instance.onHomeDisposed();
    _timer.cancel();
    _pageController.dispose();
    _tabPageController.dispose();
    _notifHistorySub?.cancel();
    _notifAlertSub?.cancel();
    _speech.stop();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    _scrollOffsetNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _selectedIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_selectedIndex == 3 && (_storeScreenKey.currentState?.isFilterActive ?? false)) {
          _storeScreenKey.currentState?.clearFilters();
        } else if (_selectedIndex != 0) {
          _setSelectedIndex(0);
        }
      },
      child: ObparkNavScope(
        isNavVisible: true,
        child: Scaffold(
          backgroundColor: AppColors.background,
          extendBody: true,
        body: Stack(
          children: [
            PageView(
              controller: _tabPageController,
              physics: _selectedIndex == 1
                  ? const NeverScrollableScrollPhysics()
                  : const BouncingScrollPhysics(),
              onPageChanged: (page) {
                final tabIndex = _pageToTabIndex(page);
                if (tabIndex != _selectedIndex) {
                  _setSelectedIndex(tabIndex, fromPageView: true);
                }
              },
              children: [
                _KeepAliveTab(child: RepaintBoundary(child: _buildHomeContent())),
                _KeepAliveTab(
                  child: RepaintBoundary(
                    child: _loadedScreens[1]
                        ? NavigationScreen(onBackPressed: () {
                            _setSelectedIndex(0);
                          })
                        : const SizedBox.shrink(),
                  ),
                ),
                _KeepAliveTab(
                  child: RepaintBoundary(
                    child: _loadedScreens[3]
                        ? StoreScreen(
                            key: _storeScreenKey,
                            onBackPressed: () {
                              _setSelectedIndex(0);
                            },
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
                _KeepAliveTab(
                  child: RepaintBoundary(
                    child: _loadedScreens[4]
                        ? MyBookingsScreen(onBackPressed: () {
                            _setSelectedIndex(0);
                          })
                        : const SizedBox.shrink(),
                  ),
                ),
              ],
            ),
            // Always keep the track/trip popup docked directly above the navbar.
            // Use viewPadding.bottom so extendBody's navbar inset is NOT double-counted.
            Positioned(
              left: 12,
              right: 12,
              bottom: MediaQuery.viewPaddingOf(context).bottom + 84,
              child: const ActiveDriverTripBanner(),
            ),
            // One-shot ride/repair start animation overlay in the top header.
            ValueListenableBuilder<ActiveDriverTrip?>(
              valueListenable: ActiveDriverTripStore.instance.activeTrip,
              builder: (context, trip, _) {
                if (trip == null || trip.status.toUpperCase() != 'IN_PROGRESS') {
                  return const SizedBox.shrink();
                }

                final bool isMechanic =
                    trip.serviceType.toUpperCase() == 'MECHANIC';
                final String onceKey = isMechanic
                    ? 'mech_start_${trip.bookingId}'
                    : 'driver_start_${trip.bookingId}';

                final bool alreadyPlayed = isMechanic
                    ? MechanicTorqueHeader.hasPlayed(onceKey)
                    : SeatBeltRideHeader.hasPlayed(onceKey);
                if (alreadyPlayed) {
                  return const SizedBox.shrink();
                }

                final crewLabel = (trip.driverName != null &&
                        trip.driverName!.trim().isNotEmpty)
                    ? trip.driverName!.trim()
                    : (isMechanic ? 'OBCREW Mechanic' : 'OBCREW Driver');
                final code = trip.bookingCode;
                final subtitle =
                    code != null && code.isNotEmpty ? '$crewLabel • $code' : crewLabel;

                return Positioned(
                  top: MediaQuery.viewPaddingOf(context).top,
                  left: 0,
                  right: 0,
                  child: isMechanic
                      ? MechanicTorqueHeader(
                          key: ValueKey(onceKey),
                          onceKey: onceKey,
                          title: 'Torque locked, repair started',
                          subtitle: subtitle,
                          stripHeight: 62,
                          autoDismiss: true,
                          dismissDelay: const Duration(milliseconds: 1100),
                          onTap: () {
                            final serviceTitle = trip.preferenceTitle.isNotEmpty
                                ? trip.preferenceTitle
                                : 'Mechanic Service';
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    BookMechanicServiceInProgressScreen(
                                  mechanicName: trip.driverName ?? 'Assigned Mechanic',
                                  mechanicRating: trip.driverRating != null
                                      ? '${trip.driverRating!.toStringAsFixed(1)} rating'
                                      : 'Verified Mechanic',
                                  serviceTitle: serviceTitle,
                                  bookingId: trip.bookingId,
                                ),
                              ),
                            );
                          },
                        )
                      : SeatBeltRideHeader(
                          key: ValueKey(onceKey),
                          onceKey: onceKey,
                          title: 'Buckled in, ride started',
                          subtitle: subtitle,
                          stripHeight: 62,
                          autoDismiss: true,
                          dismissDelay: const Duration(milliseconds: 1100),
                          onTap: () {
                            final pref = trip.driverPreference
                                    is DriverPreferenceOption
                                ? trip.driverPreference as DriverPreferenceOption
                                : DriverPreferenceOption(
                                    id: trip.preferenceId,
                                    title: trip.preferenceTitle,
                                    subtitle: trip.preferenceSubtitle,
                                    priceText: trip.preferencePriceText,
                                    icon: Icons.directions_car,
                                  );
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BookDriverTrackDriverScreen(
                                  driverPreference: pref,
                                  pickupLocation: trip.pickupLocation,
                                  dropoffLocation: trip.dropoffLocation,
                                  tripType: trip.tripType,
                                  isImmediate: trip.isImmediate,
                                  timeEstimate: trip.timeEstimate,
                                  scheduledDateTime: trip.scheduledDateTime,
                                  bookingId: trip.bookingId,
                                  bookingCode: trip.bookingCode,
                                  startOtp: trip.startOtp,
                                  driverName: trip.driverName,
                                  driverPhone: trip.driverPhone,
                                  driverRating: trip.driverRating,
                                  driverPhotoUrl: trip.driverPhotoUrl,
                                  estimatedFare: trip.estimatedFare,
                                  pickupLat: trip.pickupLat,
                                  pickupLng: trip.pickupLng,
                                  dropoffLat: trip.dropoffLat,
                                  dropoffLng: trip.dropoffLng,
                                  initialStatus: trip.status,
                                ),
                              ),
                            );
                          },
                        ),
                );
              },
            ),
          ],
        ),
        bottomNavigationBar: _buildBottomNav(),
        ),
      ),
    );
  }

  Widget _buildHomeContent() {
    final double topInset = MediaQuery.of(context).padding.top;
    final userState = ref.watch(userProvider);
    return SizedBox.expand(
      child: Stack(
        children: [
          // Top Background Backdrop
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: topInset + 160,
            child: Container(color: AppColors.background),
          ),
          // Scrollable Content
          Positioned.fill(
            child: RefreshIndicator(
              displacement: topInset + 130.0,
              color: AppColors.brandContrast,
              onRefresh: () async {
                await ref.read(userProvider.notifier).fetchProfile();
              },
              child: NotificationListener<ScrollMetricsNotification>(
                onNotification: (notification) {
                  final current = notification.metrics.pixels;
                  if ((current - _scrollOffsetNotifier.value).abs() > 0.5) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted && _scrollController.hasClients) {
                        _scrollOffsetNotifier.value = _scrollController.offset;
                      }
                    });
                  }
                  return false;
                },
                child: SingleChildScrollView(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: topInset + 122), // Spacer for floating header + search bar

                      // Rounded Top Sheet over #D5E24A Header
                      Container(
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
                        ),
                        padding: const EdgeInsets.only(top: 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                      // 4-Banner Auto-Scrolling Hero Carousel with 3D Depth
                      SizedBox(
                        height: (MediaQuery.sizeOf(context).width * 0.96 / 2.48)
                            .clamp(158.0, 200.0),
                        child: PageView.builder(
                          controller: _pageController,
                          clipBehavior: Clip.none,
                          onPageChanged: (int page) {
                            setState(() {
                              _currentPage = page;
                            });
                          },
                          itemBuilder: (context, index) {
                            final bannerIndex =
                                (index % _heroBanners.length + _heroBanners.length) %
                                    _heroBanners.length;
                            return AnimatedBuilder(
                              animation: _pageController,
                              builder: (context, child) {
                                double distance = 0.0;
                                if (_pageController.position.haveDimensions) {
                                  final page = _pageController.page ??
                                      _pageController.initialPage.toDouble();
                                  distance = (page - index).abs().clamp(0.0, 1.0);
                                } else {
                                  distance = index == _currentPage ? 0.0 : 1.0;
                                }
                                final double scale = 1.0 - (distance * 0.08);
                                final double opacity = 1.0 - (distance * 0.22);
                                return Transform.scale(
                                  scale: scale,
                                  alignment: Alignment.center,
                                  child: Opacity(
                                    opacity: opacity,
                                    child: Container(
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(14),
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColors.textPrimary.withValues(
                                              alpha: 0.16 * (1.0 - distance * 0.6),
                                            ),
                                            blurRadius: 14 - (distance * 6),
                                            offset: Offset(0, 6 - (distance * 3)),
                                          ),
                                        ],
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(14),
                                        child: child,
                                      ),
                                    ),
                                  ),
                                );
                              },
                              child: GestureDetector(
                                onTap: () => _onBannerTap(bannerIndex),
                                child: Image.asset(
                                  _heroBanners[bannerIndex],
                                  width: double.infinity,
                                  height: double.infinity,
                                  fit: BoxFit.fill,
                                  cacheWidth: 1080,
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Hero Banner Page Indicators
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_heroBanners.length, (i) {
                          final activeIdx =
                              (_currentPage % _heroBanners.length + _heroBanners.length) %
                                  _heroBanners.length;
                          final isActive = i == activeIdx;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: isActive ? 18 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: isActive ? AppColors.brandContrast : AppColors.border,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }),
                      ),

                      const SizedBox(height: 20),

                    // Vehicle Services
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        'Vehicle Services',
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: AnimatedSize(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                        alignment: Alignment.topCenter,
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: AspectRatio(
                                    aspectRatio: 0.92,
                                    child: _buildPngServiceItem(
                                      'assets/images/service section/echallan-Photoroom.png',
                                      label: 'E - Challan',
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => const challan.ChallanScreen(),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: AspectRatio(
                                    aspectRatio: 0.92,
                                    child: _buildPngServiceItem(
                                      'assets/images/service section/Check_PUC_vector_icon_95ceff92-Photoroom.png',
                                      label: 'Check PUC',
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => const PuccScreen(),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: AspectRatio(
                                    aspectRatio: 0.92,
                                    child: _buildPngServiceItem(
                                      'assets/images/service section/FASTag_icon_on_white_background_48899fa7-Photoroom (1).png',
                                      label: 'FASTag',
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => const FastagScreen(),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: AspectRatio(
                                    aspectRatio: 0.92,
                                    child: _buildPngServiceItem(
                                      'assets/images/service section/Shop_icon_vector_graphic_7547ab58-Photoroom.png',
                                      label: 'Store',
                                      onTap: () {
                                        _setSelectedIndex(3);
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: AspectRatio(
                                    aspectRatio: 0.92,
                                    child: _buildPngServiceItem(
                                      'assets/images/service section/Vehicle_details_icon_design_0f13d8ba-Photoroom.png',
                                      label: 'Vehicle Details',
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => const VehicleOwnerEntryScreen(),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: AspectRatio(
                                    aspectRatio: 0.92,
                                    child: _buildPngServiceItem(
                                      'assets/images/service section/Book_driver_icon_765156c6-Photoroom.png',
                                      label: 'Book Driver',
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => const BookDriverTripTypeScreen(),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: AspectRatio(
                                    aspectRatio: 0.92,
                                    child: _buildPngServiceItem(
                                      'assets/images/service section/Book_mechanic_vector_icon_a940fbb5-Photoroom.png',
                                      label: 'Book Mechanic',
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => const BookMechanicScreen(),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: AspectRatio(
                                    aspectRatio: 0.92,
                                    child: AnimatedSwitcher(
                                      duration: const Duration(milliseconds: 240),
                                      switchInCurve: Curves.easeOutCubic,
                                      switchOutCurve: Curves.easeInCubic,
                                      transitionBuilder: (child, animation) => FadeTransition(
                                        opacity: animation,
                                        child: ScaleTransition(
                                          scale: Tween<double>(begin: 0.92, end: 1.0).animate(animation),
                                          child: child,
                                        ),
                                      ),
                                      child: _isServicesExpanded
                                          ? KeyedSubtree(
                                              key: const ValueKey('insurance_tile'),
                                              child: _buildPngServiceItem(
                                                'assets/images/service section/Car_insurance_icon_vector_dba196ff-Photoroom.png',
                                                label: 'Car Insurance',
                                                onTap: () {
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (context) => const InsuranceScreen(),
                                                    ),
                                                  );
                                                },
                                              ),
                                            )
                                          : KeyedSubtree(
                                              key: const ValueKey('view_all_tile'),
                                              child: _buildPngServiceItem(
                                                'assets/images/service section/view more-Photoroom.png',
                                                label: 'View All',
                                                onTap: () {
                                                  setState(() {
                                                    _isServicesExpanded = true;
                                                  });
                                                },
                                              ),
                                            ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 280),
                              switchInCurve: Curves.easeOutCubic,
                              switchOutCurve: Curves.easeInCubic,
                              transitionBuilder: (child, animation) => SizeTransition(
                                sizeFactor: animation,
                                alignment: Alignment.topCenter,
                                child: FadeTransition(
                                  opacity: animation,
                                  child: child,
                                ),
                              ),
                              child: _isServicesExpanded
                                  ? Padding(
                                      key: const ValueKey('expanded_row'),
                                      padding: const EdgeInsets.only(top: 12.0, bottom: 14.0),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: AspectRatio(
                                              aspectRatio: 0.92,
                                              child: _buildPngServiceItem(
                                                'assets/images/service section/Car_loan_icon_design_45d199d5-Photoroom.png',
                                                label: 'Car Loan',
                                                onTap: () {
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    const SnackBar(content: Text('Coming Soon')),
                                                  );
                                                },
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: AspectRatio(
                                              aspectRatio: 0.92,
                                              child: _buildPngServiceItem(
                                                'assets/images/service section/ev station-Photoroom.png',
                                                label: 'EV Stations',
                                                onTap: () {
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (context) => const EvStationFinderScreen(),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: AspectRatio(
                                              aspectRatio: 0.92,
                                              child: _buildPngServiceItem(
                                                'assets/images/service section/Minimalist_view_less_icon_3fa4fd33-Photoroom.png',
                                                label: 'View Less',
                                                onTap: () {
                                                  setState(() {
                                                    _isServicesExpanded = false;
                                                  });
                                                },
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          const Expanded(child: SizedBox.shrink()),
                                        ],
                                      ),
                                    )
                                  : const SizedBox(
                                      key: ValueKey('collapsed_row'),
                                      height: 14,
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    // Pre-Book Parking Spot Button
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Pressable(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const NearbyParkingScreen(),
                            ),
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          height: 52,
                          decoration: AppColors.skeuomorphicCtaDecoration(
                            borderRadius: 10,
                          ),
                          child: const Center(
                            child: Text(
                              'Pre-Book Your Parking',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.brandContrast,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    // OBPARK LOCATION
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        'OBPARK LOCATION',
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Swipable Location Cards
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: SizedBox(
                        height: 140,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: PageView.builder(
                            itemCount: 4,
                            itemBuilder: (context, index) {
                              const spots = [
                                (
                                  image:
                                      'https://images.unsplash.com/photo-1590674899484-d5640e854abe?auto=format&fit=crop&q=80&w=600',
                                  name: 'Phoenix Marketcity',
                                  eta: '3 Mins',
                                  rate: '60 /hr',
                                ),
                                (
                                  image:
                                      'https://images.unsplash.com/photo-1573348722427-f1d6819fdf98?auto=format&fit=crop&q=80&w=600',
                                  name: 'Nexus Mall Koramangala',
                                  eta: '5 Mins',
                                  rate: '50 /hr',
                                ),
                                (
                                  image:
                                      'https://images.unsplash.com/photo-1506521781263-d8422e82f27a?auto=format&fit=crop&q=80&w=600',
                                  name: 'UB City Mall',
                                  eta: '7 Mins',
                                  rate: '120 /hr',
                                ),
                                (
                                  image:
                                      'https://images.unsplash.com/photo-1568605117036-5fe5e7bab0b7?auto=format&fit=crop&q=80&w=600',
                                  name: 'Orion Mall (Brigade Gateway)',
                                  eta: '4 Mins',
                                  rate: '70 /hr',
                                ),
                              ];
                              final spot = spots[index];
                              return Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.network(
                                    spot.image,
                                    fit: BoxFit.cover,
                                    cacheWidth: 960,
                                    errorBuilder: (_, __, ___) => Image.asset(
                                      'assets/images/obparklocation.jpg',
                                      fit: BoxFit.cover,
                                      cacheWidth: 960,
                                    ),
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.black.withValues(alpha: 0.8),
                                          Colors.black.withValues(alpha: 0.0),
                                        ],
                                        begin: Alignment.bottomCenter,
                                        end: Alignment.topCenter,
                                        stops: const [0.0, 0.6],
                                      ),
                                    ),
                                  ),
                                  // Available Badge
                                  Positioned(
                                    top: 12,
                                    right: 12,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: AppColors.secondarySurface,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: const BoxDecoration(
                                              color: AppColors.success,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          const Text(
                                            'Available',
                                            style: TextStyle(
                                              fontFamily: 'HelveticaNeue',
                                              fontSize: 10,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  // Details Bottom
                                  Positioned(
                                    bottom: 12,
                                    left: 12,
                                    right: 12,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Row(
                                                children: [
                                                  const Icon(Icons.location_on_outlined, color: Colors.white, size: 16),
                                                  const SizedBox(width: 4),
                                                  Flexible(
                                                    child: Text(
                                                      spot.name,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                        fontFamily: 'HelveticaNeue',
                                                        fontSize: 14,
                                                        fontWeight: FontWeight.w500,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Container(
                                                    width: 4,
                                                    height: 4,
                                                    decoration: const BoxDecoration(
                                                      color: AppColors.border,
                                                      shape: BoxShape.circle,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    spot.eta,
                                                    style: const TextStyle(
                                                      fontFamily: 'HelveticaNeue',
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.w400,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 8),
                                              Row(
                                                children: [
                                                  const SizedBox(width: 4),
                                                  const Icon(Icons.currency_rupee, size: 14, color: Colors.white),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    spot.rate,
                                                    style: const TextStyle(
                                                      fontFamily: 'HelveticaNeue',
                                                      fontSize: 14,
                                                      fontWeight: FontWeight.w400,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        GestureDetector(
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    const NearbyParkingScreen(),
                                              ),
                                            );
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                            decoration: BoxDecoration(
                                              color: AppColors.brandPrimary,
                                              borderRadius: BorderRadius.circular(16),
                                            ),
                                            child: const Text(
                                              'Book Now',
                                              style: TextStyle(
                                                fontFamily: 'HelveticaNeue',
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.brandContrast,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: MediaQuery.of(context).padding.bottom + 116),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ValueListenableBuilder<double>(
              valueListenable: _scrollOffsetNotifier,
              builder: (context, offset, _) {
                final double rawPercent = (offset / 120.0).clamp(0.0, 1.0);
                final double shrinkPercent = Curves.easeInOut.transform(rawPercent);
                return _buildAnimatedHeader(shrinkPercent);
              },
            ),
          ),
          if (_searchQuery.trim().isNotEmpty || _isListening)
            ValueListenableBuilder<double>(
              valueListenable: _scrollOffsetNotifier,
              builder: (context, offset, _) {
                final double rawPercent = (offset / 120.0).clamp(0.0, 1.0);
                final double shrinkPercent = Curves.easeInOut.transform(rawPercent);
                return _buildSearchResultsOverlay(shrinkPercent);
              },
            ),
          Positioned.fill(
            child: IgnorePointer(
              ignoring: !(userState.isLoading && userState.user.id.isEmpty),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                opacity: (userState.isLoading && userState.user.id.isEmpty) ? 1.0 : 0.0,
                child: Container(
                  color: AppColors.background,
                  child: const ObparkLoader(
                    size: 110,
                    message: 'Loading your dashboard...',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedHeader(double shrinkPercent) {
    final userState = ref.watch(userProvider);
    final profileImage = userState.profileImage;
    final double topInset = MediaQuery.of(context).padding.top;

    final double headerHeight = topInset + 122.0 - (56.0 * shrinkPercent);
    final double topMenuOpacity = 1.0 - shrinkPercent;
    final double topMenuHeight = 56.0 * (1.0 - shrinkPercent);
    final double searchBarPaddingHorizontal = 16.0 + (12.0 * shrinkPercent);
    final double searchBarHeight = 48.0 - (6.0 * shrinkPercent);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: headerHeight,
          width: double.infinity,
          padding: EdgeInsets.only(top: topInset),
          color: AppColors.background,
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: Column(
          children: [
            // Top Menu Row
            Opacity(
              opacity: topMenuOpacity,
              child: SizedBox(
                height: topMenuHeight,
                child: Padding(
                  padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 12.0, bottom: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () {
                          _setSelectedIndex(0);
                        },
                        child: SvgPicture.asset(
                          'assets/images/Obparklogo.svg',
                          height: 24,
                          fit: BoxFit.contain,
                          alignment: Alignment.centerLeft,
                          colorFilter: const ColorFilter.mode(
                            AppColors.brandContrast,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Pressable(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const NotificationScreen()),
                              );
                            },
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: AppColors.secondarySurfaceBadge,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.72),
                                  width: 1.0,
                                ),
                              ),
                              child: const Icon(
                                Icons.notifications_none_rounded,
                                color: AppColors.brandContrast,
                                size: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Pressable(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const ProfileScreen()),
                              );
                            },
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: AppColors.secondarySurfaceBadge,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.84),
                                  width: 1.2,
                                ),
                              ),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Center(
                                    child: Text(
                                      userState.name.isNotEmpty ? userState.name[0].toUpperCase() : "?",
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  ClipOval(
                                    child: profileImage != null
                                        ? Image.file(
                                            profileImage,
                                            fit: BoxFit.cover,
                                            cacheWidth: 160,
                                            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                                          )
                                        : (userState.user.profilePhoto.isNotEmpty
                                            ? Image.network(
                                                userState.user.profilePhoto,
                                                fit: BoxFit.cover,
                                                cacheWidth: 160,
                                                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                                              )
                                            : const SizedBox.shrink()),
                                  ),
                                ],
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

            // Search Bar
            Padding(
              padding: EdgeInsets.symmetric(horizontal: searchBarPaddingHorizontal, vertical: 8.0),
              child: Container(
                height: searchBarHeight,
                decoration: BoxDecoration(
                  color: AppColors.frostedFieldFill,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.84),
                    width: 1.1,
                  ),
                  boxShadow: shrinkPercent < 0.5
                      ? [
                          BoxShadow(
                            color: AppColors.textPrimary.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.0),
                      child: Icon(Icons.search, color: AppColors.textSecondary, size: 20),
                    ),
                    Expanded(
                      child: Center(
                        child: TextField(
                          controller: _searchController,
                          focusNode: _searchFocusNode,
                          textAlignVertical: TextAlignVertical.center,
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            color: Colors.black87,
                          ),
                          onChanged: (value) {
                            setState(() => _searchQuery = value);
                          },
                          onSubmitted: (query) {
                            final matches = _matchingServices(query);
                            _clearSearch();
                            if (matches.isNotEmpty) {
                              matches.first.onTap();
                            } else {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const NearbyParkingScreen(),
                                ),
                              );
                            }
                          },
                          decoration: InputDecoration(
                            hintText: _isListening
                                ? 'Listening... say a service'
                                : 'Search driver, mechanic, PUC, parking...',
                            hintStyle: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w400,
                              color: _isListening ? AppColors.brandContrast : AppColors.textSecondary,
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            disabledBorder: InputBorder.none,
                            filled: false,
                            isCollapsed: true,
                          ),
                        ),
                      ),
                    ),
                    if (_searchQuery.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.close, color: AppColors.textSecondary, size: 18),
                        onPressed: _clearSearch,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      ),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: _toggleVoiceSearch,
                        child: Container(
                          margin: const EdgeInsets.only(right: 6.0),
                          padding: const EdgeInsets.all(8.0),
                          decoration: _isListening
                              ? BoxDecoration(
                                  color: Colors.red.withValues(alpha: 0.12),
                                  shape: BoxShape.circle,
                                )
                              : null,
                          child: Icon(
                            _isListening ? Icons.mic : Icons.mic_none,
                            color: _isListening ? Colors.red : AppColors.textSecondary,
                            size: 20,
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
      ],
    );
  }

  Widget _buildBottomNav() {
    return ValueListenableBuilder<double>(
      valueListenable: navMorphProgress,
      builder: (context, t, child) {
        final double opacity = (1.0 - t * 3.5).clamp(0.0, 1.0);
        return IgnorePointer(
          ignoring: t > 0.05,
          child: Opacity(
            opacity: opacity,
            child: child,
          ),
        );
      },
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
          child: RepaintBoundary(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                child: Container(
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withValues(alpha: 0.05),
                        Colors.transparent,
                        Colors.white.withValues(alpha: 0.06),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.65),
                      width: 1.1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.textPrimary.withValues(alpha: 0.04),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final double slotWidth = constraints.maxWidth / 5;
                      final int activeSlot = _selectedIndex == 2 ? 0 : _selectedIndex;
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          AnimatedPositioned(
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeOutCubic,
                            left: activeSlot * slotWidth + 4,
                            top: 6,
                            bottom: 6,
                            width: slotWidth - 8,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppColors.brandPrimary.withValues(alpha: 0.96),
                                    AppColors.brandPrimary.withValues(alpha: 0.82),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.65),
                                  width: 1.0,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.brandPrimary.withValues(alpha: 0.25),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: _buildFlutterNavItem(Icons.home_filled, 'Home', 0),
                              ),
                              Expanded(
                                child: _buildFlutterNavItem(
                                  Icons.navigation_outlined,
                                  'Navigate',
                                  1,
                                  selectedIcon: Icons.navigation,
                                ),
                              ),
                              Expanded(child: _buildGlossyQrNavOrb()),
                              Expanded(
                                child: _buildFlutterNavItem(Icons.storefront, 'Store', 3),
                              ),
                              Expanded(
                                child: _buildFlutterNavItem(Icons.receipt_long, 'Bookings', 4),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlossyQrNavOrb() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const QrScannerScreen()),
        );
      },
      child: Center(
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFE2EE62),
                AppColors.brandPrimary,
                Color(0xFFC3D038),
              ],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.72),
              width: 1.3,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.brandPrimary.withValues(alpha: 0.35),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                top: 5,
                left: 8,
                right: 8,
                child: Container(
                  height: 15,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.48),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
              const Icon(
                Icons.qr_code_2_rounded,
                color: Colors.white,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFlutterNavItem(IconData icon, String label, int index, {IconData? selectedIcon}) {
    final isSelected = _selectedIndex == index;
    final color = isSelected ? AppColors.brandContrast : Colors.white;
    final displayIcon = (isSelected && selectedIcon != null) ? selectedIcon : icon;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          displayIcon,
          color: color,
          size: 22,
        ),
        const SizedBox(height: 3),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 10,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (index == 3 && _selectedIndex == 3) {
          _storeScreenKey.currentState?.clearFilters();
        }
        _setSelectedIndex(index);
      },
      child: Center(
        child: isSelected
            ? content
            : _BlendMask(
                blendMode: BlendMode.difference,
                child: content,
              ),
      ),
    );
  }

  Widget _buildPngServiceItem(String assetName, {String? label, VoidCallback? onTap}) {
    return Pressable(
      onTap: onTap ?? () {},
      child: Container(
        decoration: AppColors.tactileTileDecoration(borderRadius: 10),
        child: label == null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: Image.asset(
                  assetName,
                  fit: BoxFit.contain,
                  cacheWidth: 200,
                ),
              )
            : Padding(
                padding: const EdgeInsets.fromLTRB(6, 7, 6, 7),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Image.asset(
                          assetName,
                          fit: BoxFit.contain,
                          cacheWidth: 160,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 8.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

/// Applies a canvas [BlendMode] over the backdrop layer so inactive navbar
/// items reactively invert (white over dark backgrounds, black over light ones).
class _BlendMask extends SingleChildRenderObjectWidget {
  final BlendMode blendMode;

  const _BlendMask({
    required this.blendMode,
    super.child,
  });

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderBlendMask(blendMode);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderBlendMask renderObject,
  ) {
    if (renderObject.blendMode != blendMode) {
      renderObject.blendMode = blendMode;
      renderObject.markNeedsPaint();
    }
  }
}

class _RenderBlendMask extends RenderProxyBox {
  BlendMode blendMode;

  _RenderBlendMask(this.blendMode);

  @override
  void paint(PaintingContext context, Offset offset) {
    context.canvas.saveLayer(
      offset & size,
      Paint()..blendMode = blendMode,
    );
    super.paint(context, offset);
    context.canvas.restore();
  }
}

class _KeepAliveTab extends StatefulWidget {
  final Widget child;
  const _KeepAliveTab({required this.child});

  @override
  State<_KeepAliveTab> createState() => _KeepAliveTabState();
}

class _KeepAliveTabState extends State<_KeepAliveTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
