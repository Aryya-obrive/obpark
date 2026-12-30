import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/data/services/customer_garage_service.dart';
import 'package:ob_park/data/services/media_upload_service.dart';
import 'package:ob_park/widgets/liquid_glass_bottom_sheet.dart';
import 'package:ob_park/widgets/plate_scanner_sheet.dart';
import 'package:ob_park/widgets/pressable.dart';

/// Uppercase input formatter for Indian vehicle registration numbers.
class UpperCasePlateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}

/// Unified header bar for Car Services, Insurance, PUCC, Challan & Vehicle Details
/// matching the `#F4F6F5` near-white canvas and neumorphic circle buttons.
class UtilityAppBar extends StatelessWidget {
  final String title;
  final String? badgeLabel;
  final String supportTitle;
  final String supportBody;
  final List<String> supportPoints;
  final VoidCallback? onBack;
  final Widget? trailingWidget;

  const UtilityAppBar({
    super.key,
    required this.title,
    this.badgeLabel,
    this.supportTitle = 'OBPARK Assistance',
    this.supportBody =
        'All vehicle lookup data is fetched live from verified transport records.',
    this.supportPoints = const [
      'Use your saved garage vehicles for quick one-tap lookups.',
      'Ensure registration number matches your RC without extra spaces.',
      'For unresolved issues, reach support from Profile > Settings.',
    ],
    this.onBack,
    this.trailingWidget,
  });

