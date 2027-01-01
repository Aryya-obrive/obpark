import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Centralizes startup batch permission requests and denied-permission prompts.
class AppPermissionService {
  AppPermissionService._();
  static final AppPermissionService instance = AppPermissionService._();

  static const String _initialPromptKey = 'has_requested_initial_permissions_v1';

  bool _isRequestingInitial = false;

  /// All runtime permissions needed across OBPARK features.
  static const List<Permission> initialPermissions = [
    Permission.locationWhenInUse,
    Permission.camera,
    Permission.microphone,
    Permission.notification,
  ];

  /// Requests all core runtime permissions once on fresh install or after
  /// clearing app data. Subsequent launches skip re-prompting automatically.
  Future<void> requestAllInitialPermissionsOnce() async {
    if (_isRequestingInitial) return;
    _isRequestingInitial = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_initialPromptKey) == true) return;
      await prefs.setBool(_initialPromptKey, true);
      await initialPermissions.request();
    } catch (_) {
      // Ignore platform/test environment errors so startup is never blocked.
    } finally {
      _isRequestingInitial = false;
    }
  }

  /// Ensures location permission is granted before using GPS or selecting
  /// current location. Shows a clear permission-required dialog if denied.
  Future<bool> ensureLocationPermission(
    BuildContext context, {
    String actionDescription = 'select your location',
  }) {
    return ensurePermission(
      context,
      permission: Permission.locationWhenInUse,
      permissionLabel: 'Location',
      actionDescription: actionDescription,
      icon: Icons.location_on_rounded,
    );
  }

  /// Ensures microphone permission is granted before voice search.
  Future<bool> ensureMicrophonePermission(
    BuildContext context, {
    String actionDescription = 'use voice search',
  }) {
    return ensurePermission(
      context,
      permission: Permission.microphone,
      permissionLabel: 'Microphone',
      actionDescription: actionDescription,
      icon: Icons.mic_rounded,
    );
  }

  /// Checks and requests [permission]; if denied, shows a modal explaining that
  /// access was denied and the user must allow the permission to continue.
  Future<bool> ensurePermission(
    BuildContext context, {
    required Permission permission,
    required String permissionLabel,
    required String actionDescription,
    IconData icon = Icons.verified_user_rounded,
  }) async {
    var status = await permission.status;
    if (status.isGranted || status.isLimited) return true;

    if (status.isDenied) {
      status = await permission.request();
      if (status.isGranted || status.isLimited) return true;
    }

    if (!context.mounted) return false;

    final granted = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        final isPermanent =
            status.isPermanentlyDenied || status.isRestricted;
        return AlertDialog(
          backgroundColor: AppColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          title: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: AppColors.flatIconBadgeDecoration(
                  borderRadius: 12,
                ),
                child: Icon(icon, color: AppColors.brandContrast, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '$permissionLabel Permission Denied',
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'You denied $permissionLabel access. You need to allow the following permission to $actionDescription:',
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 13.5,
                  height: 1.4,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.formCard,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(icon, size: 18, color: AppColors.brandContrast),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$permissionLabel Permission',
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            isPermanent
                                ? 'Enable it in App Settings to continue'
                                : 'Required to continue',
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 11.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandPrimary,
                foregroundColor: AppColors.textPrimary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () async {
                if (isPermanent) {
                  await openAppSettings();
                  if (dialogContext.mounted) {
                    Navigator.of(dialogContext).pop(false);
                  }
                } else {
                  final retried = await permission.request();
                  if (dialogContext.mounted) {
                    Navigator.of(dialogContext)
                        .pop(retried.isGranted || retried.isLimited);
                  }
                }
              },
              child: Text(
                isPermanent ? 'Open Settings' : 'Allow Permission',
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );

    return granted ?? false;
  }
}
