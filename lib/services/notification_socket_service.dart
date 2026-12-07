import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../data/services/api_client.dart';
import '../providers/notification_provider.dart';
import 'notification_service.dart';

/// Connects to obpark-backend's root Socket.IO gateway (`/`) to receive
/// real-time `notification:alert` pushes for bookings & mechanic quotes.
///
/// Separate from `DriverTrackingService` (`/tracking` on `obpark-maps`).
class NotificationSocketService {
  NotificationSocketService._();
  static final NotificationSocketService instance = NotificationSocketService._();

  io.Socket? _socket;
  io.Socket? _notificationsSocket;
  String? _connectedUserId;
  final Set<String> _seenAlertIds = <String>{};
  final StreamController<Map<String, dynamic>> _alertController =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get onAlert => _alertController.stream;
  bool get isConnected =>
      _socket?.connected == true || _notificationsSocket?.connected == true;

  void connect({required String userId, String? accessToken}) {
    final trimmedUserId = userId.trim();
    if (trimmedUserId.isEmpty) return;

    if (_socket != null && _connectedUserId == trimmedUserId && isConnected) {
      return;
    }

    disconnect();
    _connectedUserId = trimmedUserId;

    final baseUrl = ApiClient.baseUrl.replaceFirst(RegExp(r'/+$'), '');
    final legacyBuilder = io.OptionBuilder()
        .setTransports(['websocket'])
        .setQuery({'userId': trimmedUserId})
        .enableReconnection()
        .disableAutoConnect();

    if (accessToken != null && accessToken.trim().isNotEmpty) {
      legacyBuilder.setAuth({'token': accessToken.trim()});
    }

    final socket = io.io(baseUrl, legacyBuilder.build());
    _socket = socket;

    socket.onConnect((_) {
      debugPrint('[NotificationSocketService] Connected root socket userId=$trimmedUserId');
    });
    socket.onConnectError((err) {
      debugPrint('[NotificationSocketService] Root connect error: $err');
    });
    socket.on('notification:alert', (raw) {
      handleAlertPayload(raw);
    });
    socket.connect();

    // Primary /notifications namespace (JWT auth -> emits notification:new)
    if (accessToken != null && accessToken.trim().isNotEmpty) {
      final notifBuilder = io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': accessToken.trim()})
          .enableReconnection()
          .disableAutoConnect();
      final notifSocket = io.io('$baseUrl/notifications', notifBuilder.build());
      _notificationsSocket = notifSocket;

      notifSocket.onConnect((_) {
        debugPrint('[NotificationSocketService] Connected /notifications namespace');
      });
      notifSocket.onConnectError((err) {
        debugPrint('[NotificationSocketService] /notifications connect error: $err');
      });
      notifSocket.on('notification:new', (raw) {
        handleAlertPayload(raw);
      });
      notifSocket.on('notification:alert', (raw) {
        handleAlertPayload(raw);
      });
      notifSocket.connect();
    }
  }

  @visibleForTesting
  Future<void> handleAlertPayload(
    dynamic raw, {
    bool showLocalPopup = true,
  }) async {
    Map<String, dynamic>? payload;
    if (raw is Map) {
      payload = Map<String, dynamic>.from(raw);
    } else if (raw is String && raw.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          payload = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {}
    }
    if (payload == null) return;

    if (!_alertController.isClosed) {
      _alertController.add(payload);
    }

    final type = (payload['type'] ?? 'ALERT').toString();
    final title = (payload['title'] ?? 'OBPARK Update').toString();
    final message = (payload['message'] ?? payload['body'] ?? '').toString();
    final rawMeta = payload['data'] ?? payload['metadata'];
    final data = rawMeta is Map
        ? Map<String, dynamic>.from(rawMeta)
        : <String, dynamic>{};
    final timestamp =
        (payload['timestamp'] ?? payload['createdAt'])?.toString() ?? '';
    final id = (payload['id'] ?? '${type}_${data['bookingId'] ?? ''}_$timestamp')
        .toString();

    if (id.isNotEmpty) {
      if (_seenAlertIds.contains(id)) return;
      _seenAlertIds.add(id);
      if (_seenAlertIds.length > 200) {
        _seenAlertIds.remove(_seenAlertIds.first);
      }
    }

    if (showLocalPopup) {
      await NotificationService.instance.showLocalNotification(
        id: id,
        title: title,
        body: message,
        type: NotificationService.inferType({'type': type, ...data}),
        data: {'type': type, ...data},
        saveToHistory: true,
      );
    } else {
      await NotificationStorage.appendAndSave(
        NotificationModel(
          id: id,
          title: title,
          description: message,
          createdAt: DateTime.tryParse(timestamp) ?? DateTime.now(),
          isRead: false,
          type: NotificationService.inferType({'type': type, ...data}),
          data: {'type': type, ...data},
        ),
      );
      NotificationService.instance.notifyHistoryUpdated();
    }
  }

  void disconnect() {
    _connectedUserId = null;
    final socket = _socket;
    _socket = null;
    if (socket != null) {
      socket.dispose();
    }
    final notifSocket = _notificationsSocket;
    _notificationsSocket = null;
    if (notifSocket != null) {
      notifSocket.dispose();
    }
  }
}
