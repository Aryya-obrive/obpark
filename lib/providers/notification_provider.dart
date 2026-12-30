import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/notification_service.dart';

const String _kNotificationsStorageKey = 'obpark_notifications_history_v1';
const int _kMaxStoredNotifications = 50;

class NotificationModel {
  final String id;
  final String title;
  final String description;
  final DateTime createdAt;
  final bool isRead;
  final String type;
  final Map<String, dynamic> data;

  NotificationModel({
    required this.id,
    required this.title,
    required this.description,
    required this.createdAt,
    this.isRead = false,
    this.type = 'general',
    this.data = const {},
  });

  String get time {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 1) return 'Now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} m';
    if (diff.inHours < 24) return '${diff.inHours} h';
    return '${diff.inDays} d';
  }

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      title: title,
      description: description,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
      type: type,
      data: data,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'createdAt': createdAt.toIso8601String(),
        'isRead': isRead,
        'type': type,
        'data': data,
      };

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final body = json['description'] ?? json['message'] ?? json['body'] ?? '';
    final readFlag = json['isRead'] == true || json['read'] == true;
    return NotificationModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      title: (json['title'] ?? 'OBPARK').toString(),
      description: body.toString(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? json['timestamp'] ?? '').toString()) ?? DateTime.now(),
      isRead: readFlag,
      type: (json['type'] ?? 'general').toString(),
      data: json['data'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(json['data'] as Map)
          : const {},
    );
  }
}

/// Shared storage helper usable both in main isolate and background FCM isolate.
class NotificationStorage {
  static Future<List<NotificationModel>> loadAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final raw = prefs.getString(_kNotificationsStorageKey);
      if (raw == null || raw.isEmpty) return [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((item) => NotificationModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveAll(List<NotificationModel> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final capped = items.take(_kMaxStoredNotifications).toList();
      final encoded = jsonEncode(capped.map((e) => e.toJson()).toList());
      await prefs.setString(_kNotificationsStorageKey, encoded);
    } catch (_) {}
  }

  static Future<List<NotificationModel>> appendAndSave(NotificationModel item) async {
    final existing = await loadAll();
    final deduplicated = existing.where((n) => n.id != item.id).toList();
    final updated = [item, ...deduplicated].take(_kMaxStoredNotifications).toList();
    await saveAll(updated);
    return updated;
  }
}

class NotificationNotifier extends Notifier<List<NotificationModel>> {
  @override
  List<NotificationModel> build() {
    _loadInitial();
    return [];
  }

  Future<void> _loadInitial() async {
    final items = await NotificationStorage.loadAll();
    state = items;
  }

  Future<void> reload() async {
    final localItems = await NotificationStorage.loadAll();
    state = localItems;

    final serverItems = await NotificationService.instance.fetchServerNotifications();
    if (serverItems != null) {
      final serverIds = serverItems.map((e) => e.id).toSet();
      final localOnly = localItems.where((e) => !serverIds.contains(e.id));
      final merged = [...serverItems, ...localOnly]
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      final capped = merged.take(_kMaxStoredNotifications).toList();
      state = capped;
      await NotificationStorage.saveAll(capped);
    }
  }

  Future<void> addNotification({
    required String title,
    required String description,
    String? id,
    String type = 'general',
    Map<String, dynamic> data = const {},
  }) async {
    final item = NotificationModel(
      id: (id != null && id.isNotEmpty) ? id : DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      description: description,
      createdAt: DateTime.now(),
      isRead: false,
      type: type,
      data: data,
    );
    final updated = await NotificationStorage.appendAndSave(item);
    state = updated;
  }

  Future<void> markAsRead(String id) async {
    final updated = state.map((n) => n.id == id ? n.copyWith(isRead: true) : n).toList();
    state = updated;
    await NotificationStorage.saveAll(updated);
    await NotificationService.instance.markServerNotificationRead(id);
  }

  Future<void> markAllAsRead() async {
    final updated = state.map((n) => n.copyWith(isRead: true)).toList();
    state = updated;
    await NotificationStorage.saveAll(updated);
    await NotificationService.instance.markAllServerNotificationsRead();
  }

  Future<void> clearAll() async {
    state = [];
    await NotificationStorage.saveAll([]);
  }

  /// Clears in-memory notifications on logout without blocking on storage.
  void resetOnLogout() {
    state = [];
  }
}

final notificationProvider = NotifierProvider<NotificationNotifier, List<NotificationModel>>(() {
  return NotificationNotifier();
});
