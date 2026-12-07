import 'package:flutter/material.dart';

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
                  color: Color(0xFF00392F),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.shield, color: Colors.white, size: 16), // Approximation of the premium icon
              )
            : Icon(icon, color: const Color(0xFF00392F)),
          title: Text(
            title,
            style: const TextStyle(
              fontFamily: 'Microgramma',
              fontWeight: FontWeight.w500,
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
          trailing: showTrailing ? const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black54) : null,
        ),
        const Divider(color: Color(0xFFE8E8E8), height: 1),
      ],
    );
  }
}
