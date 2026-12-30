import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/models/EvStationModel.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'EvSessionSummaryScreen.dart';

class EvChargingProgressScreen extends StatefulWidget {
  final EvStationModel station;
  final double amount;
  final double powerKw;
  final String? vehicleLabel;

  const EvChargingProgressScreen({
    super.key,
    required this.station,
    required this.amount,
    this.powerKw = 22.0,
    this.vehicleLabel,
  });

  @override
  State<EvChargingProgressScreen> createState() =>
      _EvChargingProgressScreenState();
}

class _EvChargingProgressScreenState extends State<EvChargingProgressScreen> {
  Timer? _timer;
  int _elapsedSeconds = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsedSeconds++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _formattedElapsed {
    final mins = (_elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_elapsedSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  double get _deliveredKwh =>
      (_elapsedSeconds / 3600.0) * widget.powerKw;

  @override
  Widget build(BuildContext context) {
    final s = widget.station;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const UtilityAppBar(
              title: 'Charging in Progress',
              badgeLabel: 'LIVE TELEMETRY',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: AppColors.neumorphicDecoration(borderRadius: 14),
                  child: Column(
                    children: [
                      Text(
                        s.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${s.chargingSpeed} • ${widget.powerKw.toStringAsFixed(0)} kW',
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 26),
                      Container(
                        width: 170,
                        height: 170,
                        decoration:
                            AppColors.flatIconBadgeDecoration(isCircle: true),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.bolt_rounded,
                              size: 38,
                              color: AppColors.success,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _formattedElapsed,
                              style: const TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const Text(
                              'Elapsed Time',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 11.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 26),
                      Row(
                        children: [
                          Expanded(
                            child: _statTile(
                              'Power Output',
                              '${widget.powerKw.toStringAsFixed(0)} kW',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _statTile(
                              'Delivered',
                              '${_deliveredKwh.toStringAsFixed(3)} kWh',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: UtilityPrimaryButton(
                label: 'Stop Charging & View Summary',
                onPressed: () {
                  _timer?.cancel();
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EvSessionSummaryScreen(
                        station: s,
                        amount: widget.amount,
                        elapsedSeconds: _elapsedSeconds,
                        energyDeliveredKwh: _deliveredKwh,
                        powerKw: widget.powerKw,
                        vehicleLabel: widget.vehicleLabel,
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

  Widget _statTile(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: AppColors.tactileTileDecoration(borderRadius: 10),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 11.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
