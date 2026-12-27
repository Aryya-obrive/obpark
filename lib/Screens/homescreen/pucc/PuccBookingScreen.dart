import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'PuccDocumentScreen.dart';

class PuccBookingScreen extends StatefulWidget {
  final String vehicleNumber;
  final List<Map<String, dynamic>> centers;

  const PuccBookingScreen({
    super.key,
    required this.vehicleNumber,
    this.centers = const [],
  });

  @override
  State<PuccBookingScreen> createState() => _PuccBookingScreenState();
}

class _PuccBookingScreenState extends State<PuccBookingScreen> {
  int _selectedCenterIndex = 0;
  int _selectedDateIndex = 0;
  String _selectedTime = '09:00 AM';
  final GlobalKey _timeKey = GlobalKey();
  late final List<Map<String, String>> _dates;

  static const List<String> _times = [
    '09:00 AM',
    '11:00 AM',
    '01:00 PM',
    '03:00 PM',
    '05:00 PM',
  ];

  @override
  void initState() {
    super.initState();
    _dates = _buildUpcomingDates();
  }

  List<Map<String, String>> _buildUpcomingDates() {
    final now = DateTime.now();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return List.generate(4, (i) {
      final d = now.add(Duration(days: i));
      return {
        'day': i == 0 ? 'Today' : weekdays[d.weekday - 1],
        'date': '${d.day} ${months[d.month - 1]}',
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final centers = widget.centers;
    final selectedAmount = centers.isNotEmpty
        ? (centers[_selectedCenterIndex]['price']?.toString() ?? '0')
        : '0';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            UtilityAppBar(
              title: 'Book PUC Test',
              badgeLabel: widget.vehicleNumber.toUpperCase(),
            ),
            Expanded(
              child: centers.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                        child: UtilityEmptyStateCard(
                          icon: Icons.location_searching_rounded,
                          title: 'No Online PUC Centers Linked',
                          message:
                              'Authorized PUC testing centers in your area will appear here once center scheduling is enabled.',
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Authorized PUC Centers',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...List.generate(centers.length, (i) {
                            final c = centers[i];
                            final selected = _selectedCenterIndex == i;
                            return Pressable(
                              onTap: () =>
                                  setState(() => _selectedCenterIndex = i),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(14),
                                decoration: selected
                                    ? AppColors.frostedDecoration(
                                        selected: true, borderRadius: 12)
                                    : AppColors.neumorphicDecoration(
                                        borderRadius: 12),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            c['name']?.toString() ??
                                                'PUC Center',
                                            style: const TextStyle(
                                              fontFamily: 'HelveticaNeue',
                                              fontSize: 14,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            '${c['distance'] ?? ''} ${c['rating'] ?? ''}'
                                                .trim(),
                                            style: const TextStyle(
                                              fontFamily: 'HelveticaNeue',
                                              fontSize: 12,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      c['price']?.toString() ?? '—',
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.brandContrast,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                          const SizedBox(height: 16),
                          const Text(
                            'Select Date',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: List.generate(_dates.length, (i) {
                              final selected = _selectedDateIndex == i;
                              return Expanded(
                                child: Pressable(
                                  onTap: () =>
                                      setState(() => _selectedDateIndex = i),
                                  child: Container(
                                    margin: EdgeInsets.only(
                                        right: i == _dates.length - 1 ? 0 : 8),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    decoration: selected
                                        ? AppColors.frostedDecoration(
                                            selected: true, borderRadius: 10)
                                        : AppColors.tactileTileDecoration(
                                            borderRadius: 10),
                                    child: Column(
                                      children: [
                                        Text(
                                          _dates[i]['day']!,
                                          style: const TextStyle(
                                            fontFamily: 'HelveticaNeue',
                                            fontSize: 11,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          _dates[i]['date']!,
                                          style: const TextStyle(
                                            fontFamily: 'HelveticaNeue',
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 18),
                          Pressable(
                            onTap: () async {
                              final chosen =
                                  await showAnchoredOptionMenu<String>(
                                context: context,
                                anchorKey: _timeKey,
                                title: 'Select Time Slot',
                                selectedValue: _selectedTime,
                                options: _times
                                    .map((t) => (
                                          value: t,
                                          label: t,
                                          subtitle: null,
                                          icon: Icons.schedule_rounded,
                                        ))
                                    .toList(),
                              );
                              if (chosen != null) {
                                setState(() => _selectedTime = chosen);
                              }
                            },
                            child: Container(
                              key: _timeKey,
                              padding: const EdgeInsets.all(14),
                              decoration: AppColors.neumorphicDecoration(
                                  borderRadius: 12),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Preferred Time Slot',
                                    style: TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        _selectedTime,
                                        style: const TextStyle(
                                          fontFamily: 'HelveticaNeue',
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.brandContrast,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        size: 18,
                                        color: AppColors.brandContrast,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: UtilityPrimaryButton(
                label: 'Upload Documents & Continue',
                enabled: centers.isNotEmpty,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PuccDocumentScreen(
                        amount: selectedAmount,
                        vehicleNumber: widget.vehicleNumber,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
