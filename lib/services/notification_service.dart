import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/services/api_client.dart';
import '../firebase_options.dart';
import '../providers/notification_provider.dart';
import '../Screens/homescreen/notifications/NotificationScreen.dart';
import '../Screens/profile/MyOrdersScreen.dart';
import 'notification_socket_service.dart';
import 'package:ob_park/core/theme/app_colors.dart';

const String _kOrdersChannelId = 'obpark_orders_channel';
const String _kOrdersChannelName = 'Orders & Bookings';
const String _kOrdersChannelDesc =
    'Real-time updates for OBPARK store orders, deliveries, and service bookings.';

const String _kCachedFcmTokenKey = 'obpark_registered_fcm_token';
const String _kCachedFcmUserKey = 'obpark_registered_fcm_user_id';
const String _kCachedFcmBaseUrlKey = 'obpark_registered_fcm_base_url';
const String _kLocalPushPrefKey = 'obpark_push_enabled_pref';

/// Top-level background FCM handler invoked when app is in background or terminated.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (e) {
    debugPrint('[NotificationService] Background Firebase init error: $e');
  }

  final title = message.notification?.title ??
      message.data['title']?.toString() ??
      'OBPARK Update';
  final body = message.notification?.body ??
      message.data['body']?.toString() ??
      '';

  if (title.isNotEmpty || body.isNotEmpty) {
    await NotificationStorage.appendAndSave(
      NotificationModel(
        id: message.messageId ?? DateTime.now().microsecondsSinceEpoch.toString(),
        title: title,
        description: body,
        createdAt: DateTime.now(),
        isRead: false,
        type: NotificationService.inferType(message.data),
        data: Map<String, dynamic>.from(message.data),
      ),
    );
  }
}

class NotificationService {
  NotificationService._({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  @visibleForTesting
  factory NotificationService.withClient(ApiClient apiClient) =>
      NotificationService._(apiClient: apiClient);

  static final NotificationService instance = NotificationService._();

  /// Global navigator key attached to MaterialApp for notification tap routing.
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final ApiClient _apiClient;

  final StreamController<void> _historyUpdatedController =
      StreamController<void>.broadcast();
  Stream<void> get onHistoryUpdated => _historyUpdatedController.stream;

  bool _initialized = false;
  bool _listenersAttached = false;
  StreamSubscription<String>? _tokenRefreshSub;
  String? _lastRegistrationError;
  String? get lastRegistrationError => _lastRegistrationError;

  static const AndroidNotificationChannel _androidOrdersChannel =
      AndroidNotificationChannel(
    _kOrdersChannelId,
    _kOrdersChannelName,
    description: _kOrdersChannelDesc,
    importance: Importance.max,
    playSound: true,
    enableVibration: true,
  );

  static String inferType(Map<String, dynamic> data) {
    final rawType = (data['type'] ?? data['category'] ?? '').toString().toLowerCase();
    if (rawType.contains('order') || data['orderId'] != null) return 'order';
    if (rawType.contains('booking') || data['bookingId'] != null) return 'booking';
    return 'general';
  }

  /// Initializes local notifications, Android channel, FCM permissions, and listeners.
  /// Safe to call at app startup in main() — all failures are caught and logged.
  Future<void> initialize() async {
    if (_initialized) return;
    if (kIsWeb) {
      _initialized = true;
      return;
    }

    try {
      // 1. Register top-level background message handler
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      // 2. Initialize flutter_local_notifications (v19 API)
      const androidInit = AndroidInitializationSettings('@drawable/ic_notification');
      const darwinInit = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const initSettings = InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
      );

      await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _handleLocalNotificationTap,
      );

      // 3. Create high-importance Android notification channel
      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(_androidOrdersChannel);

      // 4. Configure iOS foreground presentation
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      // 5. Notification permission is requested post-frame inside HomeScreen
      // so fresh installs don't block main() or collide with location prompts.

      // 6. Attach FCM message & token listeners once
      if (!_listenersAttached) {
        _listenersAttached = true;

        FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
        FirebaseMessaging.onMessageOpenedApp.listen(_handleRemoteMessageTap);

        _tokenRefreshSub?.cancel();
        _tokenRefreshSub = FirebaseMessaging.instance.onTokenRefresh.listen(
          (newToken) async {
            debugPrint('[NotificationService] FCM token refreshed');
            await registerDeviceTokenIfLoggedIn(force: true, overrideToken: newToken);
          },
        );
      }

      // 7. Handle tap that launched app from terminated state
      final initialMessage =
          await FirebaseMessaging.instance.getInitialMessage();
      if (initialMessage != null) {
        await _persistRemoteMessage(initialMessage);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _handleRemoteMessageTap(initialMessage);
        });
      }

      _initialized = true;

