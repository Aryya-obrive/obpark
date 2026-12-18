import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import '../../services/notification_service.dart';
import '../bookings/MyBookingsScreen.dart';
import 'SavedAddressScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _isUpdatingPref = false;

  @override
  void initState() {
    super.initState();
    _loadNotificationPreference();
  }

  Future<void> _loadNotificationPreference() async {
    final enabled = await NotificationService.instance.fetchPushNotificationSetting();
    if (enabled != null && mounted) {
      setState(() => _notificationsEnabled = enabled);
    }
  }

  Future<void> _toggleNotifications(bool value) async {
    if (_isUpdatingPref) return;
    setState(() {
      _notificationsEnabled = value;
      _isUpdatingPref = true;
    });

    await NotificationService.instance.updatePushNotificationSetting(value);

    if (mounted) {
      setState(() => _isUpdatingPref = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.darkBackground,
          content: Text(
            value
                ? 'Push notifications enabled'
                : 'Push notifications disabled',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const CustomBackButton(),
        title: const Text(
          'Settings',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        children: [
          // --- Preferences ---
          _sectionHeader('Preferences'),
          Container(
            decoration: AppColors.frostedDecoration(borderRadius: 20),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                _settingsTile(
                  icon: Icons.notifications_outlined,
                  title: 'Push Notifications',
                  trailing: Switch(
                    value: _notificationsEnabled,
                    activeThumbColor: AppColors.brandContrast,
                    activeTrackColor: AppColors.brandPrimary,
                    onChanged: _isUpdatingPref ? null : _toggleNotifications,
                  ),
                ),
                const Divider(height: 1, color: AppColors.frostedDivider),
                _settingsTile(
                  icon: Icons.directions_car_outlined,
                  title: 'My Bookings',
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MyBookingsScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, color: AppColors.frostedDivider),
                _settingsTile(
                  icon: Icons.location_on_outlined,
                  title: 'Saved Addresses',
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SavedAddressScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          // --- Account ---
          const SizedBox(height: 24),
          _sectionHeader('Account'),
          Container(
            decoration: AppColors.frostedDecoration(borderRadius: 20),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: _settingsTile(
              icon: Icons.delete_outline,
              title: 'Delete Account',
              iconColor: AppColors.error,
              titleColor: AppColors.error,
              onTap: () => Navigator.pop(context),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontFamily: 'HelveticaNeue',
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required String title,
    Widget? trailing,
    VoidCallback? onTap,
    Color iconColor = AppColors.brandContrast,
    Color titleColor = AppColors.textPrimary,
  }) {
    final badgeColor = iconColor == AppColors.error
        ? AppColors.error.withValues(alpha: 0.12)
        : AppColors.secondarySurfaceBadge;
    return Pressable(
      onTap: onTap,
      enabled: onTap != null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: titleColor,
                ),
              ),
            ),
            if (trailing != null) trailing,
            if (trailing == null && onTap != null)
              const Icon(
                Icons.arrow_forward_ios,
                color: AppColors.textSecondary,
                size: 14,
              ),
          ],
        ),
      ),
    );
  }
}
