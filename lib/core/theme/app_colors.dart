import 'package:flutter/material.dart';

/// Centralized OBpark redesign color palette tokens.
class AppColors {
  AppColors._();

  // Brand
  static const Color brandPrimary = Color(0xFFD5E24A); // Main Brand Identity
  static const Color brandContrast = Color(0xFF2A2720); // Logo contrast, secondary buttons, icons, headings

  // Backgrounds & Surfaces
  static const Color background = Color(0xFFF4F6F5); // Soft Near-White App Background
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

  // Frosted Glass & Neumorphic Helpers
  static const Color secondarySurfaceBadge = Color(0x38839D92);
  static const Color frostedDivider = Color(0x52839D92);
  static const Color frostedFieldFill = Color(0xFFFFFFFF);

  static const LinearGradient primaryBannerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD5E24A), Color(0xFFC6D43B)],
  );

  /// Clean elevated card decoration for `#F4F6F5` near-white background.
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
                brandPrimary.withValues(alpha: 0.20),
                Colors.white,
              ]
            : const [
                Color(0xFFFFFFFF),
                Color(0xFFFAFBFB),
              ],
      ),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: selected ? brandContrast : const Color(0xFFE3EAE6),
        width: selected ? 1.6 : 1.0,
      ),
      boxShadow: [
        BoxShadow(
          color: textPrimary.withValues(alpha: selected ? 0.10 : 0.065),
          blurRadius: selected ? 18 : 16,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  /// Soft neumorphic decoration with dual highlight & depth shadows on `#F4F6F5`.
  static BoxDecoration neumorphicDecoration({
    double borderRadius = 20.0,
    bool isCircle = false,
  }) {
    return BoxDecoration(
      shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
      borderRadius: isCircle ? null : BorderRadius.circular(borderRadius),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFF8FAF9),
          Color(0xFFEDF1EE),
        ],
      ),
      border: Border.all(
        color: Colors.white.withValues(alpha: 0.75),
        width: 1.0,
      ),
      boxShadow: [
        const BoxShadow(
          color: Colors.white,
          offset: Offset(-6, -6),
          blurRadius: 14,
        ),
        BoxShadow(
          color: const Color(0xFF1F2D2A).withValues(alpha: 0.12),
          offset: const Offset(6, 6),
          blurRadius: 14,
        ),
      ],
    );
  }

  /// Soft neumorphic raised tile decoration for service grids on `#F4F6F5`.
  static BoxDecoration tactileTileDecoration({
    double borderRadius = 18.0,
  }) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: Colors.white,
        width: 1.2,
      ),
      boxShadow: [
        const BoxShadow(
          color: Colors.white,
          offset: Offset(-4, -4),
          blurRadius: 10,
        ),
        BoxShadow(
          color: const Color(0xFF1F2D2A).withValues(alpha: 0.085),
          offset: const Offset(4, 5),
          blurRadius: 12,
        ),
      ],
    );
  }

  /// Refined claymorphic pillow decoration for Profile cards and pills on `#F4F6F5`.
  static BoxDecoration claymorphicDecoration({
    double borderRadius = 28.0,
    bool isCircle = false,
  }) {
    return BoxDecoration(
      shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
      borderRadius: isCircle ? null : BorderRadius.circular(borderRadius),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFFFFFFF),
          Color(0xFFEFF4F0),
        ],
      ),
      border: Border.all(
        color: Colors.white,
        width: 2.2,
      ),
      boxShadow: [
        const BoxShadow(
          color: Colors.white,
          offset: Offset(-4, -4),
          blurRadius: 10,
        ),
        BoxShadow(
          color: const Color(0xFF1F2D2A).withValues(alpha: 0.10),
          offset: const Offset(0, 12),
          blurRadius: 24,
        ),
        BoxShadow(
          color: const Color(0xFF1F2D2A).withValues(alpha: 0.05),
          offset: const Offset(0, 4),
          blurRadius: 8,
        ),
      ],
    );
  }

  /// Subtle skeuomorphic tactile decoration for primary lime CTAs & banners.
  static BoxDecoration skeuomorphicCtaDecoration({
    double borderRadius = 18.0,
  }) {
    return BoxDecoration(
      gradient: primaryBannerGradient,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: Colors.white.withValues(alpha: 0.55),
        width: 1.2,
      ),
      boxShadow: [
        BoxShadow(
          color: brandPrimary.withValues(alpha: 0.34),
          offset: const Offset(0, 6),
          blurRadius: 14,
        ),
        BoxShadow(
          color: textPrimary.withValues(alpha: 0.08),
          offset: const Offset(0, 3),
          blurRadius: 8,
        ),
      ],
    );
  }

  /// Shared translucent Liquid Glass decoration matching the floating navbar.
  /// Pair with `ClipRRect(borderRadius: ...)` and `BackdropFilter(sigmaX: 20, sigmaY: 20)`.
  static BoxDecoration liquidGlassDecoration({
    double borderRadius = 28.0,
  }) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.46),
          Colors.white.withValues(alpha: 0.24),
          const Color(0xFFF2F5F3).withValues(alpha: 0.36),
        ],
      ),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: Colors.white.withValues(alpha: 0.78),
        width: 1.15,
      ),
      boxShadow: [
        BoxShadow(
          color: textPrimary.withValues(alpha: 0.10),
          blurRadius: 22,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }
}