      // 8. If already logged in, sync token with backend in background
      unawaited(registerDeviceTokenIfLoggedIn());
    } catch (e) {
      debugPrint('[NotificationService] Initialization error: $e');
    }
  }

  Future<bool> requestPermissions() async {
    try {
      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      if (Platform.isAndroid) {
        final androidPlugin = _localNotifications
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();
        await androidPlugin?.requestNotificationsPermission();
      }

      final granted =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
              settings.authorizationStatus == AuthorizationStatus.provisional;
      debugPrint(
          '[NotificationService] Permission status: ${settings.authorizationStatus}');
      return granted;
    } catch (e) {
      debugPrint('[NotificationService] Permission request error: $e');
      return false;
    }
  }

  /// Registers the current FCM device token with POST /notifications/device-token.
  /// Includes local deduplication cache so repeated app opens do not spam DB inserts.
  Future<bool> registerDeviceTokenIfLoggedIn({
    bool force = false,
    String? overrideToken,
  }) async {
    _lastRegistrationError = null;
    if (kIsWeb) {
      _lastRegistrationError = 'Web platform not supported';
      return false;
    }
    try {
      final accessToken = await _apiClient.getAccessToken();
      if (accessToken == null || accessToken.isEmpty) {
        _lastRegistrationError = 'No backend access token found (not logged in).';
        debugPrint('[NotificationService] $_lastRegistrationError');
        return false;
      }

      final prefs = await SharedPreferences.getInstance();
      final pushEnabled = prefs.getBool(_kLocalPushPrefKey) ?? true;
      if (!pushEnabled && !force) {
        _lastRegistrationError = 'Push notifications disabled in settings.';
        return false;
      }

      String? fcmToken;
      try {
        fcmToken = overrideToken ?? await FirebaseMessaging.instance.getToken();
      } catch (e) {
        _lastRegistrationError = 'Firebase getToken() failed: $e';
        debugPrint('[NotificationService] $_lastRegistrationError');
        return false;
      }

      if (fcmToken == null || fcmToken.isEmpty) {
        _lastRegistrationError = 'Firebase getToken() returned null/empty.';
        debugPrint('[NotificationService] $_lastRegistrationError');
        return false;
      }

      final userId = prefs.getString('userId') ?? 'authenticated_user';
      final cachedToken = prefs.getString(_kCachedFcmTokenKey);
      final cachedUser = prefs.getString(_kCachedFcmUserKey);
      final cachedBaseUrl = prefs.getString(_kCachedFcmBaseUrlKey);

      if (!force &&
          cachedToken == fcmToken &&
          cachedUser == userId &&
          cachedBaseUrl == ApiClient.baseUrl) {
        debugPrint('[NotificationService] FCM token already registered for this user');
        return true;
      }

      final platform = Platform.isIOS ? 'IOS' : 'ANDROID';
      final response = await _apiClient.post(
        '/notifications/device-token',
        body: {
          'fcmToken': fcmToken,
          'platform': platform,
        },
        authenticated: true,
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        await prefs.setString(_kCachedFcmTokenKey, fcmToken);
        await prefs.setString(_kCachedFcmUserKey, userId);
        await prefs.setString(_kCachedFcmBaseUrlKey, ApiClient.baseUrl);
        debugPrint(
            '[NotificationService] Device token registered ($platform): ${fcmToken.substring(0, fcmToken.length > 16 ? 16 : fcmToken.length)}...');
        return true;
      } else {
        _lastRegistrationError =
            'Register HTTP ${response.statusCode}: ${response.body}';
        debugPrint('[NotificationService] $_lastRegistrationError');
        return false;
      }
    } catch (e) {
      _lastRegistrationError = 'Register exception: $e';
      debugPrint('[NotificationService] $_lastRegistrationError');
      return false;
    }
  }

  /// Invalidates the FCM token on Firebase during logout to prevent cross-account
  /// notifications on shared devices.
  Future<void> unregisterOnLogout() async {
    try {
      NotificationSocketService.instance.disconnect();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_kCachedFcmTokenKey);
      await prefs.remove(_kCachedFcmUserKey);
      await prefs.remove(_kCachedFcmBaseUrlKey);
      if (!kIsWeb) {
        await FirebaseMessaging.instance.deleteToken();
      }
      debugPrint('[NotificationService] FCM token cleared on logout');
    } catch (e) {
      debugPrint('[NotificationService] Logout token cleanup error: $e');
    }
  }

  /// Calls POST /notifications/test on the Render backend to verify live FCM delivery.
  Future<Map<String, dynamic>> sendBackendTestNotification() async {
    try {
      final registered = await registerDeviceTokenIfLoggedIn(force: true);
      if (!registered) {
        return {
          'success': false,
          'message': _lastRegistrationError ?? 'Could not register device token.',
        };
      }

      final response = await _apiClient.post(
        '/notifications/test',
        authenticated: true,
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {
          'success': true,
          'message': 'Test push sent by backend! Check your notification tray.',
        };
      }
      return {
        'success': false,
        'message': 'Test HTTP ${response.statusCode}: ${response.body}',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Request failed: $e',
      };
    }
  }

  /// Fetches push notification preference from GET /customer/settings.
  Future<bool?> fetchPushNotificationSetting() async {
    try {
      final accessToken = await _apiClient.getAccessToken();
      if (accessToken == null || accessToken.isEmpty) return null;

      final response = await _apiClient.get('/customer/settings', authenticated: true);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final data = decoded is Map && decoded['data'] is Map
            ? decoded['data'] as Map
            : decoded as Map;
        if (data['pushNotifications'] is bool) {
          final enabled = data['pushNotifications'] as bool;
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool(_kLocalPushPrefKey, enabled);
          return enabled;
        }
      }
    } catch (e) {
      debugPrint('[NotificationService] Fetch settings error: $e');
    }
    return null;
  }

  /// Updates push notification preference via PATCH /customer/settings.
  Future<bool> updatePushNotificationSetting(bool enabled) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kLocalPushPrefKey, enabled);

      final accessToken = await _apiClient.getAccessToken();
      if (accessToken != null && accessToken.isNotEmpty) {
        final response = await _apiClient.patch(
          '/customer/settings',
          body: {'pushNotifications': enabled},
          authenticated: true,
        );
        if (response.statusCode < 200 || response.statusCode >= 300) {
          debugPrint(
              '[NotificationService] Update settings HTTP ${response.statusCode}: ${response.body}');
        }
      }

      if (enabled) {
        await requestPermissions();
        await registerDeviceTokenIfLoggedIn(force: true);
      } else {
        await unregisterOnLogout();
      }
      return true;
    } catch (e) {
      debugPrint('[NotificationService] Update settings error: $e');
      return false;
    }
  }

  /// Displays a heads-up local notification and records it in in-app NotificationScreen.
  Future<void> showLocalNotification({
    required String title,
    required String body,
    String? id,
    String type = 'general',
    Map<String, dynamic> data = const {},
    bool saveToHistory = true,
  }) async {
    try {
      final notifId = DateTime.now().millisecondsSinceEpoch ~/ 1000;

      const androidDetails = AndroidNotificationDetails(
        _kOrdersChannelId,
        _kOrdersChannelName,
        channelDescription: _kOrdersChannelDesc,
        importance: Importance.max,
        priority: Priority.high,
        icon: '@drawable/ic_notification',
        largeIcon: DrawableResourceAndroidBitmap('@drawable/ic_notification_large'),
        color: AppColors.brandContrast,
        playSound: true,
        enableVibration: true,
      );
      const darwinDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );
      const details = NotificationDetails(
        android: androidDetails,
        iOS: darwinDetails,
      );

      final payloadData = <String, dynamic>{
        ...data,
        'type': type,
      };

      try {
        await _localNotifications.show(
          notifId,
          title,
          body,
          details,
          payload: jsonEncode(payloadData),
        );
      } catch (_) {
        const fallbackAndroidDetails = AndroidNotificationDetails(
          _kOrdersChannelId,
          _kOrdersChannelName,
          channelDescription: _kOrdersChannelDesc,
          importance: Importance.max,
          priority: Priority.high,
          icon: '@drawable/ic_notification',
          color: AppColors.brandContrast,
          playSound: true,
          enableVibration: true,
        );
        await _localNotifications.show(
          notifId,
          title,
          body,
          const NotificationDetails(
            android: fallbackAndroidDetails,
            iOS: darwinDetails,
          ),
          payload: jsonEncode(payloadData),
        );
      }

      if (saveToHistory) {
        await NotificationStorage.appendAndSave(
          NotificationModel(
            id: (id != null && id.isNotEmpty)
                ? id
                : DateTime.now().microsecondsSinceEpoch.toString(),
            title: title,
            description: body,
            createdAt: DateTime.now(),
            isRead: false,
            type: type,
            data: payloadData,
          ),
        );
        _historyUpdatedController.add(null);
      }
    } catch (e) {
      debugPrint('[NotificationService] showLocalNotification error: $e');
    }
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final title = message.notification?.title ??
        message.data['title']?.toString() ??
        'OBPARK';
    final body = message.notification?.body ??
        message.data['body']?.toString() ??
        '';

    if (title.isEmpty && body.isEmpty) return;

    await showLocalNotification(
      id: message.messageId,
      title: title,
      body: body,
      type: inferType(message.data),
      data: Map<String, dynamic>.from(message.data),
      saveToHistory: true,
    );
  }

  Future<void> _persistRemoteMessage(RemoteMessage message) async {
    final title = message.notification?.title ??
        message.data['title']?.toString() ??
        'OBPARK';
    final body = message.notification?.body ??
        message.data['body']?.toString() ??
        '';
    if (title.isEmpty && body.isEmpty) return;

    await NotificationStorage.appendAndSave(
      NotificationModel(
        id: message.messageId ?? DateTime.now().microsecondsSinceEpoch.toString(),
        title: title,
        description: body,
        createdAt: DateTime.now(),
        isRead: false,
        type: inferType(message.data),
        data: Map<String, dynamic>.from(message.data),
      ),
    );
    _historyUpdatedController.add(null);
  }

  void _handleLocalNotificationTap(NotificationResponse response) {
    Map<String, dynamic> data = {};
    if (response.payload != null && response.payload!.isNotEmpty) {
      try {
        final decoded = jsonDecode(response.payload!);
        if (decoded is Map) {
          data = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {}
    }
    _navigateFromPayload(data);
  }

  void _handleRemoteMessageTap(RemoteMessage message) {
    _persistRemoteMessage(message);
    _navigateFromPayload(Map<String, dynamic>.from(message.data));
  }

  void _navigateFromPayload(Map<String, dynamic> data) {
    final nav = navigatorKey.currentState;
    if (nav == null) return;

    final type = inferType(data);
    if (type == 'order') {
      nav.push(MaterialPageRoute(builder: (_) => const MyOrdersScreen()));
    } else {
      nav.push(MaterialPageRoute(builder: (_) => const NotificationScreen()));
    }
  }

  void notifyHistoryUpdated() {
    if (!_historyUpdatedController.isClosed) {
      _historyUpdatedController.add(null);
    }
  }

  /// Fetches notification inbox from `GET /notifications`.
  Future<List<NotificationModel>?> fetchServerNotifications() async {
    try {
      final accessToken = await _apiClient.getAccessToken();
      if (accessToken == null || accessToken.isEmpty) return null;

      final response = await _apiClient.get('/notifications', authenticated: true);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body);
        List<dynamic> rawList = const [];
        if (decoded is List) {
          rawList = decoded;
        } else if (decoded is Map<String, dynamic>) {
          final inner = decoded['notifications'] ?? decoded['items'] ?? decoded['data'];
          if (inner is List) {
            rawList = inner;
          } else if (inner is Map<String, dynamic>) {
            final nested = inner['notifications'] ?? inner['items'];
            if (nested is List) rawList = nested;
          }
        }
        return rawList
            .whereType<Map>()
            .map((m) => NotificationModel.fromJson(Map<String, dynamic>.from(m)))
            .toList();
      }
    } catch (e) {
      debugPrint('[NotificationService] fetchServerNotifications error: $e');
    }
    return null;
  }

  /// Fetches unread count from `GET /notifications/unread-count`.
  Future<int?> fetchUnreadCount() async {
    try {
      final accessToken = await _apiClient.getAccessToken();
      if (accessToken == null || accessToken.isEmpty) return null;

      final response = await _apiClient.get('/notifications/unread-count', authenticated: true);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body);
        if (decoded is num) return decoded.toInt();
        if (decoded is Map<String, dynamic>) {
          final inner = decoded['data'] is Map<String, dynamic>
              ? decoded['data'] as Map<String, dynamic>
              : decoded;
          final raw = inner['unreadCount'] ?? inner['count'] ?? inner['unread'];
          if (raw is num) return raw.toInt();
          if (raw is String) return int.tryParse(raw);
        }
      }
    } catch (e) {
      debugPrint('[NotificationService] fetchUnreadCount error: $e');
    }
    return null;
  }

  /// Marks a single notification read via `PATCH /notifications/:id/read`.
  Future<bool> markServerNotificationRead(String id) async {
    if (id.trim().isEmpty) return false;
    try {
      final accessToken = await _apiClient.getAccessToken();
      if (accessToken == null || accessToken.isEmpty) return false;
      final response = await _apiClient.patch('/notifications/$id/read', authenticated: true);
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      debugPrint('[NotificationService] markServerNotificationRead error: $e');
      return false;
    }
  }

  /// Marks all notifications read via `PATCH /notifications/read-all`.
  Future<bool> markAllServerNotificationsRead() async {
    try {
      final accessToken = await _apiClient.getAccessToken();
      if (accessToken == null || accessToken.isEmpty) return false;
      final response = await _apiClient.patch('/notifications/read-all', authenticated: true);
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      debugPrint('[NotificationService] markAllServerNotificationsRead error: $e');
      return false;
    }
  }

  Future<String?> getCurrentFcmToken() async {
    if (kIsWeb) return null;
    try {
      return await FirebaseMessaging.instance.getToken();
    } catch (_) {
      return null;
    }
  }
}
