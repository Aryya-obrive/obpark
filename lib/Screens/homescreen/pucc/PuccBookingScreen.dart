import 'package:flutter/material.dart';
import 'PuccDocumentScreen.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class PuccBookingScreen extends StatefulWidget {
  final String vehicleNumber;
  const PuccBookingScreen({super.key, required this.vehicleNumber});

  @override
  State<PuccBookingScreen> createState() => _PuccBookingScreenState();
}

class _PuccBookingScreenState extends State<PuccBookingScreen> {
  int selectedCenterIndex = 0;
  int selectedDateIndex = 0;
  int selectedTimeIndex = 0;

  final List<Map<String, dynamic>> centers = [
    {'name': 'Green Drive PUC Center', 'distance': '1.2 km away', 'rating': '4.7 (230)', 'price': '₹60'},
    {'name': 'Eco Check PUC Center', 'distance': '2.4 km away', 'rating': '4.5 (180)', 'price': '₹60'},
    {'name': 'Clean Air PUC Center', 'distance': '3.7 km away', 'rating': '4.6 (210)', 'price': '₹60'},
  ];

  late List<Map<String, String>> dates;

  @override
  void initState() {
    super.initState();
    _generateDates();
  }

  void _generateDates() {
    dates = [];
    final now = DateTime.now();
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    for (int i = 0; i < 4; i++) {
      final date = now.add(Duration(days: i));
      String dayStr = i == 0 ? 'Today' : weekdays[date.weekday - 1];
      String dateStr = '${date.day} ${months[date.month - 1]}';
      dates.add({'day': dayStr, 'date': dateStr});
    }
  }
  final List<String> times = [
    '09:00 AM', '11:00 AM', '01:00 PM', '03:00 PM', '05:00 PM', '07:00 PM'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Dark Green Header Background
          Container(
            height: 250,
            decoration: const BoxDecoration(
              color: AppColors.brandPrimary,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // App Bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CustomBackButton(),
                        const Text(
                          'PUC Certificate',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            color: AppColors.brandContrast,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        CircleAvatar(
                          backgroundColor: Colors.white,
                          radius: 20,
                          child: const Icon(Icons.headset_mic_outlined, color: Colors.black, size: 20),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Subtitle
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.star, color: AppColors.brandContrast, size: 12),
                      const SizedBox(width: 8),
                      const Text(
                        'PUC MADE EASY  •  DONE RIGHT',
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          color: AppColors.brandContrast,
                          fontSize: 10,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.star, color: AppColors.brandContrast, size: 12),
                    ],
                  ),
                  const SizedBox(height: 30),
                  
                  // Main Card
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Center(
                          child: Text(
                            'Select PUC Center',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        
                        // Centers List
                        ...List.generate(centers.length, (index) {
                          return _buildCenterOption(index);
                        }),
                        
                        const SizedBox(height: 20),
                        
                        // Select Date
                        const Text(
                          'Select Date',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(dates.length, (index) {
                            return _buildDateOption(index);
                          }),
                        ),
                        
                        const SizedBox(height: 25),
                        
                        // Select Time Slot
                        const Text(
                          'Select Time Slot',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: List.generate(times.length, (index) {
                            return _buildTimeOption(index);
                          }),
                        ),
                        
                        const SizedBox(height: 30),
                        
                        // Continue Button
                        SizedBox(
                          width: double.infinity,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppColors.brandPrimary, AppColors.brandPrimary],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ElevatedButton(
                              onPressed: () {
                                String selectedPrice = centers[selectedCenterIndex]['price'];
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => PuccDocumentScreen(amount: selectedPrice, vehicleNumber: widget.vehicleNumber),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'Continue',
                                style: TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  color: AppColors.brandContrast,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCenterOption(int index) {
    bool isSelected = selectedCenterIndex == index;
    var center = centers[index];
    
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedCenterIndex = index;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.brandPrimary : Colors.grey.shade200,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
              color: isSelected ? AppColors.brandPrimary : Colors.grey.shade400,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    center['name'],
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    center['distance'],
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.orange, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        center['rating'],
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Text(
              center['price'],
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateOption(int index) {
    bool isSelected = selectedDateIndex == index;
    var date = dates[index];
    
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedDateIndex = index;
        });
      },
      child: Container(
        width: 65,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.brandPrimary : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppColors.brandPrimary : Colors.grey.shade200,
          ),
        ),
        child: Column(
          children: [
            Text(
              date['day']!,
              style: TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 12,
                color: isSelected ? AppColors.brandContrast : Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              date['date']!,
              style: TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 10,
                color: isSelected ? AppColors.brandContrast : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeOption(int index) {
    bool isSelected = selectedTimeIndex == index;
    String time = times[index];
    
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedTimeIndex = index;
        });
      },
      child: Container(
        width: (MediaQuery.of(context).size.width - 40 - 40 - 10) / 2, // 2 columns with spacing
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.brandPrimary : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppColors.brandPrimary : Colors.grey.shade200,
          ),
        ),
        child: Center(
          child: Text(
            time,
            style: TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 12,
              color: isSelected ? AppColors.brandContrast : Colors.black87,
            ),
          ),
        ),
      ),
    );
  }
}
