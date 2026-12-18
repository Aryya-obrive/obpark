import 'package:flutter/material.dart';

/// Centralized OBpark redesign color palette tokens.
class AppColors {
  AppColors._();

  // Brand
  static const Color brandPrimary = Color(0xFFD5E24A); // Main Brand Identity
  static const Color brandContrast = Color(0xFF2A2720); // Logo contrast, secondary buttons, icons, headings

  // Backgrounds & Surfaces
  static const Color background = Color(0xFFD0DDD4); // App Background
  static const Color surface = Color(0xFFFFFFFF); // Surface (cards, sheets, dialogs, nav bar)
  static const Color secondarySurface = Color(0xFFE3ECE7); // Soft Secondary Surface tint for chips/banners
  static const Color secondarySurfaceMuted = Color(0xFF839D92); // Muted Sage Secondary Surface
  static const Color darkBackground = Color(0xFF101817); // Dark Background (dark accents/overlays)

  // Text & Borders
  static const Color textPrimary = Color(0xFF263431); // Primary Text
  static const Color textSecondary = Color(0xFF78857F); // Secondary Text
  static const Color border = Color(0xFFA3B197); // Border & Dividers

  // Semantic Status
  static const Color success = Color(0xFF23865A); // Success
  static const Color warning = Color(0xFFE99A35); // Warning
  static const Color error = Color(0xFFD94B45); // Error

  // Frosted Sage-Glass Helpers
  static const Color secondarySurfaceBadge = Color(0x38839D92);
  static const Color frostedDivider = Color(0x52839D92);
  static const Color frostedFieldFill = Color(0xA6FFFFFF);

  static const LinearGradient primaryBannerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD5E24A), Color(0xFFC6D43B)],
  );

  /// Translucent frosted sage-glass card decoration matching `#D0DDD4`.
  static BoxDecoration frostedDecoration({
    bool selected = false,
    double borderRadius = 20.0,
  }) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: selected
            ? [
                brandPrimary.withValues(alpha: 0.22),
                Colors.white.withValues(alpha: 0.84),
              ]
            : [
                Colors.white.withValues(alpha: 0.72),
                const Color(0xFFEAF2EF).withValues(alpha: 0.86),
              ],
      ),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: selected
            ? brandContrast
            : Colors.white.withValues(alpha: 0.84),
        width: selected ? 1.6 : 1.1,
      ),
      boxShadow: [
        BoxShadow(
          color: textPrimary.withValues(alpha: selected ? 0.10 : 0.06),
          blurRadius: selected ? 18 : 16,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }
}
