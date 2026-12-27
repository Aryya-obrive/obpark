import 'package:flutter/material.dart';
import 'ParkingLotScreen.dart';
import '../../navigation/NavigationScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/obpark_loader.dart';

class NearbyParkingScreen extends StatefulWidget {
  const NearbyParkingScreen({super.key});

  @override
  State<NearbyParkingScreen> createState() => _NearbyParkingScreenState();
}

class _NearbyParkingScreenState extends State<NearbyParkingScreen> {
  final Set<String> _favoriteSpots = {};

  int _parseHourlyRate(String priceText) {
    final digits = priceText.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(digits) ?? 50;
  }

  // 6 Best Malls / Places in Bengaluru with realistic ratings, prices, and photos
  final List<Map<String, dynamic>> _parkingSpots = [
    {
      'image': 'https://images.unsplash.com/photo-1590674899484-d5640e854abe?auto=format&fit=crop&q=80&w=600',
      'type': 'Car & Bike Parking',
      'rating': 4.9,
      'name': 'Phoenix Marketcity',
      'location': 'Bengaluru, Karnataka',
      'price': '₹60',
      'time': '3 Mins',
      'spots': 45,
    },
    {
      'image': 'https://images.unsplash.com/photo-1573348722427-f1d6819fdf98?auto=format&fit=crop&q=80&w=600',
      'type': 'Car & Bike Parking',
      'rating': 4.8,
      'name': 'Nexus Mall Koramangala',
      'location': 'Bengaluru, Karnataka',
      'price': '₹50',
      'time': '5 Mins',
      'spots': 30,
    },
    {
      'image': 'https://images.unsplash.com/photo-1506521781263-d8422e82f27a?auto=format&fit=crop&q=80&w=600',
      'type': 'Valet & Luxury Parking',
      'rating': 4.9,
      'name': 'UB City Mall',
      'location': 'Bengaluru, Karnataka',
      'price': '₹120',
      'time': '7 Mins',
      'spots': 18,
    },
    {
      'image': 'https://images.unsplash.com/photo-1568605117036-5fe5e7bab0b7?auto=format&fit=crop&q=80&w=600',
      'type': 'Car & Bike Parking',
      'rating': 4.7,
      'name': 'Orion Mall (Brigade Gateway)',
      'location': 'Bengaluru, Karnataka',
      'price': '₹70',
      'time': '4 Mins',
      'spots': 38,
    },
    {
      'image': 'https://images.unsplash.com/photo-1519641471654-76ce0107ad1b?auto=format&fit=crop&q=80&w=600',
      'type': 'Car & Bike Parking',
      'rating': 4.6,
      'name': 'Garuda Mall (MG Road)',
      'location': 'Bengaluru, Karnataka',
      'price': '₹80',
      'time': '8 Mins',
      'spots': 24,
    },
    {
      'image': 'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?auto=format&fit=crop&q=80&w=600',
      'type': 'Car & Bike Parking',
      'rating': 4.8,
      'name': 'VR Bengaluru Mall',
      'location': 'Bengaluru, Karnataka',
      'price': '₹65',
      'time': '6 Mins',
      'spots': 42,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: const CustomBackButton(),
        title: const Text(
          'Nearby Parking',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14.0),
            child: Pressable(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => NavigationScreen(
                      onBackPressed: () => Navigator.pop(context),
                    ),
                  ),
                );
              },
              child: Container(
                width: 40,
                height: 40,
                decoration: AppColors.neumorphicDecoration(isCircle: true),
                child: const Icon(
                  Icons.search_rounded,
                  size: 19,
                  color: AppColors.brandContrast,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _parkingSpots.length,
        itemBuilder: (context, index) {
          final spot = _parkingSpots[index];
          return _buildParkingCard(spot);
        },
      ),
    );
  }

  Widget _buildParkingCard(Map<String, dynamic> spot) {
    final name = spot['name']?.toString() ?? 'OBPARK Hub';
    final rate = _parseHourlyRate(spot['price']?.toString() ?? '50');
    final isFav = _favoriteSpots.contains(name);

    void openLot() {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ParkingLotScreen(
            parkingName: name,
            ratePerHour: rate,
          ),
        ),
      );
    }

    return Pressable(
      onTap: openLot,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: AppColors.neumorphicDecoration(borderRadius: 12),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image with Favorite icon
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          spot['image'],
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                          cacheWidth: 240,
                          filterQuality: FilterQuality.medium,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                color: AppColors.secondarySurface,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.local_parking,
                                size: 36,
                                color: AppColors.brandContrast,
                              ),
                            );
                          },
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const ObparkLoader(compact: true),
                            );
                          },
                        ),
                      ),
                      Positioned(
                        top: 6,
                        right: 6,
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              if (isFav) {
                                _favoriteSpots.remove(name);
                              } else {
                                _favoriteSpots.add(name);
                              }
                            });
                          },
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: AppColors.neumorphicDecoration(
                              isCircle: true,
                            ),
                            child: Icon(
                              isFav ? Icons.favorite : Icons.favorite_border,
                              size: 14,
                              color: isFav
                                  ? AppColors.error
                                  : AppColors.brandContrast,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  // Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.secondarySurface,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.circle,
                                    size: 6,
                                    color: AppColors.success,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    spot['type'],
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                const Icon(
                                  Icons.star,
                                  size: 14,
                                  color: Color(0xFFFFD700),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${spot['rating']}',
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          spot['name'],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              size: 14,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              spot['location'],
                              style: const TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              spot['price'],
                              style: const TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const Text(
                              ' /hr',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.frostedDivider),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.access_time_filled,
                          size: 14,
                          color: AppColors.brandContrast,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          spot['time'],
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Icon(
                          Icons.directions_car,
                          size: 14,
                          color: AppColors.brandContrast,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${spot['spots']} Spots',
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Pressable(
                    onTap: openLot,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 9,
                      ),
                      decoration: AppColors.skeuomorphicCtaDecoration(
                        borderRadius: 10,
                      ),
                      child: const Text(
                        'Book Slot',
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
        ),
      ),
    );
  }
}
