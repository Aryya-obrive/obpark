import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/models/EvStationModel.dart';
import 'package:ob_park/providers/ev_provider.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'EvHistoryScreen.dart';

class EvSessionSummaryScreen extends ConsumerStatefulWidget {
  final EvStationModel station;
  final double amount;
  final int elapsedSeconds;
  final double energyDeliveredKwh;
  final double powerKw;
  final String? vehicleLabel;

  const EvSessionSummaryScreen({
    super.key,
    required this.station,
    required this.amount,
    this.elapsedSeconds = 0,
    this.energyDeliveredKwh = 0.0,
    this.powerKw = 22.0,
    this.vehicleLabel,
  });

  @override
  ConsumerState<EvSessionSummaryScreen> createState() =>
      _EvSessionSummaryScreenState();
}

class _EvSessionSummaryScreenState
    extends ConsumerState<EvSessionSummaryScreen> {
  int _rating = 5;
  late final String _sessionId;
  late final String _formattedDateTime;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _sessionId =
        'EV-${now.millisecondsSinceEpoch.toString().substring(6)}';
    _formattedDateTime = _formatDateTime(now);
  }

  String _formatDateTime(DateTime d) {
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
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final m = d.minute.toString().padLeft(2, '0');
    final ampm = d.hour >= 12 ? 'PM' : 'AM';
    return '${d.day.toString().padLeft(2, '0')} ${months[d.month - 1]} ${d.year}, $h:$m $ampm';
  }

  String get _durationFormatted {
    final mins = (widget.elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (widget.elapsedSeconds % 60).toString().padLeft(2, '0');
    return '00:$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.station;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const UtilityAppBar(
              title: 'Session Summary',
              badgeLabel: 'CHARGING COMPLETE',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: AppColors.neumorphicDecoration(borderRadius: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.name,
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formattedDateTime,
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const Divider(
                          color: AppColors.frostedDivider, height: 24),
                      _row('Session ID', _sessionId),
                      _row('Connector',
                          '${s.chargingSpeed} • ${widget.powerKw.toStringAsFixed(0)} kW'),
                      _row('Energy Delivered',
                          '${widget.energyDeliveredKwh.toStringAsFixed(3)} kWh'),
                      _row('Duration', _durationFormatted),
                      if (widget.vehicleLabel != null)
                        _row('Vehicle', widget.vehicleLabel!),
                      _row(
                        'Estimated Total',
                        widget.amount > 0
                            ? '₹${widget.amount.toStringAsFixed(2)}'
                            : s.tariffLabel,
                      ),
                      const Divider(
                          color: AppColors.frostedDivider, height: 24),
                      const Center(
                        child: Text(
                          'Rate this Charging Experience',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (i) {
                          final star = i + 1;
                          return IconButton(
                            onPressed: () => setState(() => _rating = star),
                            icon: Icon(
                              star <= _rating
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              color: AppColors.brandContrast,
                              size: 30,
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: UtilityPrimaryButton(
                label: 'Save & View History',
                onPressed: () {
                  ref.read(evHistoryProvider.notifier).addSession(
                        EvSessionRecord(
                          sessionId: _sessionId,
                          stationName: s.name,
                          dateTime: _formattedDateTime,
                          durationText: _durationFormatted,
                          energyKwh: widget.energyDeliveredKwh,
                          cost: widget.amount,
                          status: 'Completed',
                          rating: _rating.toDouble(),
                          vehicleLabel: widget.vehicleLabel,
                        ),
                      );
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const EvHistoryScreen(),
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
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 12.5,
              color: AppColors.textSecondary,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
