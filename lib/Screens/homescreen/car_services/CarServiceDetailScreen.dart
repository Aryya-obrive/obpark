import 'package:flutter/material.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'SelectServiceScreen.dart';

class CarServiceDetailScreen extends StatelessWidget {
  final String title;

  const CarServiceDetailScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildHeroImage(context),
                  _buildDetailsContainer(),
                ],
              ),
            ),
          ),
          _buildBottomButton(context),
        ],
      ),
    );
  }

  Widget _buildHeroImage(BuildContext context) {
    return SizedBox(
      height: 280,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Placeholder Image
          Container(
            color: Colors.grey.shade300,
            child: const Icon(Icons.car_repair, size: 80, color: Colors.grey),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CustomBackButton(),
                  Container(
                    margin: const EdgeInsets.all(8),
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.map_outlined, color: Color(0xFF00392F), size: 20),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 30, // to be slightly above the overlapping white container
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                '1/12',
                style: TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 12,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsContainer() {
    return Transform.translate(
      offset: const Offset(0, -24), // overlap the image
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              _buildActionRow(),
              const SizedBox(height: 24),
              _buildDivider(),
              const SizedBox(height: 20),
              _buildLocationDetails(),
              const SizedBox(height: 20),
              _buildDivider(),
              const SizedBox(height: 24),
              _buildServicesOffered(),
              const SizedBox(height: 24),
              _buildDivider(),
              const SizedBox(height: 24),
              _buildAboutSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF00392F),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(Icons.star, color: Color(0xFF00A95D), size: 16),
                const SizedBox(width: 4),
                RichText(
                  text: const TextSpan(
                    text: '4.6 ',
                    style: TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00392F),
                    ),
                    children: [
                      TextSpan(
                        text: '(245 Reviews)',
                        style: TextStyle(
                          fontWeight: FontWeight.normal,
                          color: Color(0xFF757575),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                '20% OFF',
                style: TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00A95D),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          'Open 24/7',
          style: TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF00A95D),
          ),
        ),
      ],
    );
  }

  Widget _buildActionRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildActionButton(Icons.phone_outlined, 'Call'),
        _buildActionButton(Icons.directions_outlined, 'Directions'),
        _buildActionButton(Icons.ios_share_outlined, 'Share'),
        _buildActionButton(Icons.bookmark_border, 'Save'),
      ],
    );
  }

  Widget _buildActionButton(IconData icon, String label) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Icon(icon, color: const Color(0xFF00392F), size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF00392F),
          ),
        ),
      ],
    );
  }

  Widget _buildLocationDetails() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.location_on_outlined, color: Color(0xFF757575), size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'Shop No. 5, Marol Naka,\nAndheri East, Mumbai - 400059',
                style: TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF424242),
                  height: 1.4,
                ),
              ),
              SizedBox(height: 8),
              Text(
                '0.8 km away',
                style: TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 12,
                  color: Color(0xFF757575),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildServicesOffered() {
    final services = [
      {'name': 'Service', 'icon': Icons.build_circle_outlined},
      {'name': 'Repair', 'icon': Icons.handyman_outlined},
      {'name': 'AC Service', 'icon': Icons.ac_unit_outlined},
      {'name': 'Battery', 'icon': Icons.battery_charging_full_outlined},
      {'name': 'More', 'icon': Icons.more_horiz},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            Text(
              'Services Offered',
              style: TextStyle(
                fontFamily: 'Microgramma',
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF00392F),
              ),
            ),
            Text(
              'View All',
              style: TextStyle(
                fontFamily: 'Microgramma',
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF00A95D),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: services.map((service) {
              return Padding(
                padding: const EdgeInsets.only(right: 12.0),
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade100),
                      ),
                      child: Icon(service['icon'] as IconData, color: const Color(0xFF00392F), size: 28),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      service['name'] as String,
                      style: const TextStyle(
                        fontFamily: 'Microgramma',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF00392F),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildAboutSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'About',
          style: TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF00392F),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'We provide multi-brand car services with\nexpert technicians and genuine parts.',
          style: TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF424242),
            height: 1.4,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: const [
            Icon(Icons.verified, color: Color(0xFF00A95D), size: 16),
            SizedBox(width: 6),
            Text(
              'Verified',
              style: TextStyle(
                fontFamily: 'Microgramma',
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF00A95D),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 1,
      color: Colors.grey.shade200,
    );
  }

  Widget _buildBottomButton(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.1),
              spreadRadius: 1,
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => SelectServiceScreen(title: title)),
            );
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1A817F), Color(0xFF59D0B5)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: Text(
                'Book Now',
                style: TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
