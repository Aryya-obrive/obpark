import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class DateItem {
  final DateTime date;
  final String dayName;
  final String dayNumber;
  final String monthName;

  DateItem({
    required this.date,
    required this.dayName,
    required this.dayNumber,
    required this.monthName,
  });
}

class BookDriverSelectDateTimeScreen extends StatefulWidget {
  final DateTime? initialDateTime;
  final Function(DateTime selectedDateTime)? onDateTimeConfirmed;

  const BookDriverSelectDateTimeScreen({
    super.key,
    this.initialDateTime,
    this.onDateTimeConfirmed,
  });

  @override
  State<BookDriverSelectDateTimeScreen> createState() =>
      _BookDriverSelectDateTimeScreenState();
}

class _BookDriverSelectDateTimeScreenState
    extends State<BookDriverSelectDateTimeScreen> {
  static const Color primaryDark = AppColors.textPrimary;
  static const Color borderColor = AppColors.border;

  static const List<String> _dayNames = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
  ];
  static const List<String> _monthNames = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  late List<DateItem> _dates;
  int _selectedDateIndex = 0;
  String _selectedTimeMode = 'Now'; // 'Now', 'Later Today', 'Custom'

  late FixedExtentScrollController _timeWheelController;
  late List<TimeOfDay> _timeSlots;
  int _selectedTimeSlotIndex = 0;

  @override
  void initState() {
    super.initState();
    _generateDates();
    _generateTimeSlots();

    final initial = widget.initialDateTime ?? DateTime.now();
    _selectedTimeSlotIndex = _findNearestSlotIndex(initial.add(const Duration(minutes: 30)));
    _timeWheelController = FixedExtentScrollController(initialItem: _selectedTimeSlotIndex);
  }

  @override
  void dispose() {
    _timeWheelController.dispose();
    super.dispose();
  }

  void _generateDates() {
    final now = DateTime.now();
    // Generate dates starting dynamically from Today's real current date
    _dates = List.generate(14, (index) {
      final d = now.add(Duration(days: index));
      return DateItem(
        date: d,
        dayName: _dayNames[d.weekday - 1],
        dayNumber: '${d.day}',
        monthName: _monthNames[d.month - 1],
      );
    });
  }

  void _generateTimeSlots() {
    _timeSlots = [];
    // 30-minute intervals across 24 hours
    for (int h = 0; h < 24; h++) {
      for (int m = 0; m < 60; m += 30) {
        _timeSlots.add(TimeOfDay(hour: h, minute: m));
      }
    }
  }

  int _findNearestSlotIndex(DateTime dt) {
    int targetMinutes = dt.hour * 60 + dt.minute;
    int closestIndex = 0;
    int minDiff = 99999;
    for (int i = 0; i < _timeSlots.length; i++) {
      int slotMinutes = _timeSlots[i].hour * 60 + _timeSlots[i].minute;
      int diff = (slotMinutes - targetMinutes).abs();
      if (diff < minDiff) {
        minDiff = diff;
        closestIndex = i;
      }
    }
    return closestIndex;
  }

  String _formatTimeSlot(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    final hourStr = hour.toString().padLeft(2, '0');
    return '$hourStr:$minute $period';
  }

  DateTime get _selectedFullDateTime {
    final selectedDate = _dates[_selectedDateIndex].date;
    final selectedTime = _timeSlots[_selectedTimeSlotIndex];
    return DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );
  }

  void _onTimeModeSelected(String mode) {
    setState(() {
      _selectedTimeMode = mode;
      final now = DateTime.now();
      if (mode == 'Now') {
        _selectedDateIndex = 0; // Today
        final target = now.add(const Duration(minutes: 30));
        _selectedTimeSlotIndex = _findNearestSlotIndex(target);
        if (_timeWheelController.hasClients) {
          _timeWheelController.animateToItem(
            _selectedTimeSlotIndex,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
      } else if (mode == 'Later Today') {
        _selectedDateIndex = 0; // Today
        final target = DateTime(now.year, now.month, now.day, 18, 0); // 6:00 PM
        _selectedTimeSlotIndex = _findNearestSlotIndex(target);
        if (_timeWheelController.hasClients) {
          _timeWheelController.animateToItem(
            _selectedTimeSlotIndex,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
      } else if (mode == 'Custom') {
        _showCustomTimePicker();
      }
    });
  }

  Future<void> _showCustomTimePicker() async {
    final currentTime = _timeSlots[_selectedTimeSlotIndex];
    final picked = await showTimePicker(
      context: context,
      initialTime: currentTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: primaryDark,
              onPrimary: Colors.white,
              onSurface: primaryDark,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final now = DateTime.now();
      final target = DateTime(now.year, now.month, now.day, picked.hour, picked.minute);
      final idx = _findNearestSlotIndex(target);
      setState(() {
        _selectedTimeSlotIndex = idx;
      });
      if (_timeWheelController.hasClients) {
        _timeWheelController.jumpToItem(idx);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandPrimary,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
              child: Row(
                children: [
                  const CustomBackButton(color: Colors.white),
                  const Expanded(
                    child: Text(
                      'Select Date & Time',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.brandContrast,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48), // Balance leading back button
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Main White Container
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Date Section Header
                    const Text(
                      'Date',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Date Carousel
                    SizedBox(
                      height: 86,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _dates.length,
                        separatorBuilder: (context, index) => const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final isSelected = _selectedDateIndex == index;
                          final dateItem = _dates[index];
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedDateIndex = index;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 62,
                              decoration: BoxDecoration(
                                color: isSelected ? primaryDark : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSelected ? primaryDark : borderColor,
                                  width: 1.2,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: primaryDark.withValues(alpha: 0.25),
                                          blurRadius: 8,
                                          offset: const Offset(0, 4),
                                        ),
                                      ]
                                    : [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.02),
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    dateItem.dayName,
                                    style: TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: isSelected ? AppColors.brandContrast : AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    dateItem.dayNumber,
                                    style: TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: isSelected ? AppColors.brandContrast : AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    dateItem.monthName,
                                    style: TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                      color: isSelected ? AppColors.brandContrast : AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 28),

                    // 2. Time Section Header
                    const Text(
                      'Time',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Time Category Selector (Now, Later Today, Custom)
                    Row(
                      children: [
                        _buildTimeModeButton('Now'),
                        const SizedBox(width: 10),
                        _buildTimeModeButton('Later Today'),
                        const SizedBox(width: 10),
                        _buildTimeModeButton('Custom'),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // 3. Time Slots Wheel Picker Area
                    Expanded(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Highlight Card Box for Center Selected Time
                          Container(
                            height: 48,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: borderColor, width: 1.5),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.03),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          ),

                          // Interactive Cupertino Wheel
                          CupertinoPicker.builder(
                            scrollController: _timeWheelController,
                            itemExtent: 44,
                            diameterRatio: 1.8,
                            useMagnifier: true,
                            magnification: 1.05,
                            onSelectedItemChanged: (index) {
                              setState(() {
                                _selectedTimeSlotIndex = index;
                              });
                            },
                            childCount: _timeSlots.length,
                            itemBuilder: (context, index) {
                              final isSelected = _selectedTimeSlotIndex == index;
                              final timeStr = _formatTimeSlot(_timeSlots[index]);
                              return Center(
                                child: Text(
                                  timeStr,
                                  style: TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: isSelected ? 16 : 13,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                    color: isSelected
                                        ? AppColors.brandPrimary
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // 4. Confirm Time Button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () {
                          final selected = _selectedFullDateTime;
                          if (widget.onDateTimeConfirmed != null) {
                            widget.onDateTimeConfirmed!(selected);
                          }
                          Navigator.pop(context, selected);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.brandPrimary,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Confirm Time',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.brandContrast,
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

  Widget _buildTimeModeButton(String title) {
    final isSelected = _selectedTimeMode == title;
    return Expanded(
      child: GestureDetector(
        onTap: () => _onTimeModeSelected(title),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? primaryDark : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? primaryDark : borderColor,
              width: 1.2,
            ),
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected ? AppColors.brandContrast : AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
