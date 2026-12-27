import 'package:flutter/material.dart';
import 'package:ob_park/data/services/driver_booking_service.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'BookDriverFindingScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';

class DriverPreferenceOption {
  final String id;
  final String title;
  final String subtitle;
  final String priceText;
  final IconData icon;

  DriverPreferenceOption({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.priceText,
    required this.icon,
  });
}

class BookDriverPreferenceScreen extends StatefulWidget {
  final String pickupLocation;
  final String dropoffLocation;
  final double? pickupLat;
  final double? pickupLng;
  final double? dropoffLat;
  final double? dropoffLng;
  final String tripType;
  final bool isImmediate;
  final String? timeEstimate;
  final DateTime? scheduledDateTime;

  const BookDriverPreferenceScreen({
    super.key,
    required this.pickupLocation,
    required this.dropoffLocation,
    this.pickupLat,
    this.pickupLng,
    this.dropoffLat,
    this.dropoffLng,
    required this.tripType,
    required this.isImmediate,
    this.timeEstimate,
    this.scheduledDateTime,
  });

  @override
  State<BookDriverPreferenceScreen> createState() =>
      _BookDriverPreferenceScreenState();
}

class _BookDriverPreferenceScreenState
    extends State<BookDriverPreferenceScreen> {
  static const Color primaryDark = AppColors.textPrimary;
  static const Color accentGreen = AppColors.secondarySurface;

  String _selectedPreferenceId = 'sedan';
  final DriverBookingService _bookingService = DriverBookingService();
  FareEstimateResult? _fareEstimate;

  @override
  void initState() {
    super.initState();
    _fetchFareEstimate();
  }

  Future<void> _fetchFareEstimate() async {
    if (widget.pickupLat == null || widget.pickupLng == null) return;
    try {
      final estimate = await _bookingService.estimateFare(
        pickupLat: widget.pickupLat!,
        pickupLng: widget.pickupLng!,
        dropoffLat: widget.dropoffLat,
        dropoffLng: widget.dropoffLng,
      );
      if (mounted) {
        setState(() => _fareEstimate = estimate);
      }
    } catch (_) {
      // Non-blocking: UI keeps default option pricing if offline/unauthenticated
    }
  }

  final List<DriverPreferenceOption> _preferences = [
    DriverPreferenceOption(
      id: 'sedan',
      title: 'Sedan Driver',
      subtitle: 'Trained for Sedan cars',
      priceText: '₹399',
      icon: Icons.directions_car_filled_outlined,
    ),
    DriverPreferenceOption(
      id: 'suv',
      title: 'SUV Driver',
      subtitle: 'Trained for SUV cars',
      priceText: '₹449',
      icon: Icons.directions_car_outlined,
    ),
    DriverPreferenceOption(
      id: 'luxury',
      title: 'Luxury Car Driver',
      subtitle: 'Trained for Luxury cars',
      priceText: '₹599',
      icon: Icons.car_rental_outlined,
    ),
    DriverPreferenceOption(
      id: 'hourly',
      title: 'Hourly Driver',
      subtitle: 'Book driver by the hour',
      priceText: '₹249/hr',
      icon: Icons.timer_outlined,
    ),
  ];

  void _onContinue() {
    final selectedOption = _preferences.firstWhere((p) => p.id == _selectedPreferenceId);
    final effectiveOption = _fareEstimate != null && _fareEstimate!.estimatedFare > 0
        ? DriverPreferenceOption(
            id: selectedOption.id,
            title: selectedOption.title,
            subtitle: _fareEstimate!.distanceKm != null && _fareEstimate!.distanceKm! > 0
                ? '${_fareEstimate!.distanceKm!.toStringAsFixed(1)} km • ~${_fareEstimate!.durationMinutes ?? 15} mins'
                : selectedOption.subtitle,
            priceText: '₹${_fareEstimate!.estimatedFare.toStringAsFixed(0)}',
            icon: selectedOption.icon,
          )
        : selectedOption;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookDriverFindingScreen(
          driverPreference: effectiveOption,
          pickupLocation: widget.pickupLocation,
          dropoffLocation: widget.dropoffLocation,
          pickupLat: widget.pickupLat,
          pickupLng: widget.pickupLng,
          dropoffLat: widget.dropoffLat,
          dropoffLng: widget.dropoffLng,
          estimatedFare: _fareEstimate?.estimatedFare,
          tripType: widget.tripType,
          isImmediate: widget.isImmediate,
          timeEstimate: widget.timeEstimate,
          scheduledDateTime: widget.scheduledDateTime,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const CustomBackButton(),
        centerTitle: true,
        title: const Text(
          'Choose Driver Preference',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            children: [
              const Text(
                'Select the type of driver you need',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: ListView.separated(
                  itemCount: _preferences.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final option = _preferences[index];
                    final isSelected = _selectedPreferenceId == option.id;
                    return _buildPreferenceCard(option, isSelected);
                  },
                ),
              ),

              const SizedBox(height: 14),

              // Continue Button
              Pressable(
                onTap: _onContinue,
                child: Container(
                  width: double.infinity,
                  height: 54,
                  decoration: AppColors.skeuomorphicCtaDecoration(
                    borderRadius: 10,
                  ),
                  child: const Center(
                    child: Text(
                      'Continue',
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreferenceCard(DriverPreferenceOption option, bool isSelected) {
    return Pressable(
      onTap: () {
        setState(() {
          _selectedPreferenceId = option.id;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: isSelected
            ? AppColors.neumorphicDecoration(borderRadius: 12).copyWith(
                border: Border.all(color: AppColors.brandContrast, width: 1.6),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.brandPrimary.withValues(alpha: 0.22),
                    const Color(0xFFF3F6F4),
                  ],
                ),
              )
            : AppColors.neumorphicDecoration(borderRadius: 12),
        child: Row(
          children: [
            // Left Circular Icon
            Container(
              width: 50,
              height: 50,
              decoration: const BoxDecoration(
                color: accentGreen,
                shape: BoxShape.circle,
              ),
              child: Icon(
                option.icon,
                color: primaryDark,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),

            // Middle Title, Subtitle, Price
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.title,
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: primaryDark,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    option.subtitle,
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    option.priceText,
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: primaryDark,
                    ),
                  ),
                ],
              ),
            ),

            // Right Radio Indicator
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? primaryDark : AppColors.border,
                  width: isSelected ? 6 : 2,
                ),
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
