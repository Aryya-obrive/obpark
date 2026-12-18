import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';

/// Circular driver avatar that renders [photoUrl] when available and falls back
/// to driver initials or a person icon if missing or if image loading fails.
class DriverAvatar extends StatelessWidget {
  final String? photoUrl;
  final String? driverName;
  final double size;
  final Color backgroundColor;
  final Color borderColor;
  final Color iconColor;
  final double borderWidth;

  const DriverAvatar({
    super.key,
    this.photoUrl,
    this.driverName,
    this.size = 54,
    this.backgroundColor = AppColors.secondarySurface,
    this.borderColor = AppColors.border,
    this.iconColor = AppColors.brandPrimary,
    this.borderWidth = 1.5,
  });

  String? get _initials {
    final name = driverName?.trim() ?? '';
    if (name.isEmpty || name == 'OBCREW Driver') return null;
    final parts = name.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return parts.first[0].toUpperCase();
  }

  Widget _buildFallback() {
    final initials = _initials;
    if (initials != null) {
      return Center(
        child: Text(
          initials,
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: size * 0.34,
            fontWeight: FontWeight.bold,
            color: iconColor,
          ),
        ),
      );
    }
    return Icon(Icons.person, size: size * 0.65, color: iconColor);
  }

  @override
  Widget build(BuildContext context) {
    final url = photoUrl?.trim();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: backgroundColor,
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      child: ClipOval(
        child: (url != null && url.isNotEmpty)
            ? Image.network(
                url,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildFallback(),
              )
            : _buildFallback(),
      ),
    );
  }
}
