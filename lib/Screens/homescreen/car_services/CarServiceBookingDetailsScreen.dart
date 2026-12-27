import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/data/services/customer_garage_service.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'PaymentMethodScreen.dart';

class CarServiceBookingDetailsScreen extends StatefulWidget {
  final String shopTitle;
  final List<Map<String, dynamic>> selectedServices;

  const CarServiceBookingDetailsScreen({
    super.key,
    required this.shopTitle,
    required this.selectedServices,
  });

  @override
  State<CarServiceBookingDetailsScreen> createState() =>
      _CarServiceBookingDetailsScreenState();
}

class _CarServiceBookingDetailsScreenState
    extends State<CarServiceBookingDetailsScreen> {
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  CustomerVehicleDto? _selectedVehicle;
  List<CustomerVehicleDto>? _savedVehicles;
  final GlobalKey _vehiclePickerKey = GlobalKey();
  final GlobalKey _timeKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadDefaultVehicle();
  }

  Future<void> _loadDefaultVehicle() async {
    try {
      final list = await CustomerGarageService().getVehicles();
      if (!mounted) return;
      setState(() {
        _savedVehicles = list;
        if (list.isNotEmpty) {
          _selectedVehicle = list.firstWhere(
            (v) => v.isDefault,
            orElse: () => list.first,
          );
        }
      });
    } catch (_) {
      if (mounted) setState(() => _savedVehicles = const []);
    }
  }

  int get _totalAmount {
    int total = 0;
    for (final s in widget.selectedServices) {
      final raw = (s['price'] ?? '').toString().replaceAll(RegExp(r'[^0-9]'), '');
      total += int.tryParse(raw) ?? 0;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final totalAmount = _totalAmount;
    final formattedTotal =
        '₹${totalAmount.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const UtilityAppBar(
              title: 'Booking Details',
              supportTitle: 'Booking Review',
              supportBody:
                  'Select a vehicle from your garage and pick your preferred appointment slot.',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration:
                          AppColors.neumorphicDecoration(borderRadius: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: AppColors.claymorphicDecoration(
                                borderRadius: 10),
                            child: const Icon(Icons.storefront_outlined,
                                color: AppColors.brandContrast),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.shopTitle,
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  '${widget.selectedServices.length} service(s) selected',
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration:
                          AppColors.neumorphicDecoration(borderRadius: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Date & Time Slot',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: Pressable(
                                  onTap: () async {
                                    final picked = await showDatePicker(
                                      context: context,
                                      initialDate: DateTime.now(),
                                      firstDate: DateTime.now(),
                                      lastDate: DateTime.now()
                                          .add(const Duration(days: 30)),
                                    );
                                    if (picked != null) {
                                      setState(() => _selectedDate = picked);
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration:
                                        AppColors.tactileTileDecoration(
                                            borderRadius: 10),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.calendar_today_outlined,
                                            size: 16,
                                            color: AppColors.brandContrast),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            _selectedDate == null
                                                ? 'Pick Date'
                                                : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                                            style: const TextStyle(
                                              fontFamily: 'HelveticaNeue',
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Pressable(
                                  onTap: () async {
                                    final chosen =
                                        await showAnchoredOptionMenu<TimeOfDay>(
                                      context: context,
                                      anchorKey: _timeKey,
                                      title: 'Select Time Slot',
                                      selectedValue: _selectedTime,
                                      options: const [
                                        (
                                          value: TimeOfDay(hour: 9, minute: 0),
                                          label: '09:00 AM',
                                          subtitle: 'Morning Slot',
                                          icon: Icons.schedule_rounded
                                        ),
                                        (
                                          value: TimeOfDay(hour: 11, minute: 0),
                                          label: '11:00 AM',
                                          subtitle: 'Mid-Morning Slot',
                                          icon: Icons.schedule_rounded
                                        ),
                                        (
                                          value: TimeOfDay(hour: 14, minute: 0),
                                          label: '02:00 PM',
                                          subtitle: 'Afternoon Slot',
                                          icon: Icons.schedule_rounded
                                        ),
                                        (
                                          value: TimeOfDay(hour: 16, minute: 30),
                                          label: '04:30 PM',
                                          subtitle: 'Evening Slot',
                                          icon: Icons.schedule_rounded
                                        ),
                                      ],
                                    );
                                    if (chosen != null) {
                                      setState(() => _selectedTime = chosen);
                                    }
                                  },
                                  child: Container(
                                    key: _timeKey,
                                    padding: const EdgeInsets.all(12),
                                    decoration:
                                        AppColors.tactileTileDecoration(
                                            borderRadius: 10),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.access_time_rounded,
                                            size: 16,
                                            color: AppColors.brandContrast),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            _selectedTime == null
                                                ? 'Pick Time'
                                                : _selectedTime!.format(context),
                                            style: const TextStyle(
                                              fontFamily: 'HelveticaNeue',
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Pressable(
                      onTap: () async {
                        final chosen = await showSavedVehicleGlassPicker(
                          context: context,
                          anchorKey: _vehiclePickerKey,
                          preloadedVehicles: _savedVehicles,
                        );
                        if (chosen != null) {
                          setState(() => _selectedVehicle = chosen);
                        }
                      },
                      child: Container(
                        key: _vehiclePickerKey,
                        padding: const EdgeInsets.all(16),
                        decoration:
                            AppColors.neumorphicDecoration(borderRadius: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: AppColors.claymorphicDecoration(
                                  borderRadius: 10),
                              child: const Icon(
                                Icons.directions_car_outlined,
                                color: AppColors.brandContrast,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _selectedVehicle?.displayName ??
                                        'Select Vehicle',
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    _selectedVehicle?.registrationNumber ??
                                        'Tap to pick from your saved garage',
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.keyboard_arrow_down_rounded,
                                color: AppColors.brandContrast),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration:
                          AppColors.neumorphicDecoration(borderRadius: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Payable',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            formattedTotal,
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: AppColors.brandContrast,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: UtilityPrimaryButton(
                label: 'Proceed to Payment ($formattedTotal)',
                onPressed: () {
                  if (_selectedVehicle == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Please select a saved vehicle.')),
                    );
                    return;
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PaymentMethodScreen(
                        totalAmount: totalAmount,
                        shopTitle: widget.shopTitle,
                        selectedServices: widget.selectedServices,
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
