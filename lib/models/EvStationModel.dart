import 'dart:math';
import 'package:geolocator/geolocator.dart';

class EvStationModel {
  final String name;
  final String address;
  final double distance;
  final double rating;
  final int availableSlots;
  final int totalSlots;
  final String quickPlaceType; // Malls, Commercial, Airports, Hospitals, Hotels, More
  final List<String> connectorTypes; // CCS 2, CHAdeMO, Type 2
  final String chargingSpeed; // AC (3-22 kW), DC Fast (23-99 kW), Ultra Fast (100+ kW)
  final String availability; // Available Now, Bookable
  final double pricePerKwh; // Price in ₹ per kWh
  final double latitude;
  final double longitude;

  EvStationModel({
    required this.name,
    required this.address,
    required this.distance,
    required this.rating,
    required this.availableSlots,
    required this.totalSlots,
    required this.quickPlaceType,
    required this.connectorTypes,
    required this.chargingSpeed,
    required this.availability,
    required this.pricePerKwh,
    required this.latitude,
    required this.longitude,
  });
}

class StationTemplate {
  final String name;
  final String address;
  final String quickPlaceType;
  final List<String> connectorTypes;
  final String chargingSpeed;
  final double pricePerKwh;
  final double rating;
  final int totalSlots;
  final int availableSlots;
  final double radialDistanceKm;
  final double angleDegrees;

  const StationTemplate({
    required this.name,
    required this.address,
    required this.quickPlaceType,
    required this.connectorTypes,
    required this.chargingSpeed,
    required this.pricePerKwh,
    required this.rating,
    required this.totalSlots,
    required this.availableSlots,
    required this.radialDistanceKm,
    required this.angleDegrees,
  });
}

