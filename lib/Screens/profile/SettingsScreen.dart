import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import '../../services/notification_service.dart';
import '../bookings/MyBookingsScreen.dart';
import 'SavedAddressScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';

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
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const CustomBackButton(),
        title: const Text(
          'Settings',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        children: [
          // --- Preferences ---
          _sectionHeader('Preferences'),
          _settingsTile(
            icon: Icons.notifications_outlined,
            title: 'Push Notifications',
            trailing: Switch(
              value: _notificationsEnabled,
              activeTrackColor: AppColors.brandPrimary,
              onChanged: _isUpdatingPref ? null : _toggleNotifications,
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          _settingsTile(
            icon: Icons.directions_car_outlined,
            title: 'My Bookings',
            trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.border),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MyBookingsScreen()),
              );
            },
          ),
          const Divider(height: 1, color: AppColors.border),
          _settingsTile(
            icon: Icons.location_on_outlined,
            title: 'Saved Addresses',
            trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.border),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SavedAddressScreen()),
              );
            },
          ),
          const Divider(height: 1, color: AppColors.border),

          // --- Account ---
          const SizedBox(height: 24),
          _sectionHeader('Account'),
          _settingsTile(
            icon: Icons.delete_outline,
            title: 'Delete Account',
            iconColor: Colors.red,
            titleColor: Colors.red,
            onTap: () => Navigator.pop(context),
          ),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontFamily: 'HelveticaNeue',
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Colors.black45,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required String title,
    Widget? trailing,
    VoidCallback? onTap,
    Color iconColor = AppColors.brandPrimary,
    Color titleColor = Colors.black87,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 22),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: titleColor,
                ),
              ),
            ),
            if (trailing != null) trailing,
            if (trailing == null && onTap != null)
              const Icon(Icons.chevron_right, color: Colors.black26, size: 20),
          ],
        ),
      ),
    );
  }
}
