import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../data/services/api_client.dart';
import 'google_maps_service.dart';

/// Real-time GPS telemetry event received over `/tracking` (`job.location_update`).
class DriverLocationUpdate {
  final String? jobId;
  final double latitude;
  final double longitude;
  final double heading;
  final double? speedKmh;
  final DateTime? timestamp;

  const DriverLocationUpdate({
    this.jobId,
    required this.latitude,
    required this.longitude,
    this.heading = 0.0,
    this.speedKmh,
    this.timestamp,
  });

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  /// Parses a Socket.IO `job.location_update` payload into a [DriverLocationUpdate].
  /// Returns `null` if latitude or longitude cannot be extracted.
  static DriverLocationUpdate? fromPayload(dynamic payload) {
    final root = _asMap(payload);
    if (root == null) return null;

    Map<String, dynamic> map = root;
    for (final nestedKey in ['data', 'location', 'coords']) {
      if (_toDouble(map['latitude'] ?? map['lat']) == null &&
          root[nestedKey] is Map) {
        final nested = _asMap(root[nestedKey]);
        if (nested != null) map = nested;
      }
    }

    final lat = _toDouble(map['latitude'] ?? map['lat']);
    final lng = _toDouble(map['longitude'] ?? map['lng']);
    if (lat == null || lng == null) return null;

    final heading = _toDouble(map['heading']) ?? 0.0;
    final speed = _toDouble(map['speed']);
    final rawTs = (map['timestamp'] ?? root['timestamp'])?.toString();
    final parsedTs = rawTs != null ? DateTime.tryParse(rawTs) : null;

    return DriverLocationUpdate(
      jobId: (map['jobId'] ??
              map['bookingId'] ??
              root['jobId'] ??
              root['bookingId'])
          ?.toString(),
      latitude: lat,
      longitude: lng,
      heading: heading,
      speedKmh: speed,
      timestamp: parsedTs,
    );
  }
}

/// Booking lifecycle transition event received over `/tracking` (`job.status_update`).
class DriverJobStatusUpdate {
  final String? jobId;
  final String status;

  const DriverJobStatusUpdate({
    this.jobId,
    required this.status,
  });

  /// Parses a Socket.IO `job.status_update` payload into a [DriverJobStatusUpdate].
  static DriverJobStatusUpdate? fromPayload(dynamic payload) {
    final map = _asMap(payload);
    if (map == null) return null;

    final rawStatus = map['status']?.toString().trim() ?? '';
    if (rawStatus.isEmpty) return null;

    return DriverJobStatusUpdate(
      jobId: map['jobId']?.toString(),
      status: rawStatus.toUpperCase(),
    );
  }
}

Map<String, dynamic>? _asMap(dynamic payload) {
  if (payload is Map<String, dynamic>) return payload;
  if (payload is Map) {
    return payload.map((key, value) => MapEntry(key.toString(), value));
  }
  if (payload is List && payload.isNotEmpty) {
    return _asMap(payload.first);
  }
  if (payload is String) {
    try {
      final decoded = jsonDecode(payload);
      return _asMap(decoded);
    } catch (_) {
      return null;
    }
  }
  return null;
}

/// Socket.IO client wrapper for `obpark-maps` `/tracking` namespace.
class DriverTrackingService {
  final String mapsBaseUrl;
  final Future<String?> Function()? _onUnauthorizedRefresh;
  final io.Socket Function(String url, Map<dynamic, dynamic> opts) _socketFactory;

  io.Socket? _socket;
  String? _activeBookingId;
  bool _disposed = false;
  Future<void>? _authRefreshInFlight;
  DateTime? _lastAuthRefreshAt;

  final StreamController<DriverLocationUpdate> _locationController =
      StreamController<DriverLocationUpdate>.broadcast();
  final StreamController<DriverJobStatusUpdate> _statusController =
      StreamController<DriverJobStatusUpdate>.broadcast();
  final StreamController<bool> _connectionController =
      StreamController<bool>.broadcast();

  static Future<String?> _defaultUnauthorizedRefresh() async {
    try {
      return (await ApiClient().refreshAccessToken())
          ? await ApiClient().getAccessToken()
          : null;
    } catch (_) {
      return null;
    }
  }

  DriverTrackingService({
    this.mapsBaseUrl = GoogleMapsService.defaultMapsBaseUrl,
    Future<String?> Function()? onUnauthorizedRefresh,
    io.Socket Function(String url, Map<dynamic, dynamic> opts)? socketFactory,
  })  : _onUnauthorizedRefresh =
            onUnauthorizedRefresh ?? _defaultUnauthorizedRefresh,
        _socketFactory = socketFactory ?? io.io;

  Stream<DriverLocationUpdate> get locationStream => _locationController.stream;
  Stream<DriverJobStatusUpdate> get statusStream => _statusController.stream;
  Stream<bool> get connectionStream => _connectionController.stream;

  String get trackingNamespaceUrl {
    final clean = mapsBaseUrl.endsWith('/')
        ? mapsBaseUrl.substring(0, mapsBaseUrl.length - 1)
        : mapsBaseUrl;
    return '$clean/tracking';
  }