const List<StationTemplate> _realTemplates = [
  // --- MALLS ---
  StationTemplate(
    name: 'Tata Power EZ Charge - Phoenix Marketcity',
    address: 'Basement Parking B2, Phoenix Marketcity Mall',
    quickPlaceType: 'Malls',
    connectorTypes: ['CCS 2', 'Type 2'],
    chargingSpeed: 'DC Fast (23-99 kW)',
    pricePerKwh: 18.5,
    rating: 4.8,
    totalSlots: 6,
    availableSlots: 4,
    radialDistanceKm: 1.2,
    angleDegrees: 35.0,
  ),
  StationTemplate(
    name: 'Jio-bp pulse - Nexus City Mall',
    address: 'Level P1, Multi-level Parking, Nexus Mall',
    quickPlaceType: 'Malls',
    connectorTypes: ['CCS 2', 'CHAdeMO', 'Type 2'],
    chargingSpeed: 'Ultra Fast (100+ kW)',
    pricePerKwh: 21.0,
    rating: 4.7,
    totalSlots: 8,
    availableSlots: 5,
    radialDistanceKm: 2.1,
    angleDegrees: 145.0,
  ),
  StationTemplate(
    name: 'Statiq Fast Charging - Inorbit Mall Hub',
    address: 'Gate 2 EV Zone, Inorbit Mall Ground Area',
    quickPlaceType: 'Malls',
    connectorTypes: ['CCS 2', 'Type 2'],
    chargingSpeed: 'DC Fast (23-99 kW)',
    pricePerKwh: 19.0,
    rating: 4.6,
    totalSlots: 6,
    availableSlots: 3,
    radialDistanceKm: 3.4,
    angleDegrees: 275.0,
  ),
  StationTemplate(
    name: 'ChargeZone Ultra-Fast - Oberoi Galleria',
    address: 'Lower Ground EV Bay, Oberoi Mall Complex',
    quickPlaceType: 'Malls',
    connectorTypes: ['CCS 2', 'Type 2'],
    chargingSpeed: 'Ultra Fast (100+ kW)',
    pricePerKwh: 22.5,
    rating: 4.9,
    totalSlots: 6,
    availableSlots: 4,
    radialDistanceKm: 4.2,
    angleDegrees: 90.0,
  ),

  // --- COMMERCIAL & TECH PARKS ---
  StationTemplate(
    name: 'Tata Power EZ Charge - Cyber City Hub',
    address: 'Tower B Ground Parking, Cyber City Tech Park',
    quickPlaceType: 'Commercial',
    connectorTypes: ['CCS 2', 'Type 2'],
    chargingSpeed: 'DC Fast (23-99 kW)',
    pricePerKwh: 17.5,
    rating: 4.8,
    totalSlots: 8,
    availableSlots: 6,
    radialDistanceKm: 0.9,
    angleDegrees: 210.0,
  ),
  StationTemplate(
    name: 'Zeon Charging Hub - Manyata Embassy Park',
    address: 'Block G, Embassy Business Park Phase 2',
    quickPlaceType: 'Commercial',
    connectorTypes: ['CCS 2', 'CHAdeMO', 'Type 2'],
    chargingSpeed: 'Ultra Fast (100+ kW)',
    pricePerKwh: 20.0,
    rating: 4.9,
    totalSlots: 10,
    availableSlots: 7,
    radialDistanceKm: 2.6,
    angleDegrees: 315.0,
  ),
  StationTemplate(
    name: 'Statiq EV Station - World Trade Center',
    address: 'Brigade Gateway, WTC North Gate EV Bay',
    quickPlaceType: 'Commercial',
    connectorTypes: ['CCS 2', 'Type 2'],
    chargingSpeed: 'DC Fast (23-99 kW)',
    pricePerKwh: 18.0,
    rating: 4.7,
    totalSlots: 6,
    availableSlots: 3,
    radialDistanceKm: 3.8,
    angleDegrees: 60.0,
  ),
  StationTemplate(
    name: 'Kazam Fast Charge - Prestige Tech Cloud',
    address: 'Visitor Parking Zone 3, Prestige Tech Park',
    quickPlaceType: 'Commercial',
    connectorTypes: ['CCS 2', 'Type 2'],
    chargingSpeed: 'DC Fast (23-99 kW)',
    pricePerKwh: 16.5,
    rating: 4.5,
    totalSlots: 6,
    availableSlots: 2,
    radialDistanceKm: 4.9,
    angleDegrees: 185.0,
  ),

  // --- AIRPORTS ---
  StationTemplate(
    name: 'Tata Power EZ Charge - Terminal 2 EV Hub',
    address: 'T2 Multi-Level Car Parking (MLCP) Level 2',
    quickPlaceType: 'Airports',
    connectorTypes: ['CCS 2', 'CHAdeMO', 'Type 2'],
    chargingSpeed: 'Ultra Fast (100+ kW)',
    pricePerKwh: 23.0,
    rating: 4.9,
    totalSlots: 12,
    availableSlots: 8,
    radialDistanceKm: 5.2,
    angleDegrees: 15.0,
  ),
  StationTemplate(
    name: 'Jio-bp pulse - Airport Departure Express',
    address: 'Terminal 1 Departure FastTag Lane Parking',
    quickPlaceType: 'Airports',
    connectorTypes: ['CCS 2', 'Type 2'],
    chargingSpeed: 'Ultra Fast (100+ kW)',
    pricePerKwh: 22.0,
    rating: 4.8,
    totalSlots: 8,
    availableSlots: 5,
    radialDistanceKm: 6.1,
    angleDegrees: 340.0,
  ),
  StationTemplate(
    name: 'ChargeZone - Aerocity Express Terminal',
    address: 'Aerocity Hospitality District Parking Bay 4',
    quickPlaceType: 'Airports',
    connectorTypes: ['CCS 2', 'Type 2'],
    chargingSpeed: 'DC Fast (23-99 kW)',
    pricePerKwh: 20.5,
    rating: 4.7,
    totalSlots: 6,
    availableSlots: 4,
    radialDistanceKm: 7.0,
    angleDegrees: 110.0,
  ),

  // --- HOSPITALS ---
  StationTemplate(
    name: 'Statiq EV Station - Apollo Hospital Campus',
    address: 'Main Building Visitor Parking, Apollo Hospital',
    quickPlaceType: 'Hospitals',
    connectorTypes: ['CCS 2', 'Type 2'],
    chargingSpeed: 'DC Fast (23-99 kW)',
    pricePerKwh: 17.0,
    rating: 4.7,
    totalSlots: 6,
    availableSlots: 4,
    radialDistanceKm: 1.6,
    angleDegrees: 120.0,
  ),
  StationTemplate(
    name: 'Tata Power EZ Charge - Fortis Super Speciality',
    address: 'Fortis Hospital Parking Ground, Emergency Gate',
    quickPlaceType: 'Hospitals',
    connectorTypes: ['CCS 2', 'Type 2'],
    chargingSpeed: 'DC Fast (23-99 kW)',
    pricePerKwh: 18.0,
    rating: 4.6,
    totalSlots: 4,
    availableSlots: 2,
    radialDistanceKm: 2.9,
    angleDegrees: 240.0,
  ),
  StationTemplate(
    name: 'Zeon Fast Charging - Manipal Hospital Hub',
    address: 'Behind Diagnostic Block, Manipal Hospital',
    quickPlaceType: 'Hospitals',
    connectorTypes: ['CCS 2', 'Type 2'],
    chargingSpeed: 'Ultra Fast (100+ kW)',
    pricePerKwh: 19.5,
    rating: 4.8,
    totalSlots: 6,
    availableSlots: 5,
    radialDistanceKm: 3.6,
    angleDegrees: 300.0,
  ),
  StationTemplate(
    name: 'Kazam EV - Max Healthcare Center',
    address: 'Max Hospital Complex North Wing Parking',
    quickPlaceType: 'Hospitals',
    connectorTypes: ['CCS 2', 'Type 2'],
    chargingSpeed: 'AC (3-22 kW)',
    pricePerKwh: 15.0,
    rating: 4.5,
    totalSlots: 4,
    availableSlots: 3,
    radialDistanceKm: 4.5,
    angleDegrees: 75.0,
  ),

  // --- HOTELS & OTHERS ---
  StationTemplate(
    name: 'Tata Power EZ Charge - Taj Luxury Hotel',
    address: 'Portico Valet EV Station, Taj Hotels',
    quickPlaceType: 'Hotels',
    connectorTypes: ['CCS 2', 'Type 2'],
    chargingSpeed: 'DC Fast (23-99 kW)',
    pricePerKwh: 20.0,
    rating: 4.9,
    totalSlots: 6,
    availableSlots: 4,
    radialDistanceKm: 1.8,
    angleDegrees: 160.0,
  ),
  StationTemplate(
    name: 'ChargeZone - JW Marriott Executive Bay',
    address: 'Underground Executive Parking, JW Marriott',
    quickPlaceType: 'Hotels',
    connectorTypes: ['CCS 2', 'Type 2'],
    chargingSpeed: 'Ultra Fast (100+ kW)',
    pricePerKwh: 24.0,
    rating: 5.0,
    totalSlots: 6,
    availableSlots: 5,
    radialDistanceKm: 3.1,
    angleDegrees: 20.0,
  ),
  StationTemplate(
    name: 'Ather Grid & Statiq - Highway Oasis Hub',
    address: 'National Highway Service Plaza, EV Station 1',
    quickPlaceType: 'More',
    connectorTypes: ['CCS 2', 'CHAdeMO', 'Type 2'],
    chargingSpeed: 'Ultra Fast (100+ kW)',
    pricePerKwh: 19.0,
    rating: 4.6,
    totalSlots: 8,
    availableSlots: 6,
    radialDistanceKm: 4.8,
    angleDegrees: 220.0,
  ),
  StationTemplate(
    name: 'Jio-bp pulse - Indian Oil Fuel & EV Plaza',
    address: 'Main Ring Road Fuel Station & EV Station',
    quickPlaceType: 'More',
    connectorTypes: ['CCS 2', 'Type 2'],
    chargingSpeed: 'DC Fast (23-99 kW)',
    pricePerKwh: 17.5,
    rating: 4.7,
    totalSlots: 6,
    availableSlots: 3,
    radialDistanceKm: 2.4,
    angleDegrees: 80.0,
  ),
];

