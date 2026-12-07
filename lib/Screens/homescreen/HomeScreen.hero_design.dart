import 'parking/NearbyParkingScreen.dart';
import 'pucc/PuccScreen.dart';
import 'challan/ChallanScreen.dart' as challan;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';
import 'package:permission_handler/permission_handler.dart';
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
import 'book_driver/BookDriverTripTypeScreen.dart';
import '../bookings/MyBookingsScreen.dart';
import '../navigation/NavigationScreen.dart';

class ObparkHomeScreen extends ConsumerStatefulWidget {
  const ObparkHomeScreen({super.key});

  @override
  ConsumerState<ObparkHomeScreen> createState() => _ObparkHomeScreenState();
}

class _ObparkHomeScreenState extends ConsumerState<ObparkHomeScreen> {
  int _selectedIndex = 0;
  bool _isServicesExpanded = false;
  final List<bool> _loadedScreens = [true, false, false, false, false];
  final GlobalKey<StoreScreenState> _storeScreenKey = GlobalKey<StoreScreenState>();
  late ScrollController _scrollController;

  void _setSelectedIndex(int index) {
    setState(() {
      _selectedIndex = index;
      _loadedScreens[index] = true;
    });
  }

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(userProvider.notifier).fetchProfile();
      // Pre-fetch store data in background to eliminate Store tab load delay
      ref.read(categoriesProvider);
      ref.read(featuredProductsProvider);
      ref.read(productsProvider(const ProductFilter(limit: 20)));
    });
  }

  @override
  void dispose() {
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
        body: IndexedStack(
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
        bottomNavigationBar: _buildBottomNav(),
      ),
    );
  }

  Widget _buildHomeContent() {
    final userState = ref.watch(userProvider);
    return SizedBox.expand(
      child: Stack(
        children: [
          // Scrollable Content
          Positioned.fill(
            child: RefreshIndicator(
              color: const Color(0xFF1A817F),
              onRefresh: () async {
                await ref.read(userProvider.notifier).fetchProfile();
              },
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Hero Section with Illustration, Logo, Search Bar & 4 Pills below
                    _buildHeroSection(context, userState),

                    const SizedBox(height: 20),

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
    );
  }

  Widget _buildHeroSection(BuildContext context, UserState userState) {
    final topPadding = MediaQuery.of(context).padding.top;
    final profileImage = userState.profileImage;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        // The hero image covers from the very top (y = 0) behind the status bar, logo, and search bar
        final heroHeight = width * 0.85;

        return SizedBox(
          width: width,
          height: heroHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // 1. Hero Illustration Background covering the entire top section from y = 0
              Positioned.fill(
                child: Image.asset(
                  'assets/images/herosection/Hero section image.png',
                  width: width,
                  height: heroHeight,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                ),
              ),

              // 2. Gradient fade to pure white at bottom
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: 64,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.0),
                        Colors.white,
                      ],
                    ),
                  ),
                ),
              ),

              // 3. Foreground Content: OBPARK Logo + Right Actions & Search Bar
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Padding(
                  padding: EdgeInsets.only(top: topPadding),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Top Row: OBPARK Logo + Notification & Profile
                      Padding(
                        padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 8.0, bottom: 6.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // OBPARK Logo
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
                            // Right Actions: Notification Bell + Profile Avatar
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
                                    size: 26,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                // Profile Avatar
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
                                      image: profileImage != null
                                          ? DecorationImage(
                                              image: FileImage(profileImage),
                                              fit: BoxFit.cover,
                                            )
                                          : null,
                                    ),
                                    child: profileImage == null
                                        ? Center(
                                            child: Text(
                                              userState.name.isNotEmpty ? userState.name[0].toUpperCase() : "?",
                                              style: const TextStyle(
                                                fontFamily: 'Microgramma',
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFF00392F),
                                              ),
                                            ),
                                          )
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Search Bar
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFE0ECE8), width: 1.0),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.06),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12.0),
                                child: Icon(Icons.search, color: Color(0xFFA2A2A2), size: 22),
                              ),
                              Expanded(
                                child: Center(
                                  child: TextField(
                                    textAlignVertical: TextAlignVertical.center,
                                    style: const TextStyle(
                                      fontFamily: 'Microgramma',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w400,
                                      color: Colors.black87,
                                    ),
                                    onSubmitted: (query) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => const NearbyParkingScreen(),
                                        ),
                                      );
                                    },
                                    decoration: const InputDecoration(
                                      hintText: 'Search parking spots, malls...',
                                      hintStyle: TextStyle(
                                        fontFamily: 'Microgramma',
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w400,
                                        color: Color(0xFF757575),
                                      ),
                                      border: InputBorder.none,
                                      isCollapsed: true,
                                    ),
                                  ),
                                ),
                              ),
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  onTap: () async {
                                    var status = await Permission.microphone.status;
                                    if (status.isDenied) {
                                      await Permission.microphone.request();
                                    } else if (status.isPermanentlyDenied) {
                                      openAppSettings();
                                    }
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.only(right: 6.0),
                                    padding: const EdgeInsets.all(8.0),
                                    child: const Icon(Icons.mic_none, color: Color(0xFF616161), size: 20),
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

              // 4. Floating Pill Chips moved below the building onto the soft white fade
              Positioned(
                bottom: 10,
                left: 0,
                right: 0,
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildHeroPill('Malls', onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const NearbyParkingScreen(),
                          ),
                        );
                      }),
                      const SizedBox(width: 8),
                      _buildHeroPill('Metro', onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const NearbyParkingScreen(),
                          ),
                        );
                      }),
                      const SizedBox(width: 8),
                      _buildHeroPill('Airport', onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const NearbyParkingScreen(),
                          ),
                        );
                      }),
                      const SizedBox(width: 8),
                      _buildHeroPill('EV Fast', onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const EvStationFinderScreen(),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeroPill(String label, {required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6.5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFD0DCD8), width: 1.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Color(0xFF074139),
            letterSpacing: 0.2,
          ),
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
