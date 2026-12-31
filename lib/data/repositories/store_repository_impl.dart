import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/store_models.dart';
import '../services/api_client.dart';
import 'store_repository.dart';

class StoreRepositoryImpl implements StoreRepository {
  final ApiClient _apiClient;

  StoreRepositoryImpl({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  List<dynamic> _extractList(dynamic decoded, List<String> keys) {
    if (decoded is List) return decoded;
    if (decoded is Map<String, dynamic>) {
      for (final key in keys) {
        if (decoded[key] is List) return decoded[key] as List<dynamic>;
      }
      final data = decoded['data'];
      if (data is List) return data;
      if (data is Map<String, dynamic>) {
        for (final key in keys) {
          if (data[key] is List) return data[key] as List<dynamic>;
        }
      }
    }
    return const [];
  }

  Map<String, dynamic>? _extractMap(dynamic decoded, [List<String> keys = const ['data']]) {
    if (decoded is! Map<String, dynamic>) return null;
    for (final key in keys) {
      if (decoded[key] is Map<String, dynamic>) {
        return decoded[key] as Map<String, dynamic>;
      }
    }
    return decoded;
  }

  String _extractErrorMessage(String body, String fallback) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic> && decoded['message'] != null) {
        final msg = decoded['message'];
        if (msg is List) return msg.join(', ');
        return msg.toString();
      }
    } catch (_) {}
    return fallback;
  }

  @override
  Future<List<StoreCategoryDto>> getCategories() async {
    try {
      final response = await _apiClient.get('/categories', authenticated: true);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body);
        final rawList = _extractList(decoded, ['categories', 'items', 'data']);
        return rawList
            .whereType<Map<String, dynamic>>()
            .map((item) => StoreCategoryDto.fromJson(item))
            .toList();
      }
      debugPrint('Store getCategories HTTP ${response.statusCode}: ${response.body}');
    } catch (e) {
      debugPrint('Error fetching categories: $e');
    }
    return [];
  }

  @override
  Future<List<StoreProductDto>> getProducts({
    String? category,
    String? categorySlug,
    String? search,
    int? limit,
    int? offset,
  }) async {
    final queryParams = <String, String>{};
    if (category != null && category.isNotEmpty) {
      queryParams['category'] = category;
    }
    if (categorySlug != null && categorySlug.isNotEmpty) {
      queryParams['categoryslug'] = categorySlug;
    }
    if (search != null && search.isNotEmpty) {
      queryParams['search'] = search;
    }
    if (limit != null) {
      queryParams['limit'] = limit.toString();
    }
    if (offset != null) {
      queryParams['offset'] = offset.toString();
    }

    final uriString = queryParams.isEmpty
        ? '/products'
        : '/products?${Uri(queryParameters: queryParams).query}';

    var response = await _apiClient.get(uriString, authenticated: true);
    if (response.statusCode == 400 && limit != null) {
      // Retry without `limit` if backend DTO rejects explicit limit query param.
      queryParams.remove('limit');
      final fallbackUri = queryParams.isEmpty
          ? '/products'
          : '/products?${Uri(queryParameters: queryParams).query}';
      response = await _apiClient.get(fallbackUri, authenticated: true);
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final decoded = jsonDecode(response.body);
      final rawList = _extractList(
        decoded,
        ['products', 'items', 'results', 'records', 'rows', 'data'],
      );
      final parsed = <StoreProductDto>[];
      for (final item in rawList) {
        if (item is Map) {
          try {
            parsed.add(
              StoreProductDto.fromJson(Map<String, dynamic>.from(item)),
            );
          } catch (e) {
            debugPrint('Store skipped malformed product: $e');
          }
        }
      }
      debugPrint('Store getProducts($uriString) -> ${parsed.length} items');
      return parsed;
    }

    debugPrint('Store getProducts HTTP ${response.statusCode}: ${response.body}');
    throw Exception(
      _extractErrorMessage(
        response.body,
        'Unable to load store products (${response.statusCode}).',
      ),
    );
  }

  @override
  Future<List<StoreProductDto>> getFeaturedProducts() async {
    try {
      final response = await _apiClient.get('/products/featured', authenticated: true);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body);
        final rawList = _extractList(decoded, ['products', 'items', 'data']);
        return rawList
            .whereType<Map<String, dynamic>>()
            .map((item) => StoreProductDto.fromJson(item))
            .toList();
      }
      debugPrint('Store getFeaturedProducts HTTP ${response.statusCode}: ${response.body}');
    } catch (e) {
      debugPrint('Error fetching featured products: $e');
    }
    return [];
  }

  @override
  Future<StoreProductDto?> getProductById(String id) async {
    try {
      final response = await _apiClient.get('/products/$id', authenticated: true);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final map = _extractMap(jsonDecode(response.body), ['product', 'data']);
        if (map != null) {
          return StoreProductDto.fromJson(map);
        }
      }
    } catch (e) {
      debugPrint('Error fetching product by id: $e');
    }
    return null;
  }

  @override
  Future<StoreCartDto?> getCart() async {
    try {
      final response = await _apiClient.get('/cart', authenticated: true);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return StoreCartDto.fromJson(decoded);
        }
      }
    } catch (e) {
      debugPrint('Error fetching cart: $e');
    }
    return null;
  }

  @override
  Future<StoreCartDto?> addToCart({
    required String productId,
    int quantity = 1,
    String? color,
    String? size,
  }) async {
    try {
      final body = {
        'productId': productId,
        'quantity': quantity,
        if (color != null) 'color': color,
        if (size != null) 'size': size,
      };
      final response = await _apiClient.post('/cart/items', body: body, authenticated: true);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return StoreCartDto.fromJson(decoded);
        }
        return await getCart();
      }
    } catch (e) {
      debugPrint('Error adding to cart: $e');
    }
    return null;
  }

  @override
  Future<StoreCartDto?> updateCartItemQuantity({
    required String itemId,
    required int quantity,
  }) async {
    try {
      final body = {'quantity': quantity};
      final response = await _apiClient.patch('/cart/items/$itemId', body: body, authenticated: true);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return StoreCartDto.fromJson(decoded);
        }
        return await getCart();
      }
    } catch (e) {
      debugPrint('Error updating cart item quantity: $e');
    }
    return null;
  }

  @override
  Future<bool> removeFromCart(String itemId) async {
    try {
      final response = await _apiClient.delete('/cart/items/$itemId', authenticated: true);
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      debugPrint('Error removing from cart: $e');
      return false;
    }
  }

  @override
  Future<List<BillingAddressDto>> getBillingAddresses() async {
    try {
      final response = await _apiClient.get('/billing', authenticated: true);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body);
        final rawList = _extractList(
          decoded,
          ['addresses', 'billing', 'items', 'data'],
        );
        return rawList
            .whereType<Map>()
            .map((item) => BillingAddressDto.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      }
    } catch (e) {
      debugPrint('Error fetching billing addresses: $e');
    }
    return [];
  }

  @override
  Future<BillingAddressDto?> createBillingAddress(CreateBillingDetailsDto dto) async {
    final response = await _apiClient.post(
      '/billing',
      body: dto.toJson(),
      authenticated: true,
    );
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final decoded = jsonDecode(response.body);
      final map = _extractMap(decoded, ['billing', 'address', 'data']);
      if (map != null) {
        return BillingAddressDto.fromJson(map);
      }
      throw Exception('Invalid billing address response from server.');
    }
    throw Exception(
      _extractErrorMessage(
        response.body,
        'Failed to save delivery address (HTTP ${response.statusCode}).',
      ),
    );
  }

  @override
  Future<BillingAddressDto?> getBillingAddressById(String id) async {
    try {
      final response = await _apiClient.get('/billing/$id', authenticated: true);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return BillingAddressDto.fromJson(decoded);
        }
      }
    } catch (e) {
      debugPrint('Error getting billing address by id: $e');
    }
    return null;
  }

  @override
  Future<BillingAddressDto?> updateBillingAddress(String id, Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.patch('/billing/$id', body: data, authenticated: true);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return BillingAddressDto.fromJson(decoded);
        }
      }
    } catch (e) {
      debugPrint('Error updating billing address: $e');
    }
    return null;
  }

  @override
  Future<bool> deleteBillingAddress(String id) async {
    try {
      final response = await _apiClient.delete('/billing/$id', authenticated: true);
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      debugPrint('Error deleting billing address: $e');
      return false;
    }
  }

  @override
  Future<PaymentOrderResponseDto?> createPaymentOrder(CreatePaymentOrderDto dto) async {
    final response = await _apiClient.post(
      '/payment/create',
      body: dto.toJson(),
      authenticated: true,
    );
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final decoded = jsonDecode(response.body);
      if (decoded is Map) {
        return PaymentOrderResponseDto.fromJson(
          Map<String, dynamic>.from(decoded),
        );
      }
      throw Exception('Invalid payment order response from backend.');
    }
    throw Exception(
      _extractErrorMessage(
        response.body,
        'Failed to create payment order (HTTP ${response.statusCode}).',
      ),
    );
  }

  @override
  Future<Map<String, dynamic>?> verifyPayment(VerifyPaymentDto dto) async {
    final response = await _apiClient.post(
      '/payment/verify',
      body: dto.toJson(),
      authenticated: true,
    );
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.trim().isEmpty) {
        return <String, dynamic>{'verified': true};
      }
      final decoded = jsonDecode(response.body);
      if (decoded is Map) {
        final map = Map<String, dynamic>.from(decoded);
        if (map['verified'] == false || map['success'] == false) {
          throw Exception(
            _extractErrorMessage(
              response.body,
              'Payment verification failed.',
            ),
          );
        }
        return map;
      }
      return <String, dynamic>{'verified': true};
    }
    throw Exception(
      _extractErrorMessage(
        response.body,
        'Payment verification failed (HTTP ${response.statusCode}).',
      ),
    );
  }

  @override
  Future<List<StoreOrderDto>> getMyOrders() async {
    var response = await _apiClient.get('/orders', authenticated: true);
    if (response.statusCode == 404) {
      response = await _apiClient.get('/orders/my', authenticated: true);
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.trim().isEmpty) return const [];
      final decoded = jsonDecode(response.body);
      final rawList = _extractList(
        decoded,
        ['orders', 'items', 'data', 'results', 'records'],
      );
      final orders = <StoreOrderDto>[];
      for (final entry in rawList) {
        if (entry is Map) {
          try {
            orders.add(
              StoreOrderDto.fromJson(Map<String, dynamic>.from(entry)),
            );
          } catch (e) {
            debugPrint('Store skipped malformed order: $e');
          }
        }
      }
      orders.sort((a, b) {
        final aDt = a.createdAt ?? DateTime(2000);
        final bDt = b.createdAt ?? DateTime(2000);
        return bDt.compareTo(aDt);
      });
      return orders;
    }

    throw Exception(
      _extractErrorMessage(
        response.body,
        'Unable to load your store orders (HTTP ${response.statusCode}).',
      ),
    );
  }

  @override
  Future<List<StoreCouponDto>> getCoupons() async {
    final response =
        await _apiClient.get('/coupons/available', authenticated: true);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.trim().isEmpty) return const [];
      final decoded = jsonDecode(response.body);
      final rawList = _extractList(
        decoded,
        ['coupons', 'items', 'data', 'results', 'records'],
      );
      final coupons = <StoreCouponDto>[];
      for (final entry in rawList) {
        if (entry is Map) {
          try {
            final dto =
                StoreCouponDto.fromJson(Map<String, dynamic>.from(entry));
            if (dto.isValidNow) {
              coupons.add(dto);
            }
          } catch (e) {
            debugPrint('Store skipped malformed coupon: $e');
          }
        }
      }
      return coupons;
    }

    throw Exception(
      _extractErrorMessage(
        response.body,
        'Unable to load store coupons (HTTP ${response.statusCode}).',
      ),
    );
  }
}
