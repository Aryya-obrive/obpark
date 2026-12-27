import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/store_models.dart';

class WishlistNotifier extends Notifier<List<StoreProductDto>> {
  static const String _storageKey = 'obpark_store_wishlist';

  @override
  List<StoreProductDto> build() {
    Future.microtask(_loadPersisted);
    return const [];
  }

  static String resolveKey(StoreProductDto product) {
    return product.productId.isNotEmpty
        ? product.productId
        : product.id.toString();
  }

  Future<void> _loadPersisted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.trim().isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        final loaded = decoded
            .whereType<Map>()
            .map((m) => StoreProductDto.fromJson(Map<String, dynamic>.from(m)))
            .toList();
        state = loaded;
      }
    } catch (e) {
      debugPrint('[WishlistNotifier] load failed: $e');
    }
  }

  Future<void> _persist(List<StoreProductDto> list) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _storageKey,
        jsonEncode(list.map((p) => p.toJson()).toList()),
      );
    } catch (e) {
      debugPrint('[WishlistNotifier] save failed: $e');
    }
  }

  bool contains(String productKey) {
    return state.any((p) => resolveKey(p) == productKey);
  }

  Future<bool> toggle(StoreProductDto product) async {
    final key = resolveKey(product);
    final exists = contains(key);
    final next = exists
        ? state.where((p) => resolveKey(p) != key).toList()
        : [product, ...state];
    state = next;
    await _persist(next);
    return !exists;
  }

  Future<void> remove(String productKey) async {
    final next = state.where((p) => resolveKey(p) != productKey).toList();
    state = next;
    await _persist(next);
  }

  Future<void> clear() async {
    state = const [];
    await _persist(const []);
  }
}

final wishlistProvider =
    NotifierProvider<WishlistNotifier, List<StoreProductDto>>(
  WishlistNotifier.new,
);
