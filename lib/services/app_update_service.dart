import 'dart:io';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Details shown when a mandatory app update is required by Firebase Remote Config.
class AppUpdateInfo {
  final String title;
  final String message;
  final String storeUrl;
  final String currentVersion;
  final String requiredVersionLabel;

  const AppUpdateInfo({
    required this.title,
    required this.message,
    required this.storeUrl,
    required this.currentVersion,
    required this.requiredVersionLabel,
  });
}

/// Checks Firebase Remote Config for minimum supported app version/build and
/// blocks usage when an update is required.
class AppUpdateService {
  AppUpdateService._();
  static final AppUpdateService instance = AppUpdateService._();

  static const String keyMinVersionCode = 'min_supported_version_code';
  static const String keyMinVersion = 'min_supported_version';
  static const String keyForceUpdateTitle = 'force_update_title';
  static const String keyForceUpdateMessage = 'force_update_message';
  static const String keyPlayStoreUrl = 'play_store_url';
  static const String keyAppStoreUrl = 'app_store_url';

  static const String defaultPlayStoreUrl =
      'https://play.google.com/store/apps/details?id=obpark.app';

  bool _isConfigured = false;
  AppUpdateInfo? _lastRequiredUpdate;

  AppUpdateInfo? get lastRequiredUpdate => _lastRequiredUpdate;

  /// Compares numeric build numbers (versionCode).
  static bool isBuildOutdated({
    required int currentBuildNumber,
    required int minBuildNumber,
  }) {
    if (minBuildNumber <= 0) return false;
    return currentBuildNumber < minBuildNumber;
  }

  /// Compares semantic version strings like `0.1.38` vs `0.1.40`.
  static bool isVersionOutdated({
    required String currentVersion,
    required String minVersion,
  }) {
    final trimmedMin = minVersion.trim();
    if (trimmedMin.isEmpty) return false;

    final currentParts = _parseVersionParts(currentVersion);
    final minParts = _parseVersionParts(trimmedMin);
    if (minParts.isEmpty) return false;

    final maxLen = currentParts.length > minParts.length
        ? currentParts.length
        : minParts.length;
    for (var i = 0; i < maxLen; i++) {
      final curr = i < currentParts.length ? currentParts[i] : 0;
      final minVal = i < minParts.length ? minParts[i] : 0;
      if (curr < minVal) return true;
      if (curr > minVal) return false;
    }
    return false;
  }

  static List<int> _parseVersionParts(String raw) {
    final withoutBuild = raw.split('+').first.trim();
    if (withoutBuild.isEmpty) return const [];
    return withoutBuild
        .split('.')
        .map((part) => int.tryParse(part.replaceAll(RegExp(r'\D'), '')) ?? 0)
        .toList();
  }

  /// Returns true if either build number or version name is below minimum.
  static bool shouldForceUpdate({
    required int currentBuildNumber,
    required String currentVersion,
    required int minBuildNumber,
    required String minVersion,
  }) {
    return isBuildOutdated(
          currentBuildNumber: currentBuildNumber,
          minBuildNumber: minBuildNumber,
        ) ||
        isVersionOutdated(
          currentVersion: currentVersion,
          minVersion: minVersion,
        );
  }

  /// Fetches Remote Config and returns [AppUpdateInfo] if the running app is
  /// older than the configured minimum version/build. Returns `null` if up to
  /// date or if Remote Config is unavailable.
  Future<AppUpdateInfo?> checkForRequiredUpdate() async {
    try {
      final remoteConfig = FirebaseRemoteConfig.instance;
      if (!_isConfigured) {
        await remoteConfig.setConfigSettings(
          RemoteConfigSettings(
            fetchTimeout: const Duration(seconds: 8),
            minimumFetchInterval:
                kDebugMode ? Duration.zero : const Duration(minutes: 15),
          ),
        );
        await remoteConfig.setDefaults(<String, dynamic>{
          keyMinVersionCode: 0,
          keyMinVersion: '',
          keyForceUpdateTitle: 'Update Required',
          keyForceUpdateMessage:
              'A new version of OBPARK is available. Please update the app to continue using all features.',
          keyPlayStoreUrl: defaultPlayStoreUrl,
          keyAppStoreUrl: '',
        });
        _isConfigured = true;
      }

      try {
        await remoteConfig.fetchAndActivate();
      } catch (e) {
        debugPrint('[AppUpdateService] fetchAndActivate failed: $e');
      }

      final packageInfo = await PackageInfo.fromPlatform();
      final currentBuild = int.tryParse(packageInfo.buildNumber) ?? 0;
      final currentVersion = packageInfo.version;

      final minBuild = remoteConfig.getInt(keyMinVersionCode);
      final minVersion = remoteConfig.getString(keyMinVersion).trim();

      if (!shouldForceUpdate(
        currentBuildNumber: currentBuild,
        currentVersion: currentVersion,
        minBuildNumber: minBuild,
        minVersion: minVersion,
      )) {
        _lastRequiredUpdate = null;
        return null;
      }

      final title = remoteConfig.getString(keyForceUpdateTitle).trim();
      final message = remoteConfig.getString(keyForceUpdateMessage).trim();
      final playUrl = remoteConfig.getString(keyPlayStoreUrl).trim();
      final appStoreUrl = remoteConfig.getString(keyAppStoreUrl).trim();

      final storeUrl = Platform.isIOS && appStoreUrl.isNotEmpty
          ? appStoreUrl
          : (playUrl.isNotEmpty ? playUrl : defaultPlayStoreUrl);

      final requiredLabel = minVersion.isNotEmpty
          ? (minBuild > 0 ? '$minVersion ($minBuild)' : minVersion)
          : 'Build $minBuild';

      _lastRequiredUpdate = AppUpdateInfo(
        title: title.isNotEmpty ? title : 'Update Required',
        message: message.isNotEmpty
            ? message
            : 'A new version of OBPARK is available. Please update the app to continue.',
        storeUrl: storeUrl,
        currentVersion: '$currentVersion ($currentBuild)',
        requiredVersionLabel: requiredLabel,
      );
      return _lastRequiredUpdate;
    } catch (e) {
      debugPrint('[AppUpdateService] checkForRequiredUpdate error: $e');
      return null;
    }
  }
}
