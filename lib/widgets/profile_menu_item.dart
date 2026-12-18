import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isCustomIcon;
  final bool showTrailing;
  final VoidCallback? onTap;

  const ProfileMenuItem({
    super.key,
    required this.icon,
    required this.title,
    this.isCustomIcon = false,
    this.showTrailing = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          contentPadding: EdgeInsets.zero,
          leading: isCustomIcon 
            ? Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: AppColors.brandPrimary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.shield, color: AppColors.brandContrast, size: 16), // Approximation of the premium icon
              )
            : Icon(icon, color: AppColors.brandContrast),
          title: Text(
            title,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontWeight: FontWeight.w500,
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
          trailing: showTrailing ? const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black54) : null,
        ),
        const Divider(color: AppColors.border, height: 1),
      ],
    );
  }
}
