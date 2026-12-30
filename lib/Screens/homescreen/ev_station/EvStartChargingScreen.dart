import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/models/EvStationModel.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'EvChargingProgressScreen.dart';

class EvStartChargingScreen extends StatelessWidget {
  final EvStationModel station;
  final double amount;
  final double powerKw;
  final String? vehicleLabel;

  const EvStartChargingScreen({
    super.key,
    required this.station,
    required this.amount,
    this.powerKw = 22.0,
    this.vehicleLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const UtilityAppBar(
              title: 'Ready to Charge',
              badgeLabel: 'CHARGER CONNECTED',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: AppColors.neumorphicDecoration(borderRadius: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        station.name,
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${station.chargingSpeed} • ${powerKw.toStringAsFixed(0)} kW',
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (vehicleLabel != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Vehicle: $vehicleLabel',
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brandContrast,
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      Center(
                        child: Container(
                          height: 175,
                          width: double.infinity,
                          decoration:
                              AppColors.tactileTileDecoration(borderRadius: 12),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              'assets/images/ev.jpg',
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => const Center(
                                child: Icon(
                                  Icons.electric_car_rounded,
                                  size: 76,
                                  color: AppColors.brandContrast,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration:
                            AppColors.flatIconBadgeDecoration(borderRadius: 10),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.bolt_rounded,
                              color: AppColors.brandContrast,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Ensure charging cable is securely latched before starting.',
                                style: TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 12.5,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: UtilityPrimaryButton(
                label: 'Start Charging Session',
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EvChargingProgressScreen(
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
      ),
    );
  }
}