/// Generates realistic EV stations scattered naturally around the user's GPS position
List<EvStationModel> getRealEvStations({double? userLat, double? userLng}) {
  final double centerLat = userLat ?? 12.9352;
  final double centerLng = userLng ?? 77.6245;

  List<EvStationModel> list = [];

  for (var t in _realTemplates) {
    // Convert radial distance & angle to realistic (lat, lng) offset
    final double rad = t.angleDegrees * (pi / 180.0);
    // 1 deg latitude ~ 111.0 km
    final double dLat = (t.radialDistanceKm / 111.0) * cos(rad);
    // 1 deg longitude ~ 111.0 * cos(lat) km
    final double dLng = (t.radialDistanceKm / (111.0 * cos(centerLat * pi / 180.0))) * sin(rad);

    final double stationLat = centerLat + dLat;
    final double stationLng = centerLng + dLng;

    double actualDistance = t.radialDistanceKm;
    if (userLat != null && userLng != null) {
      actualDistance = Geolocator.distanceBetween(userLat, userLng, stationLat, stationLng) / 1000.0;
    }

    list.add(EvStationModel(
      name: t.name,
      address: t.address,
      distance: double.parse(actualDistance.toStringAsFixed(1)),
      rating: t.rating,
      availableSlots: t.availableSlots,
      totalSlots: t.totalSlots,
      quickPlaceType: t.quickPlaceType,
      connectorTypes: t.connectorTypes,
      chargingSpeed: t.chargingSpeed,
      availability: t.availableSlots > 0 ? 'Available Now' : 'Bookable',
      pricePerKwh: t.pricePerKwh,
      latitude: stationLat,
      longitude: stationLng,
    ));
  }

  // Sort primarily by distance
  list.sort((a, b) => a.distance.compareTo(b.distance));
  return list;
}

List<EvStationModel> mockEvStations = getRealEvStations();
