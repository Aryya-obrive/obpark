import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../models/EvStationModel.dart';
import 'EvStartChargingScreen.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class EvQrScannerScreen extends StatefulWidget {
  final EvStationModel station;
  final double amount;

  const EvQrScannerScreen({
    super.key, 
    required this.station,
    required this.amount,
  });

  @override
  State<EvQrScannerScreen> createState() => _EvQrScannerScreenState();
}

class _EvQrScannerScreenState extends State<EvQrScannerScreen> {
  MobileScannerController cameraController = MobileScannerController();
  bool _hasScanned = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          MobileScanner(
            controller: cameraController,
            onDetect: (capture) {
              if (_hasScanned) return;
              
              final List<Barcode> barcodes = capture.barcodes;
              if (barcodes.isNotEmpty) {
                setState(() {
                  _hasScanned = true;
                });
                
                // Navigate to the next screen upon successful scan
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EvStartChargingScreen(
                      station: widget.station,
                      amount: widget.amount,
                    ),
                  ),
                );
              }
            },
          ),
          
          // Custom Overlay
          _buildOverlay(context),
          
          // Back button and App Bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                children: [
                  CustomBackButton(),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Scan QR to Charge',
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 38), // Balance for the back button
                ],
              ),
            ),
          ),
          
          // Instructions at bottom
          Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: Column(
              children: const [
                Icon(Icons.qr_code_scanner, color: Colors.white, size: 40),
                SizedBox(height: 16),
                Text(
                  'Point camera at the charger\'s QR code',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverlay(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scanAreaSize = constraints.maxWidth * 0.7;
        return Stack(
          children: [
            ColorFiltered(
              colorFilter: ColorFilter.mode(Colors.black.withValues(alpha: 0.7), BlendMode.srcOut),
              child: Stack(
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.black,
                      backgroundBlendMode: BlendMode.dstOut,
                    ),
                  ),
                  Center(
                    child: Container(
                      height: scanAreaSize,
                      width: scanAreaSize,
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Center(
              child: Container(
                height: scanAreaSize,
                width: scanAreaSize,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.success, width: 3),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }
}
