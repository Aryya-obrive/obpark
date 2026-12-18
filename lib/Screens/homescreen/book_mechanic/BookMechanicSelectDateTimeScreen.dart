import 'package:flutter/material.dart';
import 'package:ob_park/data/services/mechanic_service.dart';
import 'BookMechanicBookingSummaryScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class DateSlotData {
  final DateTime date;
  final String dayName;
  final String dayNumber;
  final String monthName;

  DateSlotData({
    required this.date,
    required this.dayName,
    required this.dayNumber,
    required this.monthName,
  });
}

class BookMechanicSelectDateTimeScreen extends StatefulWidget {
  final String serviceTitle;
  final String registrationNumber;
  final String locationType;
  final String vehicleName;
  final String kmDriven;
  final String? pickupAddress;
  final double? pickupLat;
  final double? pickupLng;
  final MechanicIssueSymptom? issueSymptom;
  final String? customerProblemDesc;
  final List<String>? problemMediaUrls;

  const BookMechanicSelectDateTimeScreen({
    super.key,
    this.serviceTitle = 'Mechanic Service',
    this.registrationNumber = 'KA 05 AB 1234',
    this.locationType = 'Home',
    this.vehicleName = 'Honda City',
    this.kmDriven = '45,000 km',
    this.pickupAddress,
    this.pickupLat,
    this.pickupLng,
    this.issueSymptom,
    this.customerProblemDesc,
    this.problemMediaUrls,
  });

  @override
  State<BookMechanicSelectDateTimeScreen> createState() =>
      _BookMechanicSelectDateTimeScreenState();
}

