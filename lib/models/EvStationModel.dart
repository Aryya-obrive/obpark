import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../services/google_maps_service.dart';

class EvStationModel {
  final String placeId;
  final String name;
  final String address;
  final double distance;
  final double rating;
  final bool isOpen;
  final int? availableSlots;
  final int? totalSlots;
  final String quickPlaceType;
  final List<String> connectorTypes;
  final List<EvConnectorInfo> evConnectors;
  final String chargingSpeed;
  final double? maxPowerKw;
  final String availability;
  final double? pricePerKwh;
  final double latitude;
  final double longitude;

  const EvStationModel({
    this.placeId = '',
    required this.name,
    required this.address,
    required this.distance,
    required this.rating,
    this.isOpen = true,
    this.availableSlots,
    this.totalSlots,
    required this.quickPlaceType,
    required this.connectorTypes,
    this.evConnectors = const [],
    required this.chargingSpeed,
    this.maxPowerKw,
    required this.availability,
    this.pricePerKwh,
    required this.latitude,
    required this.longitude,
  });

  String get slotsLabel {
    if (availableSlots != null && totalSlots != null && totalSlots! > 0) {
      return '$availableSlots/$totalSlots Slots Free';
    }
    if (totalSlots != null && totalSlots! > 0) {
      return '$totalSlots Chargers';
    }
    return isOpen ? 'Open Now' : 'Closed';
  }

  String get tariffLabel =>
      pricePerKwh != null ? '₹${pricePerKwh!.toStringAsFixed(2)}/kWh' : 'Per station tariff';

  String get powerSummaryLabel {
    if (maxPowerKw != null && maxPowerKw! > 0) {
      return '$chargingSpeed • ${maxPowerKw!.toStringAsFixed(0)} kW';
    }
    return chargingSpeed;
  }

  NearbyPlace toNearbyPlace() {
    return NearbyPlace(
      placeId: placeId.isNotEmpty ? placeId : name,
      name: name,
      address: address,
      location: LatLng(latitude, longitude),
      rating: rating > 0 ? rating : null,
      isOpen: isOpen,
      types: const ['electric_vehicle_charging_station'],
      connectorCount: totalSlots,
      evConnectors: evConnectors,
    );
  }

  factory EvStationModel.fromNearbyPlace(
    NearbyPlace place, {
    double? userLat,
    double? userLng,
    String quickPlaceType = 'All',
  }) {
    final distanceKm = (userLat != null && userLng != null)
        ? double.parse(
            (Geolocator.distanceBetween(
                      userLat,
                      userLng,
                      place.location.latitude,
                      place.location.longitude,
                    ) /
                    1000)
                .toStringAsFixed(1),
          )
        : 0.0;

    final connectors = place.evConnectors;
    final connectorLabels = connectors
        .map((c) => c.displayType)
        .where((s) => s.isNotEmpty)
        .toSet()
        .toList();

    double? maxKw;
    int? sumCount;
    int? sumAvail;
    for (final c in connectors) {
      if (c.maxChargeRateKw != null &&
          (maxKw == null || c.maxChargeRateKw! > maxKw)) {
        maxKw = c.maxChargeRateKw;
      }
      if (c.count != null) {
        sumCount = (sumCount ?? 0) + c.count!;
      }
      if (c.availableCount != null) {
        sumAvail = (sumAvail ?? 0) + c.availableCount!;
      }
    }

    final resolvedTotal = place.connectorCount ?? sumCount;
    final String speedLabel;
    if (maxKw != null && maxKw >= 100) {
      speedLabel = 'Ultra Fast (100+ kW)';
    } else if (maxKw != null && maxKw >= 23) {
      speedLabel = 'DC Fast (23-99 kW)';
    } else if (maxKw != null && maxKw > 0) {
      speedLabel = 'AC (3-22 kW)';
    } else {
      speedLabel = 'Standard EV Charger';
    }

    final String inferredType;
    if (quickPlaceType != 'All') {
      inferredType = quickPlaceType;
    } else {
      final hay = '${place.name} ${place.address}'.toLowerCase();
      if (hay.contains('mall') || hay.contains('plaza') || hay.contains('marketcity')) {
        inferredType = 'Malls';
      } else if (hay.contains('airport') || hay.contains('terminal')) {
        inferredType = 'Airports';
      } else if (hay.contains('hospital') || hay.contains('clinic')) {
        inferredType = 'Hospitals';
      } else if (hay.contains('hotel') || hay.contains('resort')) {
        inferredType = 'Hotels';
      } else if (hay.contains('tech') || hay.contains('park') || hay.contains('tower')) {
        inferredType = 'Commercial';
      } else {
        inferredType = 'Station';
      }
    }

    return EvStationModel(
      placeId: place.placeId,
      name: place.name,
      address: place.address.isNotEmpty ? place.address : 'Address via Google Maps',
      distance: distanceKm,
      rating: place.rating ?? 0.0,
      isOpen: place.isOpen,
      availableSlots: sumAvail,
      totalSlots: resolvedTotal,
      quickPlaceType: inferredType,
      connectorTypes: connectorLabels,
      evConnectors: connectors,
      chargingSpeed: speedLabel,
      maxPowerKw: maxKw,
      availability: place.isOpen ? 'Available Now' : 'Closed',
      pricePerKwh: null,
      latitude: place.location.latitude,
      longitude: place.location.longitude,
    );
  }
}
