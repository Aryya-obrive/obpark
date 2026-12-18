import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'CarServiceDetailScreen.dart';
import 'CarServicesFilterScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class FilteredCarServicesScreen extends StatefulWidget {
  const FilteredCarServicesScreen({super.key});

  @override
  State<FilteredCarServicesScreen> createState() => _FilteredCarServicesScreenState();
}

class _FilteredCarServicesScreenState extends State<FilteredCarServicesScreen> {
  bool _openNowSelected = true;
  bool _topRatedSelected = false;
  String _sortBy = 'Recommended';

  final List<Map<String, dynamic>> _services = [
    {
      'title': 'QuickFix Auto Care',
      'discount': '20% OFF',
      'rating': 4.6,
      'reviews': 246,
      'openStatus': 'Open 24/7',
      'distance': '0.8 km',
      'location': 'Marol, Mumbai',
      'tags': ['Service', 'Repair', 'AC Service'],
      'price': 499,
    },
    {
      'title': 'Pitstop Car Service',
      'discount': '10% OFF',
      'rating': 4.4,
      'reviews': 189,
      'openStatus': 'Closes 8 PM',
      'distance': '1.2 km',
      'location': 'Andheri East',
      'tags': ['Service', 'Car Wash', 'Repairs'],
      'price': 599,
    },
    {
      'title': 'Sparkle Car Wash',
      'discount': '15% OFF',
      'rating': 4.3,
      'reviews': 126,
      'openStatus': 'Closed Now',
      'distance': '1.5 km',
      'location': 'Andheri East',
      'tags': ['Car Wash', 'Interior', 'Detailing'],
      'price': 299,
    },
    {
      'title': 'AutoTech Repairs',
      'discount': null,
      'rating': 4.8,
      'reviews': 312,
      'openStatus': 'Open 24/7',
      'distance': '1.8 km',
      'location': 'Jogeshwari East',
      'tags': ['Repair', 'AC Service', 'Battery'],
      'price': 699,
    },
    {
      'title': 'Elite Detailing Hub',
      'discount': '25% OFF',
      'rating': 4.9,
      'reviews': 450,
      'openStatus': 'Open 10 AM - 7 PM',
      'distance': '2.5 km',
      'location': 'Powai',
      'tags': ['Detailing', 'Car Wash'],
      'price': 999,
    },
  ];

  List<Map<String, dynamic>> get _filteredServices {
    var list = _services.toList();
    if (_openNowSelected) {
      list = list.where((s) => s['openStatus'].toString().contains('Open') || s['openStatus'].toString().contains('Closes')).toList();
    }
    if (_topRatedSelected) {
      list = list.where((s) => (s['rating'] as double) >= 4.5).toList();
    }
    
    if (_sortBy == 'Rating') {
      list.sort((a, b) => (b['rating'] as double).compareTo(a['rating'] as double));
    } else if (_sortBy == 'Price') {
      list.sort((a, b) => (a['price'] as int).compareTo(b['price'] as int));
    } else if (_sortBy == 'Distance') {
      list.sort((a, b) => (a['distance'] as String).compareTo(b['distance'] as String));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.brandPrimary,
        elevation: 0,
        leading: const CustomBackButton(),
        systemOverlayStyle: SystemUiOverlayStyle.light,
        title: const Text(
          'Services Near You',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 18,
            color: AppColors.brandContrast,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Background Header Card (Matches EvStationFinderScreen style)
          Container(
            height: 140,
            decoration: const BoxDecoration(
              color: AppColors.brandPrimary,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
          ),
          Column(
            children: [
              const SizedBox(height: 12),
              _buildLocationHeader(),
              const SizedBox(height: 12),
              _buildFilterBar(),
              const SizedBox(height: 16),
              Expanded(
                child: _filteredServices.isEmpty
                    ? const Center(
                        child: Text(
                          'No services found.',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(top: 8, bottom: 24),
                        itemCount: _filteredServices.length,
                        itemBuilder: (context, index) {
                          return _buildServiceCard(_filteredServices[index]);
                        },
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLocationHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Row(
        children: [
          const Icon(Icons.location_on_outlined, color: AppColors.brandContrast, size: 18),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Marol, Andheri East, Mumbai',
              style: TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 12,
                color: AppColors.brandContrast,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
            },
            child: Text(
              'Change',
              style: TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.brandContrast.withValues(alpha: 0.9),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Row(
        children: [
          _buildFilterChip('Filters', icon: Icons.tune, hasDropdown: true),
          const SizedBox(width: 12),
          _buildSortByChip(),
          const SizedBox(width: 12),
          _buildFilterChip('Open Now', isSelected: _openNowSelected),
          const SizedBox(width: 12),
          _buildFilterChip('Top Rated', isSelected: _topRatedSelected),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, {IconData? icon, bool hasDropdown = false, bool isSelected = false}) {
    return GestureDetector(
      onTap: () {
        if (label == 'Filters') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const CarServicesFilterScreen()),
          );
        } else if (label == 'Open Now') {
          setState(() {
            _openNowSelected = !_openNowSelected;
          });
        } else if (label == 'Top Rated') {
          setState(() {
            _topRatedSelected = !_topRatedSelected;
          });
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: isSelected ? AppColors.success : Colors.grey.shade300),
          borderRadius: BorderRadius.circular(20),
        ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: isSelected ? AppColors.success : AppColors.textPrimary),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? AppColors.success : AppColors.textPrimary,
            ),
          ),
          if (hasDropdown) ...[
            const SizedBox(width: 6),
            Icon(Icons.keyboard_arrow_down, size: 16, color: isSelected ? AppColors.success : AppColors.textPrimary),
          ],
        ],
      ),
      ),
    );
  }

  Widget _buildSortByChip() {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(20),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _sortBy,
          isDense: true,
          icon: const Padding(
            padding: EdgeInsets.only(left: 6.0),
            child: Icon(Icons.keyboard_arrow_down, size: 16, color: AppColors.textPrimary),
          ),
          style: const TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
          onChanged: (String? newValue) {
            if (newValue != null) {
              setState(() {
                _sortBy = newValue;
              });
            }
          },
          items: <String>['Recommended', 'Distance', 'Rating', 'Price']
              .map<DropdownMenuItem<String>>((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text('Sort by: $value'),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildServiceCard(Map<String, dynamic> data) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => CarServiceDetailScreen(title: data['title'])),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Placeholder
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: const Center(
                child: Icon(Icons.car_repair, size: 40, color: Colors.grey),
              ),
            ),
            const SizedBox(width: 16),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          data['title'],
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (data['discount'] != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.secondarySurface,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            data['discount'],
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppColors.success,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 14, color: Colors.amber),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${data['rating']} (${data['reviews']}) • ${data['openStatus']}',
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${data['distance']} • ${data['location']}',
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: (data['tags'] as List<String>).map((tag) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          tag,
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 9,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      RichText(
                        text: TextSpan(
                          text: 'Starting ',
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                          children: [
                            TextSpan(
                              text: '₹${data['price']}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.success,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.bookmark_border, size: 20, color: Colors.grey),
                    ],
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
