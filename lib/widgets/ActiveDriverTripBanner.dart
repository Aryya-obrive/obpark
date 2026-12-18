import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ob_park/Screens/homescreen/book_driver/BookDriverFindingScreen.dart';
import 'package:ob_park/Screens/homescreen/book_driver/BookDriverPreferenceScreen.dart';
import 'package:ob_park/Screens/homescreen/book_driver/BookDriverTrackDriverScreen.dart';
import 'package:ob_park/Screens/homescreen/book_driver/BookDriverTripCompletedScreen.dart';
import 'package:ob_park/Screens/homescreen/book_mechanic/BookMechanicAssignedScreen.dart';
import 'package:ob_park/Screens/homescreen/book_mechanic/BookMechanicCompletedScreen.dart';
import 'package:ob_park/Screens/homescreen/book_mechanic/BookMechanicFindingScreen.dart';
import 'package:ob_park/Screens/homescreen/book_mechanic/BookMechanicServiceInProgressScreen.dart';
import 'package:ob_park/data/services/active_driver_trip_store.dart';
import 'package:ob_park/data/services/driver_booking_service.dart';
import 'package:ob_park/widgets/DriverAvatar.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class ActiveDriverTripBanner extends StatefulWidget {
  const ActiveDriverTripBanner({super.key});

  @override
  State<ActiveDriverTripBanner> createState() => _ActiveDriverTripBannerState();
}

class _ActiveDriverTripBannerState extends State<ActiveDriverTripBanner> {
  final DriverBookingService _bookingService = DriverBookingService();
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) => _syncTrip());
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _syncTrip() async {
    final trip = ActiveDriverTripStore.instance.activeTrip.value;
    if (trip == null || !mounted) return;
    try {
      final latest = await _bookingService.getBookingById(trip.bookingId);
      if (!mounted) return;
      ActiveDriverTripStore.instance.updateFromBooking(latest);
    } catch (_) {}
  }

  String _statusHeadline(ActiveDriverTrip trip) {
    final isMechanic = trip.serviceType.toUpperCase() == 'MECHANIC';
    switch (trip.status.toUpperCase()) {
      case 'PENDING':
        return isMechanic
            ? 'Searching for nearby mechanic...'
            : 'Searching for nearby driver...';
      case 'ARRIVED':
        return trip.startOtp != null
            ? '${isMechanic ? 'Mechanic' : 'Driver'} arrived • OTP ${trip.startOtp}'
            : '${isMechanic ? 'Mechanic' : 'Driver'} has arrived at pickup';
      case 'IN_PROGRESS':
        return isMechanic
            ? 'Repair in progress'
            : 'Trip in progress to drop-off';
      case 'COMPLETED':
        return isMechanic
            ? 'Service completed • Tap to view'
            : 'Trip completed • Tap to rate driver';
      default:
        return trip.startOtp != null
            ? '${isMechanic ? 'Mechanic' : 'Driver'} on the way • OTP ${trip.startOtp}'
            : '${isMechanic ? 'Mechanic' : 'Driver'} is on the way';
    }
  }

  DriverPreferenceOption _resolvePreference(ActiveDriverTrip trip) {
    if (trip.driverPreference is DriverPreferenceOption) {
      return trip.driverPreference as DriverPreferenceOption;
    }
    return DriverPreferenceOption(
      id: trip.preferenceId,
      title: trip.preferenceTitle,
      subtitle: trip.preferenceSubtitle,
      priceText: trip.preferencePriceText,
      icon: Icons.directions_car,
    );
  }

  void _openTrip(ActiveDriverTrip trip) {
    final status = trip.status.toUpperCase();
    if (trip.serviceType.toUpperCase() == 'MECHANIC') {
      final serviceTitle = trip.preferenceTitle.isNotEmpty
          ? trip.preferenceTitle
          : 'Mechanic Service';
      final regNo = trip.preferenceSubtitle.isNotEmpty
          ? trip.preferenceSubtitle
          : 'Your Vehicle';
      if (status == 'PENDING') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BookMechanicFindingScreen(
              serviceTitle: serviceTitle,
              registrationNumber: regNo,
              locationType: trip.pickupLocation,
              pickupAddress: trip.pickupLocation,
              pickupLat: trip.pickupLat,
              pickupLng: trip.pickupLng,
              existingBookingId: trip.bookingId,
              existingStartOtp: trip.startOtp,
            ),
          ),
        );
        return;
      }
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
        return;
      }
      if (status == 'COMPLETED') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BookMechanicCompletedScreen(
              serviceTitle: serviceTitle,
              bookingId: trip.bookingId,
            ),
          ),
        );
        return;
      }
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
      return;
    }

    final pref = _resolvePreference(trip);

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
      return;
    }

    if (status == 'COMPLETED') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => BookDriverTripCompletedScreen(
            driverPreference: pref,
            pickupLocation: trip.pickupLocation,
            dropoffLocation: trip.dropoffLocation,
            tripType: trip.tripType,
            bookingId: trip.bookingId,
            bookingCode: trip.bookingCode,
            driverName: trip.driverName,
            estimatedFare: trip.estimatedFare,
          ),
        ),
      );
      return;
    }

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

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ActiveDriverTrip?>(
      valueListenable: ActiveDriverTripStore.instance.activeTrip,
      builder: (context, trip, _) {
        if (trip == null) return const SizedBox.shrink();
        final isMechanic = trip.serviceType.toUpperCase() == 'MECHANIC';
        final driverLabel =
            (trip.driverName != null && trip.driverName!.trim().isNotEmpty)
                ? trip.driverName!.trim()
                : (isMechanic ? 'OBCREW Mechanic' : 'OBCREW Driver');

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _openTrip(trip),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border, width: 1.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.10),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  (trip.driverPhotoUrl != null &&
                          trip.driverPhotoUrl!.trim().isNotEmpty)
                      ? DriverAvatar(
                          photoUrl: trip.driverPhotoUrl,
                          driverName: trip.driverName,
                          size: 38,
                          backgroundColor: AppColors.secondarySurface,
                          borderColor: AppColors.brandContrast,
                          iconColor: AppColors.brandContrast,
                          borderWidth: 1.2,
                        )
                      : Container(
                          width: 38,
                          height: 38,
                          decoration: const BoxDecoration(
                            color: AppColors.secondarySurface,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isMechanic
                                ? Icons.engineering_rounded
                                : Icons.directions_car_rounded,
                            color: AppColors.brandContrast,
                            size: 20,
                          ),
                        ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: AppColors.success,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                _statusHeadline(trip),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$driverLabel${trip.bookingCode != null ? ' • ${trip.bookingCode}' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 10.5,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.brandPrimary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          trip.status.toUpperCase() == 'COMPLETED'
                              ? 'Rate'
                              : 'Track',
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brandContrast,
                          ),
                        ),
                        const SizedBox(width: 3),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 10,
                          color: AppColors.brandContrast,
                        ),
                      ],
                    ),
                  ),
                  if (trip.status.toUpperCase() == 'PENDING') ...[
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () async {
                        try {
                          await _bookingService.cancelBooking(
                            trip.bookingId,
                            'Cancelled by customer',
                          );
                        } catch (_) {}
                        ActiveDriverTripStore.instance.clear();
                      },
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: AppColors.secondarySurface,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          color: AppColors.textSecondary,
                          size: 15,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
