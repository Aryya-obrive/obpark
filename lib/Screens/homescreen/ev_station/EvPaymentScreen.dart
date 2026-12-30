import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/models/EvStationModel.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'EvPaymentSuccessScreen.dart';

class EvPaymentScreen extends StatefulWidget {
  final EvStationModel station;
  final String selectedTimeSlot;
  final double estimatedCost;
  final double estimatedEnergy;
  final String? connectorLabel;
  final double? powerKw;
  final String? vehicleLabel;

  const EvPaymentScreen({
    super.key,
    required this.station,
    required this.selectedTimeSlot,
    required this.estimatedCost,
    required this.estimatedEnergy,
    this.connectorLabel,
    this.powerKw,
    this.vehicleLabel,
  });

  @override
  State<EvPaymentScreen> createState() => _EvPaymentScreenState();
}

class _EvPaymentScreenState extends State<EvPaymentScreen> {
  String _selectedPaymentMethod = 'UPI';
  final GlobalKey _breakdownKey = GlobalKey();

  static const List<({String id, String subtitle, IconData icon})> _methods = [
    (id: 'UPI', subtitle: 'GPay, PhonePe, Paytm, BHIM', icon: Icons.qr_code_scanner_rounded),
    (id: 'Credit / Debit Card', subtitle: 'Visa, Mastercard, RuPay', icon: Icons.credit_card_rounded),
    (id: 'Net Banking', subtitle: 'All major Indian banks', icon: Icons.account_balance_rounded),
    (id: 'Wallet', subtitle: 'OBPARK Wallet', icon: Icons.account_balance_wallet_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final amountText = widget.estimatedCost > 0
        ? '₹${widget.estimatedCost.toStringAsFixed(2)}'
        : widget.station.tariffLabel;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const UtilityAppBar(
              title: 'EV Checkout',
              badgeLabel: 'SLOT RESERVATION',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Pressable(
                      onTap: () => showAnchoredSupportMenu(
                        context: context,
                        anchorKey: _breakdownKey,
                        title: 'Charging Order Summary',
                        body: widget.station.name,
                        points: [
                          'Slot: ${widget.selectedTimeSlot}',
                          'Target Energy: ${widget.estimatedEnergy.toStringAsFixed(0)} kWh',
                          if (widget.connectorLabel != null)
                            'Connector: ${widget.connectorLabel}',
                          if (widget.vehicleLabel != null)
                            'Vehicle: ${widget.vehicleLabel}',
                          'Tariff: $amountText',
                        ],
                      ),
                      child: Container(
                        key: _breakdownKey,
                        padding: const EdgeInsets.all(18),
                        decoration:
                            AppColors.neumorphicDecoration(borderRadius: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.station.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Slot ${widget.selectedTimeSlot} • ${widget.estimatedEnergy.toStringAsFixed(0)} kWh',
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  const Text(
                                    'Tap to view breakdown',
                                    style: TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.brandContrast,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              amountText,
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
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Select Payment Method',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._methods.map((m) {
                      final selected = _selectedPaymentMethod == m.id;
                      return Pressable(
                        onTap: () =>
                            setState(() => _selectedPaymentMethod = m.id),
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
                              Container(
                                width: 40,
                                height: 40,
                                decoration: AppColors.flatIconBadgeDecoration(
                                    borderRadius: 10),
                                child: Icon(m.icon,
                                    color: AppColors.brandContrast, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      m.id,
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      m.subtitle,
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 11.5,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                selected
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                color: selected
                                    ? AppColors.brandContrast
                                    : AppColors.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: UtilityPrimaryButton(
                label: 'Confirm Slot',
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EvPaymentSuccessScreen(
                        amount: widget.estimatedCost,
                        station: widget.station,
                        powerKw: widget.powerKw ?? widget.station.maxPowerKw ?? 22.0,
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
}
