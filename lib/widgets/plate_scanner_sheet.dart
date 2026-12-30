import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/services/plate_scanner_service.dart';
import 'package:ob_park/widgets/liquid_glass_bottom_sheet.dart';
import 'package:ob_park/widgets/pressable.dart';

enum _PlateScanMode { cameraOcr, qrCode, galleryOcr }

/// Presents a clean anchored scanner picker (Camera Plate OCR, QR/HSRP Scan,
/// or Gallery Photo OCR) and returns the extracted registration plate.
Future<String?> scanVehiclePlate(
  BuildContext context, {
  GlobalKey? anchorKey,
}) async {
  final mode = await _pickScanMode(context, anchorKey: anchorKey);
  if (mode == null || !context.mounted) return null;

  switch (mode) {
    case _PlateScanMode.cameraOcr:
      return _scanViaImagePicker(context, ImageSource.camera);
    case _PlateScanMode.galleryOcr:
      return _scanViaImagePicker(context, ImageSource.gallery);
    case _PlateScanMode.qrCode:
      return Navigator.push<String>(
        context,
        MaterialPageRoute(builder: (_) => const _PlateQrScannerScreen()),
      );
  }
}

Future<_PlateScanMode?> _pickScanMode(
  BuildContext context, {
  GlobalKey? anchorKey,
}) {
  Widget buildMenuContent(BuildContext menuCtx) {
    const items = [
      (
        mode: _PlateScanMode.cameraOcr,
        title: 'Scan Number Plate',
        subtitle: 'Take photo to auto-read plate text',
        icon: Icons.camera_alt_outlined,
      ),
      (
        mode: _PlateScanMode.qrCode,
        title: 'Scan Plate / HSRP QR',
        subtitle: 'Scan vehicle or windshield QR tag',
        icon: Icons.qr_code_scanner_rounded,
      ),
      (
        mode: _PlateScanMode.galleryOcr,
        title: 'Upload from Gallery',
        subtitle: 'Pick number plate photo from gallery',
        icon: Icons.photo_library_outlined,
      ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Scan Registration Plate',
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(menuCtx),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: AppColors.brandContrast,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...items.map(
            (opt) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Pressable(
                onTap: () => Navigator.pop(menuCtx, opt.mode),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE3E9E7)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        opt.icon,
                        size: 20,
                        color: AppColors.brandContrast,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              opt.title,
                              style: const TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              opt.subtitle,
                              style: const TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  if (anchorKey != null) {
    return showAnchoredGlassMenu<_PlateScanMode>(
      context: context,
      anchorKey: anchorKey,
      maxHeight: 320,
      minWidth: 260,
      horizontalInset: 18,
      useBlur: false,
      surfaceDecoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8E6), width: 1.1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A2521).withValues(alpha: 0.14),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      builder: buildMenuContent,
    );
  }

  return showDialog<_PlateScanMode>(
    context: context,
    builder: (dialogCtx) => Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: buildMenuContent(dialogCtx),
    ),
  );
}

Future<String?> _scanViaImagePicker(
  BuildContext context,
  ImageSource source,
) async {
  try {
    final picked = await ImagePicker().pickImage(
      source: source,
      imageQuality: 90,
      preferredCameraDevice: CameraDevice.rear,
    );
    if (picked == null) return null;

    final plate = await PlateScannerService.scanPlateFromImagePath(picked.path);
    if (plate != null && plate.isNotEmpty) {
      return plate;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Could not detect a valid number plate. Try a clearer angle or enter manually.',
            ),
          ),
        );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(content: Text('Plate scan failed: $e')),
        );
    }
  }
  return null;
}

class _PlateQrScannerScreen extends StatefulWidget {
  const _PlateQrScannerScreen();

  @override
  State<_PlateQrScannerScreen> createState() => _PlateQrScannerScreenState();
}

class _PlateQrScannerScreenState extends State<_PlateQrScannerScreen> {
  final MobileScannerController _controller = MobileScannerController();
  bool _handled = false;
  bool _torchOn = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null || raw.trim().isEmpty) continue;
      final plate = PlateScannerService.extractPlateFromText(raw);
      if (plate != null && plate.isNotEmpty) {
        _handled = true;
        Navigator.pop(context, plate);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () async {
                      await _controller.toggleTorch();
                      if (mounted) {
                        setState(() => _torchOn = !_torchOn);
                      }
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _torchOn
                            ? Icons.flash_on_rounded
                            : Icons.flash_off_rounded,
                        color:
                            _torchOn ? AppColors.brandPrimary : Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 48),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Point camera at the vehicle or HSRP QR tag',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
