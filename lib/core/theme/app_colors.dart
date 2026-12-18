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
}