  @override
  Widget build(BuildContext context) {
    final supportKey = GlobalKey();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Row(
            children: [
              Pressable(
                onTap: onBack ?? () => Navigator.pop(context),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: AppColors.neumorphicDecoration(isCircle: true),
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    size: 20,
                    color: AppColors.brandContrast,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              trailingWidget ??
                  Pressable(
                    onTap: () => showAnchoredSupportMenu(
                      context: context,
                      anchorKey: supportKey,
                      title: supportTitle,
                      body: supportBody,
                      points: supportPoints,
                    ),
                    child: Container(
                      key: supportKey,
                      width: 40,
                      height: 40,
                      decoration:
                          AppColors.neumorphicDecoration(isCircle: true),
                      child: const Icon(
                        Icons.headset_mic_outlined,
                        size: 19,
                        color: AppColors.brandContrast,
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Anchored Liquid Glass support/info popup blooming from [anchorKey].
Future<void> showAnchoredSupportMenu({
  required BuildContext context,
  required GlobalKey anchorKey,
  required String title,
  required String body,
  List<String> points = const [],
}) {
  return showAnchoredGlassMenu<void>(
    context: context,
    anchorKey: anchorKey,
    minWidth: 280,
    maxHeight: 340,
    builder: (ctx) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.brandPrimary.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.support_agent_rounded,
                    size: 18,
                    color: AppColors.brandContrast,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => Navigator.pop(ctx),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              body,
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 12.5,
                height: 1.45,
                color: AppColors.textPrimary,
              ),
            ),
            if (points.isNotEmpty) ...[
              const SizedBox(height: 12),
              ...points.map(
                (p) => Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 5),
                        child: Icon(
                          Icons.circle,
                          size: 6,
                          color: AppColors.success,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          p,
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 12,
                            height: 1.35,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    },
  );
}

/// Anchored Liquid Glass list picker blooming directly from [anchorKey].
Future<T?> showAnchoredOptionMenu<T>({
  required BuildContext context,
  required GlobalKey anchorKey,
  required String title,
  required List<({T value, String label, String? subtitle, IconData? icon})>
      options,
  T? selectedValue,
}) {
  return showAnchoredGlassMenu<T>(
    context: context,
    anchorKey: anchorKey,
    minWidth: 240,
    maxHeight: 360,
    builder: (ctx) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Text(
                title,
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const Divider(color: AppColors.frostedDivider, height: 14),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: options.length,
                separatorBuilder: (_, __) => const SizedBox(height: 6),
                itemBuilder: (_, index) {
                  final opt = options[index];
                  final isSelected = opt.value == selectedValue;
                  return InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => Navigator.pop(ctx, opt.value),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.brandPrimary.withValues(alpha: 0.35)
                            : Colors.white.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.brandContrast
                              : Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                      child: Row(
                        children: [
                          if (opt.icon != null) ...[
                            Icon(
                              opt.icon,
                              size: 18,
                              color: AppColors.brandContrast,
                            ),
                            const SizedBox(width: 10),
                          ],
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  opt.label,
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                if (opt.subtitle != null &&
                                    opt.subtitle!.isNotEmpty)
                                  Text(
                                    opt.subtitle!,
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            const Icon(
                              Icons.check_circle_rounded,
                              size: 18,
                              color: AppColors.brandContrast,
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Anchored Liquid Glass popup that lets users pick a saved vehicle from
/// `CustomerGarageService().getVehicles()` or enter one manually.
Future<CustomerVehicleDto?> showSavedVehicleGlassPicker({
  required BuildContext context,
  required GlobalKey anchorKey,
  List<CustomerVehicleDto>? preloadedVehicles,
}) async {
  List<CustomerVehicleDto> vehicles = preloadedVehicles ?? [];
  String? loadError;

  if (preloadedVehicles == null) {
    try {
      vehicles = await CustomerGarageService().getVehicles();
    } catch (e) {
      loadError = 'Unable to load saved vehicles right now.';
    }
  }

  if (!context.mounted) return null;

  return showAnchoredGlassMenu<CustomerVehicleDto>(
    context: context,
    anchorKey: anchorKey,
    minWidth: 260,
    maxHeight: 340,
    builder: (ctx) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.directions_car_filled_rounded,
                  size: 18,
                  color: AppColors.brandContrast,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Select Saved Vehicle',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => Navigator.pop(ctx),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const Divider(color: AppColors.frostedDivider, height: 16),
            if (loadError != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  loadError,
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              )
            else if (vehicles.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'No vehicles saved in your garage yet. Type your registration number manually above or add one in Profile > Vehicle Info.',
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 12,
                    height: 1.4,
                    color: AppColors.textSecondary,
                  ),
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: vehicles.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, index) {
                    final v = vehicles[index];
                    return InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => Navigator.pop(ctx, v),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.brandPrimary
                                    .withValues(alpha: 0.35),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                v.registrationNumber,
                                style: const TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.brandContrast,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                v.displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            if (v.isDefault)
                              const Icon(
                                Icons.star_rounded,
                                size: 16,
                                color: AppColors.brandContrast,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      );
    },
  );
}

/// Anchored Liquid Glass source chooser for Camera / Gallery and real upload
/// via `MediaUploadService.uploadGeneralMedia`. Returns the uploaded `publicUrl`,
/// or `null` if cancelled or failed (showing an informative SnackBar on error).
Future<String?> pickAndUploadDocumentWithGlassMenu({
  required BuildContext context,
  required GlobalKey anchorKey,
  required String documentTitle,
}) async {
  final source = await showAnchoredOptionMenu<ImageSource>(
    context: context,
    anchorKey: anchorKey,
    title: 'Upload $documentTitle',
    options: const [
      (
        value: ImageSource.camera,
        label: 'Take Photo',
        subtitle: 'Use camera to capture clear document',
        icon: Icons.camera_alt_outlined,
      ),
      (
        value: ImageSource.gallery,
        label: 'Choose from Gallery',
        subtitle: 'Select an existing image from your device',
        icon: Icons.photo_library_outlined,
      ),
    ],
  );

  if (source == null || !context.mounted) return null;

  final picker = ImagePicker();
  final XFile? picked = await picker.pickImage(
    source: source,
    imageQuality: 85,
    maxWidth: 1800,
  );
  if (picked == null || !context.mounted) return null;

  try {
    final publicUrl =
        await MediaUploadService().uploadGeneralMedia(File(picked.path));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$documentTitle uploaded successfully.'),
          backgroundColor: AppColors.success,
        ),
      );
    }
    return publicUrl;
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to upload $documentTitle: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
    return null;
  }
}

/// Sharp-edged neumorphic vehicle registration entry card with an anchored
/// Liquid Glass Saved-Vehicle picker and skeuomorphic CTA button.
class UtilityPlateEntryCard extends StatelessWidget {
  final String kicker;
  final String ctaLabel;
  final TextEditingController controller;
  final VoidCallback onSubmit;
  final String? footerBadge;
  final List<CustomerVehicleDto>? savedVehicles;
  final ValueChanged<CustomerVehicleDto>? onVehicleSelected;

  const UtilityPlateEntryCard({
    super.key,
    required this.kicker,
    required this.ctaLabel,
    required this.controller,
    required this.onSubmit,
    this.footerBadge,
    this.savedVehicles,
    this.onVehicleSelected,
  });

  @override
  Widget build(BuildContext context) {
    final pickerKey = GlobalKey();
    final scanKey = GlobalKey();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppColors.neumorphicDecoration(borderRadius: 12),
      child: Column(
        children: [
          Text(
            kicker,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'OBPARK',
            style: TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.8,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFD8E1DC), width: 1.2),
            ),
            child: Row(
              children: [
                Container(
                  width: 68,
                  decoration: const BoxDecoration(
                    color: AppColors.brandPrimary,
                    borderRadius:
                        BorderRadius.horizontal(left: Radius.circular(9)),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'IND',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: AppColors.brandContrast,
                    ),
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: controller,
                    textCapitalization: TextCapitalization.characters,
                    inputFormatters: [UpperCasePlateFormatter()],
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: 1.6,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'ENTER VEHICLE NO.',
                      hintStyle: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFAEB9B3),
                        letterSpacing: 1.1,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 14),
                    ),
                  ),
                ),
                Pressable(
                  onTap: () async {
                    final scanned = await scanVehiclePlate(
                      context,
                      anchorKey: scanKey,
                    );
                    if (scanned != null && scanned.trim().isNotEmpty) {
                      controller.text = scanned.trim().toUpperCase();
                    }
                  },
                  child: Container(
                    key: scanKey,
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: AppColors.secondarySurface,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.qr_code_scanner_rounded,
                      size: 16,
                      color: AppColors.brandContrast,
                    ),
                  ),
                ),
                Pressable(
                  onTap: () async {
                    final chosen = await showSavedVehicleGlassPicker(
                      context: context,
                      anchorKey: pickerKey,
                      preloadedVehicles: savedVehicles,
                    );
                    if (chosen != null) {
                      controller.text = chosen.registrationNumber.toUpperCase();
                      onVehicleSelected?.call(chosen);
                    }
                  },
                  child: Container(
                    key: pickerKey,
                    margin: const EdgeInsets.only(right: 8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: AppColors.secondarySurface,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.directions_car_outlined,
                          size: 14,
                          color: AppColors.brandContrast,
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 16,
                          color: AppColors.brandContrast,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Pressable(
            onTap: onSubmit,
            child: Container(
              width: double.infinity,
              height: 50,
              decoration: AppColors.skeuomorphicCtaDecoration(borderRadius: 10),
              alignment: Alignment.center,
              child: Text(
                ctaLabel,
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.brandContrast,
                ),
              ),
            ),
          ),
          if (footerBadge != null && footerBadge!.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.secondarySurface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                footerBadge!,
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandContrast,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Reusable empty/unavailable card with neumorphic elevation and sharp edges.
class UtilityEmptyStateCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const UtilityEmptyStateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: AppColors.neumorphicDecoration(borderRadius: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: AppColors.claymorphicDecoration(borderRadius: 12),
            child: Icon(icon, size: 26, color: AppColors.brandContrast),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 12.5,
              height: 1.45,
              color: AppColors.textSecondary,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 16),
            Pressable(
              onTap: onAction!,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
                decoration:
                    AppColors.skeuomorphicCtaDecoration(borderRadius: 10),
                child: Text(
                  actionLabel!,
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brandContrast,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Shared primary CTA button in OBPARK skeuomorphic lime style.
class UtilityPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool enabled;

  const UtilityPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: enabled ? (onPressed ?? () {}) : () {},
      child: Opacity(
        opacity: enabled ? 1.0 : 0.45,
        child: Container(
          width: double.infinity,
          height: 52,
          decoration: AppColors.skeuomorphicCtaDecoration(borderRadius: 10),
          alignment: Alignment.center,
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.brandContrast,
            ),
          ),
        ),
      ),
    );
  }
}