  /// Connects to `obpark-maps` `/tracking` WebSocket and emits `tracking:join_job`.
  void connectAndJoin({
    required String bookingId,
    String? accessToken,
  }) {
    if (_disposed || bookingId.trim().isEmpty) return;

    _disconnectSocketOnly();
    _activeBookingId = bookingId.trim();

    final builder = io.OptionBuilder()
        .setTransports(['websocket'])
        .enableReconnection()
        .disableAutoConnect();

    if (accessToken != null && accessToken.trim().isNotEmpty) {
      builder.setAuth({'token': accessToken.trim()});
    }

    final socket = _socketFactory(trackingNamespaceUrl, builder.build());
    _socket = socket;

    void joinJobRoom() {
      if (_disposed || _activeBookingId == null) return;
      debugPrint('[DriverTrackingService] Connected, joining job=$_activeBookingId');
      socket.emit('tracking:join_job', {
        'jobId': _activeBookingId,
      });
      if (!_connectionController.isClosed) {
        _connectionController.add(true);
      }
    }

    socket.onConnect((_) => joinJobRoom());
    socket.onReconnect((_) => joinJobRoom());
    socket.onDisconnect((_) {
      if (!_disposed && !_connectionController.isClosed) {
        _connectionController.add(false);
      }
    });
    socket.onConnectError((err) {
      debugPrint('[DriverTrackingService] Socket connect error: $err');
      if (!_disposed && !_connectionController.isClosed) {
        _connectionController.add(false);
      }
      if (!_disposed && _isAuthConnectError(err)) {
        unawaited(_handleAuthConnectError(socket));
      }
    });
    for (final locEvent in const [
      'tracking:crew_location',
      'job.location_update',
      'tracking:location_update',
      'crew:location_update',
      'location_update',
    ]) {
      socket.on(locEvent, (data) {
        debugPrint('[DriverTrackingService] $locEvent: $data');
        handleLocationEvent(data, expectedJobId: _activeBookingId);
      });
    }
    for (final statusEvent in const [
      'tracking:job_status',
      'job.status_update',
    ]) {
      socket.on(statusEvent, (data) {
        debugPrint('[DriverTrackingService] $statusEvent: $data');
        handleStatusEvent(data, expectedJobId: _activeBookingId);
      });
    }

    socket.connect();
  }

  /// Processes an incoming `job.location_update` payload and emits on [locationStream].
  DriverLocationUpdate? handleLocationEvent(
    dynamic payload, {
    String? expectedJobId,
  }) {
    if (_disposed) return null;
    final update = DriverLocationUpdate.fromPayload(payload);
    if (update == null) return null;

    if (expectedJobId != null &&
        update.jobId != null &&
        update.jobId!.isNotEmpty &&
        update.jobId != expectedJobId) {
      return null;
    }

    if (!_locationController.isClosed) {
      _locationController.add(update);
    }
    return update;
  }

  /// Processes an incoming `job.status_update` payload and emits on [statusStream].
  DriverJobStatusUpdate? handleStatusEvent(
    dynamic payload, {
    String? expectedJobId,
  }) {
    if (_disposed) return null;
    final update = DriverJobStatusUpdate.fromPayload(payload);
    if (update == null) return null;

    if (expectedJobId != null &&
        update.jobId != null &&
        update.jobId!.isNotEmpty &&
        update.jobId != expectedJobId) {
      return null;
    }

    if (!_statusController.isClosed) {
      _statusController.add(update);
    }
    return update;
  }

  bool _isAuthConnectError(dynamic err) {
    final msg = err?.toString().toLowerCase() ?? '';
    return msg.contains('auth') ||
        msg.contains('unauthorized') ||
        msg.contains('jwt') ||
        msg.contains('token') ||
        msg.contains('401') ||
        msg.contains('403');
  }

  Future<void> _handleAuthConnectError(io.Socket socket) async {
    if (_authRefreshInFlight != null) {
      await _authRefreshInFlight;
      return;
    }
    final last = _lastAuthRefreshAt;
    if (last != null &&
        DateTime.now().difference(last) < const Duration(seconds: 5)) {
      return;
    }
    _lastAuthRefreshAt = DateTime.now();

    final future = () async {
      try {
        final newToken = (await _onUnauthorizedRefresh?.call())?.trim();
        if (newToken == null || newToken.isEmpty) return;
        if (_disposed || !identical(_socket, socket)) return;
        socket.auth = {'token': newToken};
        if (!socket.connected) {
          socket.connect();
        }
      } catch (e) {
        debugPrint('[DriverTrackingService] Auth refresh failed: $e');
      }
    }();

    _authRefreshInFlight = future;
    try {
      await future;
    } finally {
      if (identical(_authRefreshInFlight, future)) {
        _authRefreshInFlight = null;
      }
    }
  }

  void _disconnectSocketOnly() {
    if (_socket != null &&
        _activeBookingId != null &&
        _activeBookingId!.isNotEmpty) {
      try {
        _socket!.emit('tracking:leave_job', {
          'jobId': _activeBookingId,
          'bookingId': _activeBookingId,
        });
      } catch (_) {}
    }
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _disconnectSocketOnly();
    _locationController.close();
    _statusController.close();
    _connectionController.close();
  }
}
