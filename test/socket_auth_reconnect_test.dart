import 'package:flutter_test/flutter_test.dart';
import 'package:ob_park/providers/notification_provider.dart';
import 'package:ob_park/services/driver_tracking_service.dart';
import 'package:ob_park/services/notification_socket_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:socket_io_client/socket_io_client.dart' as socket_io;
// ignore: implementation_imports
import 'package:socket_io_client/src/manager.dart';

class _FakeManager extends Fake implements Manager {
  final Map<String, List<Function(dynamic)>> _handlers = {};
  @override
  Map<dynamic, dynamic>? options;

  _FakeManager([this.options]);

  @override
  Function() on(String event, dynamic Function(dynamic data) handler) {
    _handlers.putIfAbsent(event, () => []).add(handler);
    return () => _handlers[event]?.remove(handler);
  }
}

class _FakeSocket extends Fake implements socket_io.Socket {
  final String url;
  final Map<dynamic, dynamic> opts;
  final Map<String, List<Function(dynamic)>> _handlers = {};
  late final _FakeManager _manager;

  @override
  Manager get io => _manager;

  @override
  bool connected = false;

  @override
  dynamic auth;

  int connectCalls = 0;
  int disposeCalls = 0;

  _FakeSocket(this.url, this.opts) {
    auth = opts['auth'];
    _manager = _FakeManager(opts);
  }

  @override
  Function() on(String event, dynamic Function(dynamic data) handler) {
    _handlers.putIfAbsent(event, () => []).add(handler);
    return () => _handlers[event]?.remove(handler);
  }

  Function() onConnect(dynamic Function(dynamic data) handler) =>
      on('connect', handler);

  Function() onConnectError(dynamic Function(dynamic data) handler) =>
      on('connect_error', handler);

  Function() onDisconnect(dynamic Function(dynamic data) handler) =>
      on('disconnect', handler);

  Function() onReconnect(dynamic Function(dynamic data) handler) =>
      on('reconnect', handler);

  @override
  socket_io.Socket connect() {
    connectCalls++;
    return this;
  }

  @override
  socket_io.Socket disconnect() {
    connected = false;
    return this;
  }

  @override
  void emit(String event, [dynamic data]) {}

  @override
  void dispose() {
    connected = false;
    disposeCalls++;
  }

  void trigger(String event, [dynamic data]) {
    for (final h in List<Function(dynamic)>.from(_handlers[event] ?? const [])) {
      h(data);
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('NotificationSocketService connect/isConnected/reconnect', () {
    tearDown(() {
      final svc = NotificationSocketService.instance;
      svc.disconnect();
      svc.socketFactory = null;
      svc.refreshTokenOverride = null;
      svc.accessTokenOverride = null;
    });

    test('isConnected requires both root and /notifications sockets and reconnects if either drops', () {
      final created = <String, _FakeSocket>{};
      final svc = NotificationSocketService.instance;
      svc.socketFactory = (url, opts) {
        final s = _FakeSocket(url, opts);
        created[url] = s;
        return s;
      };

      svc.connect(userId: 'user-1', accessToken: 'tok-1');
      final root = created.values.firstWhere((s) => !s.url.endsWith('/notifications'));
      final notif = created.values.firstWhere((s) => s.url.endsWith('/notifications'));

      root.connected = true;
      notif.connected = true;
      expect(svc.isConnected, isTrue);

      // No-op when both connected
      svc.connect(userId: 'user-1', accessToken: 'tok-1');
      expect(root.disposeCalls, 0);

      // Disconnect /notifications only -> isConnected becomes false, connect() reconnects
      notif.connected = false;
      expect(svc.isConnected, isFalse);

      svc.connect(userId: 'user-1', accessToken: 'tok-1');
      expect(root.disposeCalls, 1);
      expect(notif.disposeCalls, 1);
      expect(created.values.last.connectCalls, 1);
    });

    test('disconnect clears _seenAlertIds so identical alert IDs can arrive after relogin', () async {
      SharedPreferences.setMockInitialValues({});
      final svc = NotificationSocketService.instance;
      final payload = {
        'id': 'alert-dedup-1',
        'type': 'BOOKING_ACCEPTED',
        'title': 'Driver Assigned',
        'message': 'On the way',
        'data': {'bookingId': 'b-1'},
        'timestamp': '2026-12-03T12:00:00.000Z',
      };

      await svc.handleAlertPayload(payload, showLocalPopup: false);
      expect(await NotificationStorage.loadAll(), hasLength(1));

      // Duplicate while connected is ignored even if local storage was cleared
      SharedPreferences.setMockInitialValues({});
      await svc.handleAlertPayload(payload, showLocalPopup: false);
      expect(await NotificationStorage.loadAll(), isEmpty);

      // After disconnect, _seenAlertIds is cleared so handleAlertPayload persists again
      svc.disconnect();
      await svc.handleAlertPayload(payload, showLocalPopup: false);
      expect(await NotificationStorage.loadAll(), hasLength(1));
    });

    test('onConnectError auth error triggers single-flight refresh, updates socket.auth, and reconnects', () async {
      final created = <_FakeSocket>[];
      var refreshCount = 0;
      final svc = NotificationSocketService.instance;
      svc.socketFactory = (url, opts) {
        final s = _FakeSocket(url, opts);
        created.add(s);
        return s;
      };
      svc.refreshTokenOverride = () async {
        refreshCount++;
        return true;
      };
      svc.accessTokenOverride = () async => 'fresh-jwt';

      svc.connect(userId: 'user-1', accessToken: 'expired-jwt');
      expect(created, hasLength(2));

      // Both sockets fail with auth errors simultaneously
      created[0].trigger('connect_error', 'Unauthorized: jwt expired');
      created[1].trigger('connect_error', 'Unauthorized: invalid token');
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(refreshCount, 1);
      expect(created[0].auth, {'token': 'fresh-jwt'});
      expect(created[1].auth, {'token': 'fresh-jwt'});
      expect(created[0].connectCalls, 2);
      expect(created[1].connectCalls, 2);
    });
  });

  group('DriverTrackingService auth refresh on connect_error', () {
    test('refreshes access token and updates socket.auth before retrying connect', () async {
      late _FakeSocket fakeSocket;
      var refreshCalls = 0;

      final tracking = DriverTrackingService(
        mapsBaseUrl: 'https://maps.obpark.in',
        socketFactory: (url, opts) {
          fakeSocket = _FakeSocket(url, opts);
          return fakeSocket;
        },
        onUnauthorizedRefresh: () async {
          refreshCalls++;
          return 'new-tracking-jwt';
        },
      );

      tracking.connectAndJoin(bookingId: 'bk-1', accessToken: 'old-jwt');
      expect(fakeSocket.auth, {'token': 'old-jwt'});
      expect(fakeSocket.connectCalls, 1);

      fakeSocket.trigger('connect_error', '401 Unauthorized: jwt expired');
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(refreshCalls, 1);
      expect(fakeSocket.auth, {'token': 'new-tracking-jwt'});
      expect(fakeSocket.connectCalls, 2);
      tracking.dispose();
    });
  });
}
