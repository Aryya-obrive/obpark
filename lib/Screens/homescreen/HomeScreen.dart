import 'dart:async';
import 'parking/NearbyParkingScreen.dart';
import 'pucc/PuccScreen.dart';
import 'challan/ChallanScreen.dart' as challan;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';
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
import '../../services/notification_service.dart';
import '../../services/notification_socket_service.dart';
import '../../data/services/api_client.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/ActiveDriverTripBanner.dart';
import 'package:url_launcher/url_launcher.dart';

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
  double _scrollOffset = 0.0;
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
      listenMode: stt.ListenMode.search,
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
    final topOffset = (128.0 - (48.0 * shrinkPercent)).clamp(76.0, 128.0);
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
            border: Border.all(color: const Color(0xFFE1EAE8)),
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
                          style: TextStyle(fontSize: 13, color: Color(0xFF00392F)),
                        ),
                      ),
                    ],
                  ),
                )
              : matches.isEmpty
                  ? ListTile(
                      leading: const Icon(Icons.local_parking_rounded, color: Color(0xFF00392F)),
                      title: Text(
                        'Search parking near "${_searchQuery.trim()}"',
                        style: const TextStyle(
                          fontFamily: 'Microgramma',
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF00392F),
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
                      separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFF0F4F3)),
                      itemBuilder: (context, index) {
                        final item = matches[index];
                        return ListTile(
                          dense: true,
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F7F0),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(item.icon, color: const Color(0xFF00392F), size: 20),
                          ),
                          title: Text(
                            item.title,
                            style: const TextStyle(
                              fontFamily: 'Microgramma',
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF00392F),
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

  void _setSelectedIndex(int index) {
    setState(() {
      _selectedIndex = index;
      _loadedScreens[index] = true;
    });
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
    _pageController = PageController(initialPage: _currentPage);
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
        setState(() {
          _scrollOffset = _scrollController.offset;
        });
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
      ref.read(productsProvider(const ProductFilter(limit: 100)));
      _restoreActiveDriverTripOnLaunch();
      // Check location mismatch on app launch
      StoreLocationMismatchService.checkLocationMismatch(context, ref);
      // Register FCM device token for authenticated user (deduplicated)
      NotificationService.instance.registerDeviceTokenIfLoggedIn();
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
    _timer.cancel();
    _pageController.dispose();
    _notifHistorySub?.cancel();
    _notifAlertSub?.cancel();
    _speech.stop();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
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
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            IndexedStack(
          index: _selectedIndex,
          children: [
            _buildHomeContent(),
            _loadedScreens[1]
                ? NavigationScreen(onBackPressed: () {
                    _setSelectedIndex(0);
                  })
                : const SizedBox.shrink(),
            const SizedBox(), // QR Scanner (index 2) pushes a new screen
            _loadedScreens[3]
                ? StoreScreen(
                    key: _storeScreenKey,
                    onBackPressed: () {
                      _setSelectedIndex(0);
                    },
                  )
                : const SizedBox.shrink(),
            _loadedScreens[4]
                ? MyBookingsScreen(onBackPressed: () {
                    _setSelectedIndex(0);
                  })
                : const SizedBox.shrink(),
          ],
        ),
            const Positioned(
              left: 12,
              right: 12,
              bottom: 10,
              child: ActiveDriverTripBanner(),
            ),
          ],
        ),
        bottomNavigationBar: _buildBottomNav(),
      ),
    );
  }

  Widget _buildHomeContent() {
    final double rawPercent = (_scrollOffset / 120.0).clamp(0.0, 1.0);
    final double shrinkPercent = Curves.easeInOut.transform(rawPercent);
    final userState = ref.watch(userProvider);
    return SafeArea(
      child: SizedBox.expand(
        child: Stack(
          children: [
            // Scrollable Content
            Positioned.fill(
              child: RefreshIndicator(
                displacement: 130.0,
                color: const Color(0xFF1A817F),
                onRefresh: () async {
                  await ref.read(userProvider.notifier).fetchProfile();
                },
                child: NotificationListener<ScrollMetricsNotification>(
                  onNotification: (notification) {
                    final current = notification.metrics.pixels;
                    if ((current - _scrollOffset).abs() > 0.5) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted && _scrollController.hasClients) {
                          setState(() {
                            _scrollOffset = _scrollController.offset;
                          });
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
                      const SizedBox(height: 128), // Spacer for floating header + search bar

                      // 4-Banner Auto-Scrolling Hero Carousel
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: AspectRatio(
                          aspectRatio: 343 / 130,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: PageView.builder(
                              controller: _pageController,
                              onPageChanged: (int page) {
                                _currentPage = page;
                              },
                              itemBuilder: (context, index) {
                                final bannerIndex =
                                    (index % _heroBanners.length + _heroBanners.length) %
                                        _heroBanners.length;
                                return GestureDetector(
                                  onTap: () => _onBannerTap(bannerIndex),
                                  child: Image.asset(
                                    _heroBanners[bannerIndex],
                                    fit: BoxFit.cover,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                    // Vehicle Services
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        'Vehicle Services',
                        style: TextStyle(
                          fontFamily: 'Microgramma',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A1A1A),
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: AnimatedSize(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        alignment: Alignment.topCenter,
                        child: GridView.count(
                          padding: EdgeInsets.zero,
                          crossAxisCount: 4,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 1.06,
                          children: [
                            _buildPngServiceItem(
                              'assets/images/listed_services_new/echallan.png',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const challan.ChallanScreen(),
                                  ),
                                );
                              },
                            ),
                            _buildPngServiceItem(
                              'assets/images/listed_services_new/puc.png',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const PuccScreen(),
                                  ),
                                );
                              },
                            ),
                            _buildPngServiceItem(
                              'assets/images/listed_services_new/fastag.png',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const FastagScreen(),
                                  ),
                                );
                              },
                            ),
                            _buildPngServiceItem(
                              'assets/images/listed_services_new/store.png',
                              onTap: () {
                                _setSelectedIndex(3);
                              },
                            ),
                            _buildPngServiceItem(
                              'assets/images/listed_services_new/vehicleDetails.png',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const VehicleOwnerEntryScreen(),
                                  ),
                                );
                              },
                            ),
                            _buildPngServiceItem(
                              'assets/images/listed_services_new/bookDriver.png',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const BookDriverTripTypeScreen(),
                                  ),
                                );
                              },
                            ),
                            _buildPngServiceItem(
                              'assets/images/listed_services_new/bookMechanic.png',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const BookMechanicScreen(),
                                  ),
                                );
                              },
                            ),
                            if (!_isServicesExpanded)
                              _buildPngServiceItem(
                                'assets/images/listed_services_new/viewAll.png',
                                onTap: () {
                                  setState(() {
                                    _isServicesExpanded = true;
                                  });
                                },
                              )
                            else ...[
                              _buildPngServiceItem(
                                'assets/images/listed_services_new/carInsurance.png',
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const InsuranceScreen(),
                                    ),
                                  );
                                },
                              ),
                              _buildPngServiceItem(
                                'assets/images/listed_services_new/carLoan.png',
                                onTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Coming Soon')),
                                  );
                                },
                              ),
                              _buildPngServiceItem(
                                'assets/images/listed_services_new/evStation.png',
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const EvStationFinderScreen(),
                                    ),
                                  );
                                },
                              ),
                              _buildPngServiceItem(
                                'assets/images/listed_services_new/viewLess.png',
                                onTap: () {
                                  setState(() {
                                    _isServicesExpanded = false;
                                  });
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    // Pre-Book Parking Spot Button
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: GestureDetector(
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
                          height: 50,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF1A817F), Color(0xFF45B9A4)],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF1A817F).withValues(alpha: 0.22),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Text(
                              'Pre-Book Your Parking',
                              style: TextStyle(
                                fontFamily: 'Microgramma',
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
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
                          fontFamily: 'Microgramma',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF074139),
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
                              return Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.asset(
                                    'assets/images/obparklocation.jpg',
                                    fit: BoxFit.cover,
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
                                        color: const Color(0xFFC3EAD3),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: const BoxDecoration(
                                              color: Color(0xFF46B01D),
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          const Text(
                                            'Available',
                                            style: TextStyle(
                                              fontFamily: 'Microgramma',
                                              fontSize: 10,
                                              fontWeight: FontWeight.w500,
                                              color: Color(0xFF1A1A1A),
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
                                                  const Flexible(
                                                    child: Text(
                                                      'The Vehicle Park',
                                                      overflow: TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontFamily: 'Microgramma',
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
                                                      color: Color(0xFFD9D9D9),
                                                      shape: BoxShape.circle,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  const Text(
                                                    '1.0 kms far',
                                                    style: TextStyle(
                                                      fontFamily: 'Microgramma',
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.w400,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 8),
                                              const Row(
                                                children: [
                                                  SizedBox(width: 4),
                                                  Icon(Icons.currency_rupee, size: 14, color: Colors.white),
                                                  SizedBox(width: 4),
                                                  Text(
                                                    '200 /hr',
                                                    style: TextStyle(
                                                      fontFamily: 'Microgramma',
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
                                            ScaffoldMessenger.of(context).clearSnackBars();
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: const Row(
                                                  children: [
                                                    Icon(Icons.info_outline, color: Colors.white, size: 20),
                                                    SizedBox(width: 10),
                                                    Text(
                                                      'Coming Soon!',
                                                      style: TextStyle(
                                                        fontFamily: 'Microgramma',
                                                        fontSize: 13,
                                                        fontWeight: FontWeight.w600,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                backgroundColor: const Color(0xFF00392F),
                                                behavior: SnackBarBehavior.floating,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                                duration: const Duration(seconds: 2),
                                              ),
                                            );
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(16),
                                            ),
                                            child: const Text(
                                              'Book Now',
                                              style: TextStyle(
                                                fontFamily: 'Microgramma',
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: Color(0xFF003921),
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

                    const SizedBox(height: 32),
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
            child: _buildAnimatedHeader(shrinkPercent),
          ),
          if (_searchQuery.trim().isNotEmpty || _isListening)
            _buildSearchResultsOverlay(shrinkPercent),
          if (userState.isLoading && userState.user.id.isEmpty)
            Positioned.fill(
              child: Container(
                color: Colors.white,
                child: Center(
                  child: Lottie.asset(
                    'assets/images/loading.json',
                    width: 150,
                    height: 150,
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
    );
  }

  Widget _buildAnimatedHeader(double shrinkPercent) {
    final userState = ref.watch(userProvider);
    final profileImage = userState.profileImage;

    final double headerHeight = 132.0 - (56.0 * shrinkPercent);
    final double topMenuOpacity = 1.0 - shrinkPercent;
    final double topMenuHeight = 56.0 * (1.0 - shrinkPercent);
    final double searchBarPaddingHorizontal = 16.0 + (12.0 * shrinkPercent);
    final double searchBarHeight = 48.0 - (6.0 * shrinkPercent);

    return Container(
      height: headerHeight,
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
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
                            Color(0xFF1A817F),
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const NotificationScreen()),
                              );
                            },
                            child: const Icon(
                              Icons.notifications_none,
                              color: Color(0xFF00392F),
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 16),
                          GestureDetector(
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
                                color: const Color(0xFFEAF8F5),
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFFCCE4DF), width: 1.0),
                              ),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Center(
                                    child: Text(
                                      userState.name.isNotEmpty ? userState.name[0].toUpperCase() : "?",
                                      style: const TextStyle(
                                        fontFamily: 'Microgramma',
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF00392F),
                                      ),
                                    ),
                                  ),
                                  ClipOval(
                                    child: profileImage != null
                                        ? Image.file(
                                            profileImage,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                                          )
                                        : (userState.user.profilePhoto.isNotEmpty
                                            ? Image.network(
                                                userState.user.profilePhoto,
                                                fit: BoxFit.cover,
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
                  color: const Color(0xFFFAFAFA),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE1EAE8)),
                  boxShadow: shrinkPercent < 0.5
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.0),
                      child: Icon(Icons.search, color: Color(0xFFA2A2A2), size: 20),
                    ),
                    Expanded(
                      child: Center(
                        child: TextField(
                          controller: _searchController,
                          focusNode: _searchFocusNode,
                          textAlignVertical: TextAlignVertical.center,
                          style: const TextStyle(
                            fontFamily: 'Microgramma',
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
                              fontFamily: 'Microgramma',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w400,
                              color: _isListening ? const Color(0xFF00392F) : const Color(0xFF757575),
                            ),
                            border: InputBorder.none,
                            isCollapsed: true,
                          ),
                        ),
                      ),
                    ),
                    if (_searchQuery.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.close, color: Color(0xFF757575), size: 18),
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
                            color: _isListening ? Colors.red : const Color(0xFF616161),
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
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: Color(0xFFBDBDBD), width: 0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildFlutterNavItem(Icons.home_filled, 'Home', 0),
              _buildFlutterNavItem(
                Icons.navigation_outlined,
                'Navigate',
                1,
                selectedIcon: Icons.navigation,
              ),
              _buildSvgNavItem('assets/images/qr.svg', 2),
              _buildFlutterNavItem(Icons.storefront, 'Store', 3),
              _buildFlutterNavItem(Icons.receipt_long, 'Bookings', 4),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFlutterNavItem(IconData icon, String label, int index, {IconData? selectedIcon}) {
    final isSelected = _selectedIndex == index;
    final color = isSelected ? const Color(0xFF074139) : const Color(0xFF757575);
    final displayIcon = (isSelected && selectedIcon != null) ? selectedIcon : icon;

    return GestureDetector(
      onTap: () {
        if (index == 3 && _selectedIndex == 3) {
          _storeScreenKey.currentState?.clearFilters();
        }
        _setSelectedIndex(index);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(displayIcon, color: color, size: 26),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Microgramma',
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSvgNavItem(String assetName, int index) {
    final isSelected = _selectedIndex == index;
    final color = isSelected ? const Color(0xFF074139) : const Color(0xFF757575);

    return GestureDetector(
      onTap: () {
        if (index == 2) {
          // Push to QR Scanner Screen
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const QrScannerScreen()),
          );
        } else {
          _setSelectedIndex(index);
        }
      },
      child: SvgPicture.asset(
        assetName,
        height: index == 2 ? 48 : 42,
        fit: BoxFit.contain,
        colorFilter: index == 2 ? null : ColorFilter.mode(color, BlendMode.srcIn),
      ),
    );
  }

  Widget _buildPngServiceItem(String assetName, {VoidCallback? onTap}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap ?? () {},
        child: Image.asset(
          assetName,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