class _BookMechanicSelectDateTimeScreenState
    extends State<BookMechanicSelectDateTimeScreen> {
  static const Color primaryDark = AppColors.textPrimary;

  static const List<String> _dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const List<String> _monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  late List<DateSlotData> _dateSlots;
  late int _selectedDateIndex;

  String _selectedTimeCategory = 'Morning'; // 'Morning', 'Afternoon', 'Evening'
  String _selectedTimeSlot = '11:00 AM – 01:00 PM';
  bool _isImmediate = true;

  DateTime _computeScheduledDateTime() {
    final date = _dateSlots[_selectedDateIndex].date;
    int hour = 11;
    if (_selectedTimeSlot.startsWith('09:00 AM')) {
      hour = 9;
    } else if (_selectedTimeSlot.startsWith('11:00 AM')) {
      hour = 11;
    } else if (_selectedTimeSlot.startsWith('01:00 PM')) {
      hour = 13;
    } else if (_selectedTimeSlot.startsWith('03:00 PM')) {
      hour = 15;
    } else if (_selectedTimeSlot.startsWith('05:00 PM')) {
      hour = 17;
    } else if (_selectedTimeSlot.startsWith('07:00 PM')) {
      hour = 19;
    }
    return DateTime(date.year, date.month, date.day, hour, 0);
  }

  final Map<String, List<String>> _timeSlotsByCategory = {
    'Morning': [
      '09:00 AM – 11:00 AM',
      '11:00 AM – 01:00 PM',
    ],
    'Afternoon': [
      '01:00 PM – 03:00 PM',
      '03:00 PM – 05:00 PM',
    ],
    'Evening': [
      '05:00 PM – 07:00 PM',
      '07:00 PM – 09:00 PM',
    ],
  };

  @override
  void initState() {
    super.initState();
    _generateDateSlots();
    _selectedDateIndex = 0;
  }

  void _generateDateSlots() {
    final now = DateTime.now();
    _dateSlots = List.generate(5, (index) {
      final date = now.add(Duration(days: index));
      return DateSlotData(
        date: date,
        dayName: _dayNames[date.weekday - 1],
        dayNumber: '${date.day}',
        monthName: _monthNames[date.month - 1],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final allSlotsForDisplay = [
      '09:00 AM – 11:00 AM',
      '11:00 AM – 01:00 PM',
      '01:00 PM – 03:00 PM',
      '03:00 PM – 05:00 PM',
      '05:00 PM – 07:00 PM',
    ];

    return Scaffold(
      backgroundColor: AppColors.brandPrimary,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top Header Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.arrow_back,
                          color: AppColors.brandContrast,
                          size: 24,
                        ),
                      ),
                      const Expanded(
                        child: Center(
                          child: Text(
                            'Select Date & Time',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              color: AppColors.brandContrast,
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 48), // Balance back button
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Pick a convenient slot',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      color: AppColors.brandContrast.withOpacity(0.85),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),

            // White Content Body Card Container
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(28),
                    topRight: Radius.circular(28),
                  ),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Booking Mode Toggle: Immediate vs Schedule Later
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF2F6F5),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => setState(() => _isImmediate = true),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 12),
                                        decoration: BoxDecoration(
                                          color: _isImmediate ? AppColors.brandPrimary : Colors.transparent,
                                          borderRadius: BorderRadius.circular(11),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          'Book Now (ASAP)',
                                          style: TextStyle(
                                            fontFamily: 'HelveticaNeue',
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: _isImmediate ? AppColors.brandContrast : primaryDark,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => setState(() => _isImmediate = false),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 12),
                                        decoration: BoxDecoration(
                                          color: !_isImmediate ? AppColors.brandPrimary : Colors.transparent,
                                          borderRadius: BorderRadius.circular(11),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          'Schedule Later',
                                          style: TextStyle(
                                            fontFamily: 'HelveticaNeue',
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: !_isImmediate ? AppColors.brandContrast : primaryDark,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),

                            if (_isImmediate)
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.secondarySurface,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: primaryDark.withOpacity(0.2)),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(Icons.bolt_rounded, color: primaryDark, size: 24),
                                    SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        'A nearby mechanic will be searched and dispatched right away.',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: primaryDark,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                            if (!_isImmediate) ...[
                            // Date Section Heading
                            const Text(
                              'Date',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: primaryDark,
                              ),
                            ),
                            const SizedBox(height: 14),

                            // Horizontal Date Selection Cards (intrinsic height for any font scale)
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: List.generate(_dateSlots.length, (index) {
                                  final slot = _dateSlots[index];
                                  final isSelected = index == _selectedDateIndex;

                                  return Padding(
                                    padding: const EdgeInsets.only(right: 12.0),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        onTap: () {
                                          setState(() {
                                            _selectedDateIndex = index;
                                          });
                                        },
                                        borderRadius: BorderRadius.circular(14),
                                        child: AnimatedContainer(
                                          duration: const Duration(milliseconds: 200),
                                          constraints: const BoxConstraints(minWidth: 64),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 10,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? AppColors.brandPrimary
                                                : Colors.white,
                                            borderRadius: BorderRadius.circular(14),
                                            border: Border.all(
                                              color: isSelected
                                                  ? AppColors.brandContrast
                                                  : Colors.grey.shade300,
                                              width: 1.2,
                                            ),
                                            boxShadow: isSelected
                                                ? [
                                                    BoxShadow(
                                                      color: AppColors.brandPrimary
                                                          .withValues(alpha: 0.3),
                                                      blurRadius: 6,
                                                      offset: const Offset(0, 3),
                                                    ),
                                                  ]
                                                : [],
                                          ),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                slot.dayName,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: isSelected
                                                      ? AppColors.brandContrast
                                                      : Colors.grey.shade600,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                slot.dayNumber,
                                                style: TextStyle(
                                                  fontFamily: 'HelveticaNeue',
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                  color: isSelected
                                                      ? AppColors.brandContrast
                                                      : primaryDark,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                slot.monthName,
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w500,
                                                  color: isSelected
                                                      ? AppColors.brandContrast.withOpacity(0.9)
                                                      : Colors.grey.shade600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ),

                            const SizedBox(height: 24),

                            // Time Section Heading
                            const Text(
                              'Time',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: primaryDark,
                              ),
                            ),
                            const SizedBox(height: 14),

                            // Time Category Selection Cards (Morning, Afternoon, Evening)
                            Row(
                              children: [
                                Expanded(
                                  child: _buildTimeCategoryCard(
                                    title: 'Morning',
                                    subtitle: '9 AM – 1 PM',
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _buildTimeCategoryCard(
                                    title: 'Afternoon',
                                    subtitle: '1 PM – 5 PM',
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _buildTimeCategoryCard(
                                    title: 'Evening',
                                    subtitle: '5 PM – 8 PM',
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 28),

                            // Available Slots Section Heading
                            const Text(
                              'Available Slots',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: primaryDark,
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Radio List of Time Slots
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: allSlotsForDisplay.length,
                              separatorBuilder: (context, index) =>
                                  Divider(color: Colors.grey.shade200, height: 1),
                              itemBuilder: (context, index) {
                                final slotText = allSlotsForDisplay[index];
                                final isSelected = slotText == _selectedTimeSlot;

                                return InkWell(
                                  onTap: () {
                                    setState(() {
                                      _selectedTimeSlot = slotText;
                                    });
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14.0,
                                      horizontal: 4.0,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          isSelected
                                              ? Icons.radio_button_checked_rounded
                                              : Icons.radio_button_off_rounded,
                                          color: isSelected
                                              ? primaryDark
                                              : Colors.grey.shade400,
                                          size: 22,
                                        ),
                                        const SizedBox(width: 14),
                                        Text(
                                          slotText,
                                          style: TextStyle(
                                            fontFamily: 'HelveticaNeue',
                                            fontSize: 14,
                                            fontWeight: isSelected
                                                ? FontWeight.bold
                                                : FontWeight.w500,
                                            color: isSelected
                                                ? primaryDark
                                                : Colors.grey.shade800,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),

                            const SizedBox(height: 20),
                            ],
                          ],
                        ),
                      ),
                    ),

                    // Continue Button Pinned at Bottom
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: GestureDetector(
                        onTap: () {
                          final DateTime? scheduledDt =
                              _isImmediate ? null : _computeScheduledDateTime();
                          if (scheduledDt != null &&
                              scheduledDt.isBefore(DateTime.now().add(const Duration(minutes: 5)))) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please pick a future time slot or choose "Book Now (ASAP)".'),
                                backgroundColor: AppColors.darkBackground,
                              ),
                            );
                            return;
                          }
                          final selectedDateObj = _dateSlots[_selectedDateIndex];
                          final formattedDate = _isImmediate
                              ? 'Today'
                              : '${selectedDateObj.dayNumber} ${selectedDateObj.monthName} ${selectedDateObj.date.year}';

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BookMechanicBookingSummaryScreen(
                                serviceTitle: widget.serviceTitle,
                                registrationNumber: widget.registrationNumber,
                                vehicleName: widget.vehicleName,
                                kmDriven: widget.kmDriven,
                                locationType: widget.locationType,
                                instructions: widget.customerProblemDesc ?? '',
                                selectedDate: formattedDate,
                                selectedTimeSlot: _isImmediate ? 'Immediate (ASAP)' : _selectedTimeSlot,
                                isImmediate: _isImmediate,
                                scheduledDateTime: scheduledDt,
                                address: widget.pickupAddress ?? widget.locationType,
                                pickupLat: widget.pickupLat,
                                pickupLng: widget.pickupLng,
                                issueSymptom: widget.issueSymptom,
                                customerProblemDesc: widget.customerProblemDesc,
                                problemMediaUrls: widget.problemMediaUrls,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppColors.brandPrimary, AppColors.brandPrimary],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.brandPrimary.withOpacity(0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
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
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeCategoryCard({
    required String title,
    required String subtitle,
  }) {
    final isSelected = _selectedTimeCategory == title;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedTimeCategory = title;
            final slots = _timeSlotsByCategory[title];
            if (slots != null && slots.isNotEmpty) {
              _selectedTimeSlot = slots.first;
            }
          });
        },
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.brandPrimary : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? AppColors.brandContrast : Colors.grey.shade300,
              width: 1.2,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.brandPrimary.withValues(alpha: 0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : [],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? AppColors.brandContrast : primaryDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w500,
                  color: isSelected
                      ? AppColors.brandContrast.withValues(alpha: 0.85)
                      : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
