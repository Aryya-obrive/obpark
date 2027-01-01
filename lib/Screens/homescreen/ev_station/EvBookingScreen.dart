import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/data/services/customer_garage_service.dart';
import 'package:ob_park/models/EvStationModel.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'EvPaymentScreen.dart';

class EvBookingScreen extends StatefulWidget {
  final EvStationModel station;

  const EvBookingScreen({super.key, required this.station});

  @override
  State<EvBookingScreen> createState() => _EvBookingScreenState();
}

class _EvBookingScreenState extends State<EvBookingScreen> {
  String _selectedTimeSlot = 'Now';
  double _targetEnergyKwh = 15.0;
  double? _previewTariffPerKwh;
  late String _selectedConnector;
  CustomerVehicleDto? _selectedVehicle;
  List<CustomerVehicleDto>? _savedVehicles;

  final GlobalKey _moreSlotsKey = GlobalKey();
  final GlobalKey _connectorKey = GlobalKey();
  final GlobalKey _vehicleKey = GlobalKey();
  final GlobalKey _estimatorKey = GlobalKey();

  late final List<String> _upcomingSlots;

  @override
  void initState() {
    super.initState();
    _previewTariffPerKwh = widget.station.pricePerKwh;
    _selectedConnector = widget.station.evConnectors.isNotEmpty
        ? widget.station.evConnectors.first.displayType
        : (widget.station.connectorTypes.isNotEmpty
            ? widget.station.connectorTypes.first
            : widget.station.chargingSpeed);
    _upcomingSlots = _buildUpcomingTimeSlots(DateTime.now());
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

  List<String> _buildUpcomingTimeSlots(DateTime now) {
    final List<String> slots = ['Now'];
    var cursor = now.add(Duration(minutes: 30 - (now.minute % 30)));
    for (int i = 0; i < 6; i++) {
      final h = cursor.hour % 12 == 0 ? 12 : cursor.hour % 12;
      final m = cursor.minute.toString().padLeft(2, '0');
      final ampm = cursor.hour >= 12 ? 'PM' : 'AM';
      slots.add('${h.toString().padLeft(2, '0')}:$m $ampm');
      cursor = cursor.add(const Duration(minutes: 30));
    }
    return slots;
  }

  String _formatToday(DateTime now) {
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
    return '${now.day.toString().padLeft(2, '0')} ${months[now.month - 1]} ${now.year}';
  }

  double get _effectivePowerKw {
    if (widget.station.evConnectors.isNotEmpty) {
      final match = widget.station.evConnectors.where(
        (c) => c.displayType == _selectedConnector,
      );
      if (match.isNotEmpty && match.first.maxChargeRateKw != null) {
        return match.first.maxChargeRateKw!;
      }
    }
    return widget.station.maxPowerKw ?? 22.0;
  }

  int get _estimatedMinutes {
    final kw = _effectivePowerKw > 0 ? _effectivePowerKw : 22.0;
    return ((_targetEnergyKwh / kw) * 60).round().clamp(10, 240);
  }

  double get _estimatedCost =>
      (_previewTariffPerKwh ?? 0.0) * _targetEnergyKwh;

  @override
  Widget build(BuildContext context) {
    final s = widget.station;
    final todayStr = _formatToday(DateTime.now());
    final quickSlots = _upcomingSlots.take(4).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const UtilityAppBar(
              title: 'Book Charging Slot',
              badgeLabel: 'RESERVE & CHARGE',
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
                            width: 46,
                            height: 46,
                            decoration: AppColors.flatIconBadgeDecoration(
                                borderRadius: 10),
                            child: const Icon(Icons.ev_station_rounded,
                                color: AppColors.brandContrast),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${s.distance.toStringAsFixed(1)} km • ${s.address}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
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
                        children: [
                          _row('Date', todayStr),
                          const Divider(color: AppColors.frostedDivider),
                          Pressable(
                            onTap: () async {
                              final options = widget.station.evConnectors
                                  .map((c) => (
                                        value: c.displayType,
                                        label: c.displayType,
                                        subtitle: c.maxChargeRateKw != null
                                            ? '${c.maxChargeRateKw!.toStringAsFixed(0)} kW'
                                            : null,
                                        icon: Icons.electrical_services_rounded,
                                      ))
                                  .toList();
                              if (options.isEmpty) return;
                              final chosen =
                                  await showAnchoredOptionMenu<String>(
                                context: context,
                                anchorKey: _connectorKey,
                                title: 'Select Connector',
                                selectedValue: _selectedConnector,
                                options: options,
                              );
                              if (chosen != null) {
                                setState(() => _selectedConnector = chosen);
                              }
                            },
                            child: Padding(
                              key: _connectorKey,
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Connector',
                                    style: TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            '$_selectedConnector (${_effectivePowerKw.toStringAsFixed(0)} kW)',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            textAlign: TextAlign.right,
                                            style: const TextStyle(
                                              fontFamily: 'HelveticaNeue',
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                        if (widget.station.evConnectors.length >
                                            1) ...[
                                          const SizedBox(width: 4),
                                          const Icon(
                                              Icons.keyboard_arrow_down_rounded,
                                              size: 16,
                                              color: AppColors.brandContrast),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Divider(color: AppColors.frostedDivider),
                          _row('Est. Duration', '$_estimatedMinutes min'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Arrival Time Slot',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Pressable(
                          onTap: () async {
                            final chosen = await showAnchoredOptionMenu<String>(
                              context: context,
                              anchorKey: _moreSlotsKey,
                              title: 'All Upcoming Slots',
                              selectedValue: _selectedTimeSlot,
                              options: _upcomingSlots
                                  .map((t) => (
                                        value: t,
                                        label: t,
                                        subtitle: null,
                                        icon: Icons.schedule_rounded,
                                      ))
                                  .toList(),
                            );
                            if (chosen != null) {
                              setState(() => _selectedTimeSlot = chosen);
                            }
                          },
                          child: Text(
                            key: _moreSlotsKey,
                            'More Slots',
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.brandContrast,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: quickSlots.map((slot) {
                        final selected = _selectedTimeSlot == slot;
                        return Expanded(
                          child: Pressable(
                            onTap: () =>
                                setState(() => _selectedTimeSlot = slot),
                            child: Container(
                              margin: EdgeInsets.only(
                                  right: slot == quickSlots.last ? 0 : 8),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              alignment: Alignment.center,
                              decoration: selected
                                  ? AppColors.frostedDecoration(
                                      selected: true, borderRadius: 10)
                                  : AppColors.tactileTileDecoration(
                                      borderRadius: 10),
                              child: Text(
                                slot,
                                style: const TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    Pressable(
                      onTap: () async {
                        final chosen = await showSavedVehicleGlassPicker(
                          context: context,
                          anchorKey: _vehicleKey,
                          preloadedVehicles: _savedVehicles,
                        );
                        if (chosen != null) {
                          setState(() => _selectedVehicle = chosen);
                        }
                      },
                      child: Container(
                        key: _vehicleKey,
                        padding: const EdgeInsets.all(15),
                        decoration:
                            AppColors.neumorphicDecoration(borderRadius: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: AppColors.flatIconBadgeDecoration(
                                  borderRadius: 10),
                              child: const Icon(Icons.electric_car_rounded,
                                  color: AppColors.brandContrast, size: 20),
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
                                        'Tap to pick from saved garage',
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
                    Pressable(
                      onTap: () async {
                        final chosen = await showAnchoredOptionMenu<double>(
                          context: context,
                          anchorKey: _estimatorKey,
                          title: 'Estimate Target Charge',
                          selectedValue: _targetEnergyKwh,
                          options: const [
                            (
                              value: 10.0,
                              label: '10 kWh • Quick Top-Up',
                              subtitle: 'Ideal for city errands',
                              icon: Icons.bolt_rounded
                            ),
                            (
                              value: 15.0,
                              label: '15 kWh • Standard',
                              subtitle: 'Balanced range boost',
                              icon: Icons.bolt_rounded
                            ),
                            (
                              value: 30.0,
                              label: '30 kWh • Full Session',
                              subtitle: 'Long-trip recharge',
                              icon: Icons.battery_charging_full_rounded
                            ),
                          ],
                        );
                        if (chosen != null) {
                          setState(() => _targetEnergyKwh = chosen);
                        }
                      },
                      child: Container(
                        key: _estimatorKey,
                        padding: const EdgeInsets.all(16),
                        decoration:
                            AppColors.neumorphicDecoration(borderRadius: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Target Charge: ${_targetEnergyKwh.toStringAsFixed(0)} kWh',
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  s.tariffLabel,
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              _previewTariffPerKwh != null
                                  ? '₹${_estimatedCost.toStringAsFixed(0)}'
                                  : 'Tap to adjust',
                              style: const TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.brandContrast,
                              ),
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
                label: 'Proceed to Payment',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EvPaymentScreen(
                        station: s,
                        selectedTimeSlot: _selectedTimeSlot,
                        estimatedCost: _estimatedCost,
                        estimatedEnergy: _targetEnergyKwh,
                        connectorLabel: _selectedConnector,
                        powerKw: _effectivePowerKw,
                        vehicleLabel: _selectedVehicle != null
                            ? '${_selectedVehicle!.displayName} (${_selectedVehicle!.registrationNumber})'
                            : null,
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

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
