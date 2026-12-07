import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import '../../services/notification_service.dart';
import '../bookings/MyBookingsScreen.dart';
import 'SavedAddressScreen.dart';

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
          backgroundColor: const Color(0xFF00392F),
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const CustomBackButton(),
        title: const Text(
          'Settings',
          style: TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF00392F),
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
              activeTrackColor: const Color(0xFF00392F),
              onChanged: _isUpdatingPref ? null : _toggleNotifications,
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF0F0F0)),
          _settingsTile(
            icon: Icons.directions_car_outlined,
            title: 'My Bookings',
            trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Color(0xFFCCCCCC)),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MyBookingsScreen()),
              );
            },
          ),
          const Divider(height: 1, color: Color(0xFFF0F0F0)),
          _settingsTile(
            icon: Icons.location_on_outlined,
            title: 'Saved Addresses',
            trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Color(0xFFCCCCCC)),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SavedAddressScreen()),
              );
            },
          ),
          const Divider(height: 1, color: Color(0xFFF0F0F0)),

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
          const Divider(height: 1, color: Color(0xFFF0F0F0)),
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
          fontFamily: 'Microgramma',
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
    Color iconColor = const Color(0xFF00392F),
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
                  fontFamily: 'Microgramma',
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
