import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class CustomBackButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Color? color;
  final Color? iconColor;

  const CustomBackButton({
    super.key,
    this.onPressed,
    this.color = Colors.white,
    this.iconColor = AppColors.brandContrast,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed ?? () => Navigator.pop(context),
      icon: Icon(
        Icons.arrow_back,
        size: 24,
        color: iconColor ?? AppColors.brandContrast,
      ),
    );
  }
}
