import 'package:flutter/material.dart';
import 'package:ob_park/data/services/driver_booking_service.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/widgets/obpark_loader.dart';
import '../homescreen/book_driver/BookDriverFindingScreen.dart';
import '../homescreen/book_driver/BookDriverPreferenceScreen.dart';
import '../homescreen/book_mechanic/BookMechanicFindingScreen.dart';
import 'widgets/BookingCard.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';

class MyBookingsScreen extends StatefulWidget {
  final VoidCallback? onBackPressed;
  final bool showNewBooking;
  const MyBookingsScreen({super.key, this.onBackPressed, this.showNewBooking = false});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  static const Color primaryDark = AppColors.textPrimary;
  final DriverBookingService _bookingService = DriverBookingService();

  int _selectedTabIndex = 0; // 0: Current, 1: Upcoming, 2: Previous
  final List<String> _tabs = ['Current', 'Upcoming', 'Previous'];

  List<CustomerBookingResult> _allBookings = [];
  bool _isLoading = true;
  String? _errorMessage;
  final Set<String> _cancellingIds = {};
  bool _showSearch = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final list = await _bookingService.getMyBookings();
      if (!mounted) return;
      setState(() {
        _allBookings = list;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  List<CustomerBookingResult> get _filteredBookings {
    const currentStatuses = {'PENDING', 'ACCEPTED', 'ARRIVED', 'IN_PROGRESS'};
    const upcomingStatuses = {'SCHEDULED'};
    const previousStatuses = {'COMPLETED', 'CANCELLED'};

    final list = _allBookings.where((b) {
      final inTab = switch (_selectedTabIndex) {
        0 => currentStatuses.contains(b.status),
        1 => upcomingStatuses.contains(b.status),
        _ => previousStatuses.contains(b.status),
      };
      if (!inTab) return false;
      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.trim().toLowerCase();
      return b.bookingCode.toLowerCase().contains(q) ||
          b.pickupAddress.toLowerCase().contains(q) ||
          (b.dropoffAddress?.toLowerCase().contains(q) ?? false) ||
          b.serviceType.toLowerCase().contains(q);
    }).toList();

    if (_selectedTabIndex == 1) {
      list.sort((a, b) {
        final aDt = a.scheduledAt ?? DateTime(2100);
        final bDt = b.scheduledAt ?? DateTime(2100);
        return aDt.compareTo(bDt);
      });
    }
    return list;
  }

  Future<void> _handleCancelBooking(CustomerBookingResult booking) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text(
          'Cancel Booking?',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: primaryDark,
          ),
        ),
        content: Text(
          'Are you sure you want to cancel booking ${booking.bookingCode.isNotEmpty ? '#${booking.bookingCode}' : ''}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
            ),
            child: const Text('Cancel Booking'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _cancellingIds.add(booking.id));
    try {
      await _bookingService.cancelBooking(booking.id, 'Cancelled by customer');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking cancelled successfully.'),
          backgroundColor: AppColors.darkBackground,
        ),
      );
      await _loadBookings();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _cancellingIds.remove(booking.id));
      }
    }
  }

  void _handleOpenLive(CustomerBookingResult booking) {
    if (booking.serviceType == 'MECHANIC') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => BookMechanicFindingScreen(
            serviceTitle: booking.customerProblemDesc ?? 'Mechanic Service',
            registrationNumber: booking.vehicleModelInfo ?? '',
            locationType: 'Saved Location',
            pickupAddress: booking.pickupAddress,
            pickupLat: booking.pickupLat,
            pickupLng: booking.pickupLng,
            existingBookingId: booking.id,
            existingStartOtp: booking.startOtp,
          ),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookDriverFindingScreen(
          driverPreference: DriverPreferenceOption(
            id: 'standard',
            title: 'Standard Driver',
            subtitle: 'Professional driver',
            priceText: '₹${booking.estimatedFare.toStringAsFixed(0)}',
            icon: Icons.directions_car,
          ),
          pickupLocation: booking.pickupAddress,
          dropoffLocation: booking.dropoffAddress ?? '',
          pickupLat: booking.pickupLat,
          pickupLng: booking.pickupLng,
          dropoffLat: booking.dropoffLat,
          dropoffLng: booking.dropoffLng,
          estimatedFare: booking.estimatedFare,
          tripType: 'One-Way Trip',
          isImmediate: booking.scheduledAt == null,
          scheduledDateTime: booking.scheduledAt,
          existingBookingId: booking.id,
          existingBookingCode: booking.bookingCode,
          existingStartOtp: booking.startOtp,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookings = _filteredBookings;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: CustomBackButton(onPressed: () {
          if (widget.onBackPressed != null) {
            widget.onBackPressed!();
          } else if (Navigator.canPop(context)) {
            Navigator.pop(context);
          }
        }),
        title: const Text(
          'My Bookings',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          Pressable(
            onTap: () {
              setState(() {
                _showSearch = !_showSearch;
                if (!_showSearch) _searchQuery = '';
              });
            },
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Container(
                width: 38,
                height: 36,
                decoration: AppColors.neumorphicDecoration(borderRadius: 10),
                child: Icon(
                  _showSearch ? Icons.close_rounded : Icons.search_rounded,
                  size: 19,
                  color: primaryDark,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 6.0, 16.0, 10.0),
            child: Container(
              decoration: AppColors.neumorphicDecoration(borderRadius: 12),
              padding: const EdgeInsets.all(5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(_tabs.length, (index) {
                  final isSelected = _selectedTabIndex == index;
                  return Expanded(
                    child: Pressable(
                      onTap: () {
                        if (_selectedTabIndex != index) {
                          setState(() {
                            _selectedTabIndex = index;
                          });
                        }
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOutCubic,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          gradient:
                              isSelected ? AppColors.primaryBannerGradient : null,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _tabs[index],
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 13,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected
                                ? AppColors.brandContrast
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
          if (_showSearch)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: AppColors.frostedFieldFill,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        autofocus: true,
                        onChanged: (v) => setState(() => _searchQuery = v),
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Search by booking code or address...',
                          hintStyle: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                          isCollapsed: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: RefreshIndicator(
                color: primaryDark,
                onRefresh: _loadBookings,
                child: _isLoading
                    ? ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                        itemCount: 3,
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (_, __) => const ObparkShimmerCard(),
                      )
                    : _errorMessage != null
                        ? ListView(
                            padding: const EdgeInsets.fromLTRB(16, 36, 16, 24),
                            children: [
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: AppColors.neumorphicDecoration(
                                  borderRadius: 14,
                                ),
                                child: Column(
                                  children: [
                                    Container(
                                      width: 52,
                                      height: 52,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE9EEEC),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        Icons.error_outline_rounded,
                                        size: 28,
                                        color: Colors.red.shade500,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    Text(
                                      _errorMessage!,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 13,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    Pressable(
                                      onTap: _loadBookings,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 24,
                                          vertical: 12,
                                        ),
                                        decoration:
                                            AppColors.skeuomorphicCtaDecoration(
                                          borderRadius: 10,
                                        ),
                                        child: const Text(
                                          'Retry',
                                          style: TextStyle(
                                            fontFamily: 'HelveticaNeue',
                                            fontSize: 13,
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
                          )
                        : bookings.isEmpty
                            ? ListView(
                                padding: const EdgeInsets.fromLTRB(16, 40, 16, 24),
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 34,
                                    ),
                                    decoration: AppColors.neumorphicDecoration(
                                      borderRadius: 14,
                                    ),
                                    child: Column(
                                      children: [
                                        Container(
                                          width: 58,
                                          height: 58,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFE9EEEC),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Icon(
                                            _selectedTabIndex == 1
                                                ? Icons.event_note_outlined
                                                : Icons.directions_car_outlined,
                                            size: 28,
                                            color: AppColors.brandContrast,
                                          ),
                                        ),
                                        const SizedBox(height: 14),
                                        Text(
                                          'No ${_tabs[_selectedTabIndex].toLowerCase()} bookings',
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontFamily: 'HelveticaNeue',
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w700,
                                            color: primaryDark,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        const Text(
                                          'Pull down to refresh your latest trips and services.',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontFamily: 'HelveticaNeue',
                                            fontSize: 12.5,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              )
                            : ListView.builder(
                                padding: EdgeInsets.fromLTRB(
                                  16,
                                  8,
                                  16,
                                  MediaQuery.viewPaddingOf(context).bottom + 104,
                                ),
                                itemCount: bookings.length,
                                itemBuilder: (context, index) {
                                  final booking = bookings[index];
                                  return BookingCard(
                                    booking: booking,
                                    isCancelling: _cancellingIds.contains(booking.id),
                                    onCancel: () => _handleCancelBooking(booking),
                                    onOpenLive: () => _handleOpenLive(booking),
                                  );
                                },
                              ),
              ),
            ),
        ],
      ),
    );
  }
}
