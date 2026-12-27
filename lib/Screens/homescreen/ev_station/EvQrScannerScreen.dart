import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/models/EvStationModel.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'EvStartChargingScreen.dart';

class EvQrScannerScreen extends StatefulWidget {
  final EvStationModel station;
  final double amount;
  final double powerKw;
  final String? vehicleLabel;

  const EvQrScannerScreen({
    super.key,
    required this.station,
    required this.amount,
    this.powerKw = 22.0,
    this.vehicleLabel,
  });

  @override
  State<EvQrScannerScreen> createState() => _EvQrScannerScreenState();
}

class _EvQrScannerScreenState extends State<EvQrScannerScreen> {
  final MobileScannerController _cameraController = MobileScannerController();
  bool _hasScanned = false;

  @override
  void dispose() {
    _cameraController.dispose();
    super.dispose();
  }

  void _proceedToStart() {
    if (_hasScanned) return;
    setState(() => _hasScanned = true);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => EvStartChargingScreen(
          station: widget.station,
          amount: widget.amount,
          powerKw: widget.powerKw,
          vehicleLabel: widget.vehicleLabel,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          MobileScanner(
            controller: _cameraController,
            onDetect: (capture) {
              if (_hasScanned) return;
              if (capture.barcodes.isNotEmpty) {
                _proceedToStart();
              }
            },
          ),
          Center(
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.brandPrimary, width: 2.5),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Pressable(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            color: AppColors.brandContrast,
                            size: 20,
                          ),
                        ),
                      ),
                      const Expanded(
                        child: Text(
                          'Scan Charger QR',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                  const Spacer(),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration:
                            AppColors.liquidGlassDecoration(borderRadius: 14),
                        child: Column(
                          children: [
                            Text(
                              widget.station.name,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Align the charger QR inside the frame to connect.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Pressable(
                              onTap: _proceedToStart,
                              child: Container(
                                width: double.infinity,
                                height: 44,
                                decoration: AppColors.skeuomorphicCtaDecoration(
                                    borderRadius: 10),
                                alignment: Alignment.center,
                                child: const Text(
                                  'Connect Charger Manually',
                                  style: TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.brandContrast,
                                  ),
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
            ),
          ),
        ],
      ),
    );
  }
}
