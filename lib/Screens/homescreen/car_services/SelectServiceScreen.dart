import 'package:flutter/material.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'CarServiceBookingDetailsScreen.dart';

class SelectServiceScreen extends StatefulWidget {
  final String title;

  const SelectServiceScreen({super.key, required this.title});

  @override
  State<SelectServiceScreen> createState() => _SelectServiceScreenState();
}

class _SelectServiceScreenState extends State<SelectServiceScreen> {
  int _selectedCategoryIndex = 0;
  
  final List<String> _categories = ['Popular', 'Service', 'Repair', 'AC', 'More'];
  
  final List<Map<String, dynamic>> _services = [
    {
      'title': 'Full Car Service',
      'subtitle': 'Complete car checkup',
      'price': '₹1,499',
      'icon': Icons.car_repair,
      'isSelected': false,
    },
    {
      'title': 'Car Wash (Exterior)',
      'subtitle': 'High pressure wash',
      'price': '₹299',
      'icon': Icons.local_car_wash,
      'isSelected': false,
    },
    {
      'title': 'AC Service',
      'subtitle': 'AC gas, cleaning & check',
      'price': '₹899',
      'icon': Icons.ac_unit,
      'isSelected': false,
    },
    {
      'title': 'Wheel Alignment',
      'subtitle': 'Improve driving & safety',
      'price': '₹699',
      'icon': Icons.tire_repair,
      'isSelected': false,
    },
    {
      'title': 'Battery Check',
      'subtitle': 'Check battery health',
      'price': '₹199',
      'icon': Icons.battery_charging_full,
      'isSelected': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF00392F),
        elevation: 0,
        leading: const CustomBackButton(),
        title: const Text(
          'Select Service',
          style: TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 18,
            color: Colors.white,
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
              color: Color(0xFF00392F),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
          ),
          Column(
            children: [
              const SizedBox(height: 16),
              _buildCategories(),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 80),
                      const Text(
                        'Popular Services',
                        style: TextStyle(
                          fontFamily: 'Microgramma',
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF00392F),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ..._services.asMap().entries.map((entry) {
                        return _buildServiceItem(entry.key, entry.value);
                      }),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              _buildBottomSection(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: _categories.asMap().entries.map((entry) {
          int idx = entry.key;
          String label = entry.value;
          bool isSelected = idx == _selectedCategoryIndex;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedCategoryIndex = idx;
              });
            },
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : const Color(0x26FFFFFF),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: isSelected ? Colors.white : Colors.white24),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? const Color(0xFF00392F) : Colors.white,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildServiceItem(int index, Map<String, dynamic> service) {
    bool isSelected = service['isSelected'];
    return GestureDetector(
      onTap: () {
        setState(() {
          _services[index]['isSelected'] = !isSelected;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF1F8F5) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? const Color(0xFF00A95D).withValues(alpha: 0.5) : Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Icon(service['icon'], color: const Color(0xFF00392F), size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service['title'],
                    style: const TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00392F),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    service['subtitle'],
                    style: const TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 11,
                      color: Color(0xFF757575),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              service['price'],
              style: const TextStyle(
                fontFamily: 'Microgramma',
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF00392F),
              ),
            ),
            const SizedBox(width: 16),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF00392F) : Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: isSelected ? const Color(0xFF00392F) : Colors.grey.shade300),
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.white, size: 16)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomSection() {
    bool hasSelection = _services.any((s) => s['isSelected'] == true);

    return Column(
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F5E9), // Light green background
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Applied Offer',
                      style: TextStyle(
                        fontFamily: 'Microgramma',
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF00392F),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '20% OFF up to ₹500',
                      style: TextStyle(
                        fontFamily: 'Microgramma',
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF00392F),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SafeArea(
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
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      _showSummaryBottomSheet();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child: Text(
                          'View Summary',
                          style: TextStyle(
                            fontFamily: 'Microgramma',
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF00392F),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: GestureDetector(
                    onTap: hasSelection ? () {
                      List<Map<String, dynamic>> selected = _services.where((s) => s['isSelected'] == true).toList();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CarServiceBookingDetailsScreen(
                            shopTitle: widget.title,
                            selectedServices: selected,
                          ),
                        ),
                      );
                    } : null,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        gradient: hasSelection
                            ? const LinearGradient(
                                colors: [Color(0xFF1A817F), Color(0xFF59D0B5)],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              )
                            : null,
                        color: hasSelection ? null : Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child: Text(
                          'Continue',
                          style: TextStyle(
                            fontFamily: 'Microgramma',
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showSummaryBottomSheet() {
    List<Map<String, dynamic>> selected = _services.where((s) => s['isSelected'] == true).toList();
    int totalAmount = 0;
    for (var service in selected) {
      String priceString = service['price'].replaceAll('₹', '').replaceAll(',', '');
      totalAmount += int.tryParse(priceString) ?? 0;
    }
    String formattedTotal = '₹${totalAmount.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Summary - ${widget.title}',
                style: const TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00392F),
                ),
              ),
              const SizedBox(height: 16),
              if (selected.isEmpty)
                const Text(
                  'No services selected yet.',
                  style: TextStyle(fontFamily: 'Microgramma', color: Colors.grey),
                )
              else
                ...selected.map((service) => Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(service['title'], style: const TextStyle(fontFamily: 'Microgramma')),
                      Text(service['price'], style: const TextStyle(fontFamily: 'Microgramma', fontWeight: FontWeight.bold)),
                    ],
                  ),
                )),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(fontFamily: 'Microgramma', fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    formattedTotal,
                    style: const TextStyle(fontFamily: 'Microgramma', fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF00392F)),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}
