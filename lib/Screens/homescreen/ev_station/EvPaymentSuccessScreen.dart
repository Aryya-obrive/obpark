import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/models/EvStationModel.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'EvQrScannerScreen.dart';
import 'EvStartChargingScreen.dart';

class EvPaymentSuccessScreen extends StatelessWidget {
  final double amount;
  final EvStationModel station;
  final double powerKw;
  final String? vehicleLabel;

  const EvPaymentSuccessScreen({
    super.key,
    required this.amount,
    required this.station,
    this.powerKw = 22.0,
    this.vehicleLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              UtilityAppBar(
                title: 'Slot Reserved',
                onBack: () =>
                    Navigator.of(context).popUntil((route) => route.isFirst),
              ),
              const Spacer(),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: AppColors.neumorphicDecoration(borderRadius: 14),
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: AppColors.flatIconBadgeDecoration(isCircle: true),
                      child: const Icon(
                        Icons.ev_station_rounded,
                        color: AppColors.success,
                        size: 42,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Charging Slot Reserved',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      station.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (vehicleLabel != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        vehicleLabel!,
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 12,
                          color: AppColors.brandContrast,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    QrImageView(
                      data:
                          'OBPARK_EV|${station.placeId.isNotEmpty ? station.placeId : station.name}|${station.latitude},${station.longitude}',
                      size: 130,
                      backgroundColor: Colors.white,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      amount > 0
                          ? 'Reserved Amount: ₹${amount.toStringAsFixed(2)}'
                          : 'Scan charger QR at station to begin',
                      style: const TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: Pressable(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EvQrScannerScreen(
                              station: station,
                              amount: amount,
                              powerKw: powerKw,
                              vehicleLabel: vehicleLabel,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        height: 52,
                        decoration:
                            AppColors.neumorphicDecoration(borderRadius: 10),
                        alignment: Alignment.center,
                        child: const Text(
                          'Scan Charger QR',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: UtilityPrimaryButton(
                      label: 'Start Charging',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EvStartChargingScreen(
                              station: station,
                              amount: amount,
                              powerKw: powerKw,
                              vehicleLabel: vehicleLabel,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
