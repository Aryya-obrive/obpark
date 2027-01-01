import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/store_models.dart';
import '../data/repositories/store_repository.dart';
import '../data/services/customer_garage_service.dart';
import 'store_provider.dart';

class CartItem {
  final String id;
  final String? productId;
  final String? cartItemId;
  final String name;
  final String brand;
  final double originalPrice;
  final double currentPrice;
  final int quantity;
  final String? imageUrl;
  final String? color;
  final String? size;

  CartItem({
    required this.id,
    this.productId,
    this.cartItemId,
    required this.name,
    required this.brand,
    required this.originalPrice,
    required this.currentPrice,
    this.quantity = 1,
    this.imageUrl,
    this.color,
    this.size,
  });

  CartItem copyWith({
    String? id,
    String? productId,
    String? cartItemId,
    String? name,
    String? brand,
    double? originalPrice,
    double? currentPrice,
    int? quantity,
    String? imageUrl,
    String? color,
    String? size,
  }) {
    return CartItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      cartItemId: cartItemId ?? this.cartItemId,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      originalPrice: originalPrice ?? this.originalPrice,
      currentPrice: currentPrice ?? this.currentPrice,
      quantity: quantity ?? this.quantity,
      imageUrl: imageUrl ?? this.imageUrl,
      color: color ?? this.color,
      size: size ?? this.size,
    );
  }

  factory CartItem.fromProduct(
    StoreProductDto product, {
    int quantity = 1,
    String? color,
    String? size,
    StoreProductEditionDto? edition,
  }) {
    final effectivePrice = edition?.price ?? product.productCost;
    final origPrice = effectivePrice > 0 ? (effectivePrice * 1.25) : 499.0;
    final effectiveImage = (edition != null && edition.fullImageUrl.isNotEmpty)
        ? edition.fullImageUrl
        : product.fullImageUrl;
    final baseId =
        product.productId.isNotEmpty ? product.productId : product.id.toString();
    final effectiveSize = edition?.name ?? size;
    final itemId = edition != null ? '${baseId}_${edition.id}' : baseId;
    return CartItem(
      id: itemId,
      productId: baseId,
      name: product.productName.isNotEmpty ? product.productName : product.productHeading,
      brand: product.categoryName ?? 'Obpark Store',
      originalPrice: origPrice,
      currentPrice: effectivePrice,
      quantity: quantity,
      imageUrl: effectiveImage,
      color: color,
      size: effectiveSize,
    );
  }

  factory CartItem.fromDto(StoreCartItemDto dto) {
    final prod = dto.product;
    final cost = prod?.productCost ?? 0.0;
    final origPrice = cost > 0 ? (cost * 1.25) : 499.0;
    return CartItem(
      id: dto.productId.isNotEmpty ? dto.productId : dto.id,
      productId: dto.productId,
      cartItemId: dto.id,
      name: prod?.productName ?? prod?.productHeading ?? 'Store Item',
      brand: prod?.categoryName ?? 'Obpark Store',
      originalPrice: origPrice,
      currentPrice: cost > 0 ? cost : 299.0,
      quantity: dto.quantity,
      imageUrl: prod?.fullImageUrl,
      color: dto.color,
      size: dto.size,
    );
  }
}

class CartReceiptSnapshot {
  final List<CartItem> items;
  final double totalMrp;
  final double totalDiscount;
  final double deliveryCharges;
  final double couponDiscount;
  final String? appliedCoupon;
  final double grandTotal;

  const CartReceiptSnapshot({
    required this.items,
    required this.totalMrp,
    required this.totalDiscount,
    required this.deliveryCharges,
    required this.couponDiscount,
    required this.appliedCoupon,
    required this.grandTotal,
  });

  factory CartReceiptSnapshot.fromCart(
    CartState cartState,
    CartNotifier cartNotifier, {
    double? overrideAmount,
  }) {
    return CartReceiptSnapshot(
      items: List<CartItem>.from(cartState.items),
      totalMrp: cartNotifier.totalMRP,
      totalDiscount: cartNotifier.totalDiscount,
      deliveryCharges: cartNotifier.deliveryCharges,
      couponDiscount: cartNotifier.discountFreeDelivery,
      appliedCoupon: cartState.appliedCoupon,
      grandTotal: overrideAmount ?? cartNotifier.grandTotal,
    );
  }
}

class CartState {
  final List<CartItem> items;
  final String? appliedCoupon;
  final StoreCouponDto? appliedCouponDetails;
  final Map<String, dynamic>? selectedAddress;
  final List<Map<String, dynamic>> savedAddresses;
  final StoreCartDto? serverCart;
  final bool isLoading;

  CartState({
    required this.items,
    this.appliedCoupon,
    this.appliedCouponDetails,
    this.selectedAddress,
    this.savedAddresses = const [],
    this.serverCart,
    this.isLoading = false,
  });

  CartState copyWith({
    List<CartItem>? items,
    String? appliedCoupon,
    StoreCouponDto? appliedCouponDetails,
    bool clearCoupon = false,
    Map<String, dynamic>? selectedAddress,
    bool clearAddress = false,
    List<Map<String, dynamic>>? savedAddresses,
    StoreCartDto? serverCart,
    bool clearServerCart = false,
    bool? isLoading,
  }) {
    return CartState(
      items: items ?? this.items,
      appliedCoupon: clearCoupon ? null : (appliedCoupon ?? this.appliedCoupon),
      appliedCouponDetails: clearCoupon
          ? null
          : (appliedCouponDetails ?? this.appliedCouponDetails),
      selectedAddress: clearAddress ? null : (selectedAddress ?? this.selectedAddress),
      savedAddresses: savedAddresses ?? this.savedAddresses,
      serverCart: clearServerCart ? null : (serverCart ?? this.serverCart),
      isLoading: isLoading ?? this.isLoading,
    );
  }

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);
}

class CartNotifier extends Notifier<CartState> {
  static const String _kSavedAddressKey = 'saved_store_location';
  static const String _kSavedAddressesListKey = 'saved_store_addresses_list';
  StoreRepository get _repo => ref.read(storeRepositoryProvider);

  @override
  CartState build() {
    // Initial fetch from backend if user is logged in & restore saved location
    Future.microtask(() {
      loadCartFromBackend();
      loadPersistedAddress();
    });
    return CartState(items: []);
  }

  Future<void> loadPersistedAddress() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // 1. Load saved addresses list
      List<Map<String, dynamic>> addressesList = [];
      final rawList = prefs.getString(_kSavedAddressesListKey);
      if (rawList != null && rawList.isNotEmpty) {
        try {
          final decodedList = jsonDecode(rawList);
          if (decodedList is List) {
            addressesList = decodedList.whereType<Map<String, dynamic>>().toList();
          }
        } catch (_) {}
      }

      // 2. Load currently selected address
      Map<String, dynamic>? selected;
      final rawSelected = prefs.getString(_kSavedAddressKey);
      if (rawSelected != null && rawSelected.isNotEmpty) {
        try {
          final decoded = jsonDecode(rawSelected);
          if (decoded is Map<String, dynamic>) {
            selected = decoded;
            final exists = addressesList.any((a) =>
                a['fullAddress'] == decoded['fullAddress'] &&
                a['houseNo'] == decoded['houseNo']);
            if (!exists) {
              addressesList.add(selected);
            }
          }
        } catch (_) {}
      }

      // 3. Fallback / Merge: Check default billing address from backend
      try {
        final billingAddresses = await _repo.getBillingAddresses();
        for (final defaultAddr in billingAddresses) {
          final addressData = {
            'id': defaultAddr.id,
            'houseNo': defaultAddr.addressLine1,
            'landmark': defaultAddr.addressLine2 ?? '',
            'name': defaultAddr.fullName.isNotEmpty ? defaultAddr.fullName : 'Home',
            'contact': defaultAddr.phoneNumber,
            'type': 'Home',
            'fullAddress': defaultAddr.fullAddress.isNotEmpty
                ? defaultAddr.fullAddress
                : '${defaultAddr.addressLine1}, ${defaultAddr.city}'.trim(),
            'city': defaultAddr.city,
            'label': defaultAddr.city.isNotEmpty ? defaultAddr.city : 'Home',
          };
          final exists = addressesList.any((a) =>
              a['fullAddress'] == addressData['fullAddress'] &&
              a['houseNo'] == addressData['houseNo']);
          if (!exists) {
            addressesList.add(addressData);
          }
          if (selected == null && defaultAddr.isDefault) {
            selected = addressData;
          }
        }
      } catch (_) {}

      // 4. Merge saved customer addresses (/customer/addresses) so Store & Cart
      //    always have saved addresses without needing to visit Profile > Saved Address first.
      try {
        final remoteAddresses = await CustomerGarageService().getAddresses();
        for (final dto in remoteAddresses) {
          final addressData = dto.toUiMap();
          final exists = addressesList.any((a) =>
              (a['id'] != null && a['id'].toString() == dto.id) ||
              (a['fullAddress'] == addressData['fullAddress'] &&
                  a['houseNo'] == addressData['houseNo']));
          if (!exists) {
            addressesList.add(addressData);
          }
          if (selected == null && dto.isDefault) {
            selected = addressData;
          }
        }
      } catch (_) {}

      if (selected == null && addressesList.isNotEmpty) {
        selected = addressesList.first;
      }

      state = state.copyWith(
        selectedAddress: selected,
        savedAddresses: addressesList,
      );

      if (selected != null) {
        await prefs.setString(_kSavedAddressKey, jsonEncode(selected));
      }
      if (addressesList.isNotEmpty) {
        await prefs.setString(_kSavedAddressesListKey, jsonEncode(addressesList));
      }
    } catch (e) {
      debugPrint('Error loading persisted address: $e');
    }
  }

  Future<void> loadCartFromBackend() async {
    if (state.savedAddresses.isEmpty || state.selectedAddress == null) {
      loadPersistedAddress();
    }
    if (state.items.isEmpty) {
      state = state.copyWith(isLoading: true);
    }
    try {
      final cartDto = await _repo.getCart();
      if (cartDto != null) {
        if (cartDto.items.isNotEmpty) {
          final loadedItems = cartDto.items.map((dto) => CartItem.fromDto(dto)).toList();
          state = state.copyWith(
            items: loadedItems,
            serverCart: cartDto,
            appliedCoupon: cartDto.appliedCoupon ?? state.appliedCoupon,
            isLoading: false,
          );
        } else {
          state = state.copyWith(serverCart: cartDto, isLoading: false);
        }
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  void addItem(CartItem item) {
    final index = state.items.indexWhere((element) => element.id == item.id);
    if (index != -1) {
      incrementQuantity(item.id);
    } else {
      state = state.copyWith(items: [...state.items, item], clearServerCart: true);
      // Sync with backend
      final pId = item.productId ?? item.id;
      _repo.addToCart(
        productId: pId,
        quantity: item.quantity,
        color: item.color,
        size: item.size,
      ).then((cartDto) {
        if (cartDto != null && cartDto.items.isNotEmpty) {
          final matched = cartDto.items.firstWhere(
            (i) => i.productId == pId,
            orElse: () => cartDto.items.last,
          );
          state = state.copyWith(
            serverCart: cartDto,
            items: [
              for (final i in state.items)
                if (i.id == item.id)
                  i.copyWith(cartItemId: matched.id)
                else
                  i
            ],
          );
        }
      });
    }
  }

  void addProduct(StoreProductDto product, {StoreProductEditionDto? edition}) {
    addItem(CartItem.fromProduct(product, edition: edition));
  }

  Future<void> addProducts(List<StoreProductDto> products) async {
    for (final product in products) {
      addProduct(product);
    }
  }

  void removeItem(String id) {
    final item = state.items.firstWhere((i) => i.id == id, orElse: () => CartItem(id: id, name: '', brand: '', originalPrice: 0, currentPrice: 0));
    state = state.copyWith(
      items: state.items.where((i) => i.id != id).toList(),
      clearServerCart: true,
    );
    final itemIdToDelete = item.cartItemId ?? item.id;
    _repo.removeFromCart(itemIdToDelete);
  }

  void incrementQuantity(String id) {
    final item = state.items.firstWhere((i) => i.id == id, orElse: () => CartItem(id: id, name: '', brand: '', originalPrice: 0, currentPrice: 0));
    final newQty = item.quantity + 1;
    state = state.copyWith(
      clearServerCart: true,
      items: [
        for (final i in state.items)
          if (i.id == id)
            i.copyWith(quantity: newQty)
          else
            i
      ],
    );
    final itemIdToUpdate = item.cartItemId ?? item.id;
    _repo.updateCartItemQuantity(itemId: itemIdToUpdate, quantity: newQty).then((cartDto) {
      if (cartDto != null) state = state.copyWith(serverCart: cartDto);
    });
  }

  void decrementQuantity(String id) {
    final itemIndex = state.items.indexWhere((item) => item.id == id);
    if (itemIndex != -1) {
      final item = state.items[itemIndex];
      if (item.quantity > 1) {
        final newQty = item.quantity - 1;
        state = state.copyWith(
          clearServerCart: true,
          items: [
            for (final i in state.items)
              if (i.id == id)
                i.copyWith(quantity: newQty)
              else
                i
          ],
        );
        final itemIdToUpdate = item.cartItemId ?? item.id;
        _repo.updateCartItemQuantity(itemId: itemIdToUpdate, quantity: newQty).then((cartDto) {
          if (cartDto != null) state = state.copyWith(serverCart: cartDto);
        });
      } else {
        removeItem(id);
      }
    }
  }

  Future<void> clearCart({bool syncBackend = false}) async {
    final itemsToRemove = List<CartItem>.from(state.items);
    state = state.copyWith(
      items: [],
      clearCoupon: true,
      clearServerCart: true,
    );
    if (syncBackend && itemsToRemove.isNotEmpty) {
      await Future.wait(
        itemsToRemove.map((item) {
          final itemId = item.cartItemId ?? item.id;
          return _repo.removeFromCart(itemId).catchError((_) => false);
        }),
      );
    }
  }

  /// Resets in-memory cart, coupon, and address state on logout without
  /// issuing network calls.
  void resetOnLogout() {
    state = CartState(items: []);
  }

  void applyCoupon(StoreCouponDto coupon) {
    state = state.copyWith(
      appliedCoupon: coupon.code,
      appliedCouponDetails: coupon,
    );
  }

  void removeCoupon() {
    state = state.copyWith(clearCoupon: true);
  }

  void setAddress(Map<String, dynamic> addressData) {
    final updatedList = List<Map<String, dynamic>>.from(state.savedAddresses);
    final existsIndex = updatedList.indexWhere((a) =>
        (a['fullAddress'] != null && a['fullAddress'] == addressData['fullAddress']) ||
        (a['houseNo'] != null && a['houseNo'] == addressData['houseNo'] && a['name'] == addressData['name']));
    if (existsIndex != -1) {
      updatedList[existsIndex] = addressData;
    } else {
      updatedList.add(addressData);
    }

    state = state.copyWith(
      selectedAddress: addressData,
      savedAddresses: updatedList,
    );
    _persistAddress(addressData);
    _persistAddressesList(updatedList);
  }

  void selectAddress(Map<String, dynamic> addressData) {
    state = state.copyWith(selectedAddress: addressData);
    _persistAddress(addressData);
  }

  void updateSavedAddress(Map<String, dynamic> oldAddress, Map<String, dynamic> newAddress) {
    final updatedList = List<Map<String, dynamic>>.from(state.savedAddresses);
    final index = updatedList.indexWhere((a) =>
        (oldAddress['id'] != null && a['id'] != null && a['id'] == oldAddress['id']) ||
        (a['fullAddress'] == oldAddress['fullAddress'] && a['houseNo'] == oldAddress['houseNo']) ||
        (a['fullAddress'] == oldAddress['fullAddress'] && a['name'] == oldAddress['name']));

    if (index != -1) {
      updatedList[index] = newAddress;
    } else {
      updatedList.add(newAddress);
    }

    Map<String, dynamic>? newSelected = state.selectedAddress;
    final isSelectedUpdated = state.selectedAddress != null && (
        (oldAddress['id'] != null && state.selectedAddress!['id'] != null && state.selectedAddress!['id'] == oldAddress['id']) ||
        (state.selectedAddress!['fullAddress'] == oldAddress['fullAddress'] && state.selectedAddress!['houseNo'] == oldAddress['houseNo']) ||
        (state.selectedAddress!['fullAddress'] == oldAddress['fullAddress'] && state.selectedAddress!['name'] == oldAddress['name'])
    );

    if (isSelectedUpdated) {
      newSelected = newAddress;
    }

    state = state.copyWith(
      selectedAddress: newSelected,
      savedAddresses: updatedList,
    );
    if (newSelected != null) {
      _persistAddress(newSelected);
    }
    _persistAddressesList(updatedList);
  }

  Future<void> removeSavedAddress(Map<String, dynamic> addressData) async {
    final updatedList = List<Map<String, dynamic>>.from(state.savedAddresses)
      ..removeWhere((a) =>
          (addressData['id'] != null && a['id'] != null && a['id'] == addressData['id']) ||
          (a['fullAddress'] == addressData['fullAddress'] && a['houseNo'] == addressData['houseNo']) ||
          (a['fullAddress'] == addressData['fullAddress'] && a['name'] == addressData['name']));

    Map<String, dynamic>? newSelected = state.selectedAddress;
    final isSelectedRemoved = state.selectedAddress != null && (
        (addressData['id'] != null && state.selectedAddress!['id'] != null && state.selectedAddress!['id'] == addressData['id']) ||
        (state.selectedAddress!['fullAddress'] == addressData['fullAddress'] && state.selectedAddress!['houseNo'] == addressData['houseNo']) ||
        (state.selectedAddress!['fullAddress'] == addressData['fullAddress'] && state.selectedAddress!['name'] == addressData['name'])
    );

    if (isSelectedRemoved) {
      newSelected = updatedList.isNotEmpty ? updatedList.first : null;
    }
    state = state.copyWith(
      selectedAddress: newSelected,
      clearAddress: newSelected == null,
      savedAddresses: updatedList,
    );
    if (newSelected != null) {
      _persistAddress(newSelected);
    } else {
      clearAddress();
    }
    _persistAddressesList(updatedList);
  }

  Future<void> _persistAddress(Map<String, dynamic> addressData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kSavedAddressKey, jsonEncode(addressData));
    } catch (e) {
      debugPrint('Error persisting address: $e');
    }
  }

  Future<void> _persistAddressesList(List<Map<String, dynamic>> list) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kSavedAddressesListKey, jsonEncode(list));
    } catch (e) {
      debugPrint('Error persisting addresses list: $e');
    }
  }

  Future<void> clearAddress() async {
    state = state.copyWith(clearAddress: true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_kSavedAddressKey);
    } catch (e) {
      debugPrint('Error clearing address: $e');
    }
  }

  double get totalMRP {
    return state.items.fold<double>(0.0, (double total, CartItem item) => total + (item.originalPrice * item.quantity));
  }

  double get totalDiscount {
    return state.items.fold<double>(0.0, (double total, CartItem item) => total + ((item.originalPrice - item.currentPrice) * item.quantity));
  }

  double get subtotal {
    return state.items.fold<double>(
      0.0,
      (double total, CartItem item) => total + (item.currentPrice * item.quantity),
    );
  }

  double get gstAmount {
    if (state.items.isEmpty) return 0;
    final serverGst = state.serverCart?.gst;
    if (serverGst != null && serverGst > 0) return serverGst;
    return subtotal * 0.18; // Default 18% GST matching backend pricingEngine
  }

  double get deliveryCharges {
    if (state.items.isEmpty) return 0;
    if (state.serverCart != null) return state.serverCart!.shipping;
    return subtotal < 1500.0 ? 50.0 : 0.0;
  }

  double get handlingCharges {
    if (state.items.isEmpty) return 0;
    if (state.serverCart != null) return state.serverCart!.platformFee;
    if (subtotal >= 1000.0) return 0.0;
    return state.items.length <= 1 ? 15.0 : 10.0;
  }

  double get discountFreeDelivery {
    if (state.items.isEmpty) return 0;
    final coupon = state.appliedCouponDetails;
    if (coupon == null) return 0;
    return coupon.calculateDiscount(subtotal);
  }

  double get grandTotal {
    if (state.items.isEmpty) return 0;
    final serverTotal = state.serverCart?.total;
    if (serverTotal != null && serverTotal > 0) {
      final adjusted = serverTotal - discountFreeDelivery;
      return adjusted > 0 ? adjusted : 0;
    }
    final total = subtotal + gstAmount + deliveryCharges + handlingCharges - discountFreeDelivery;
    return total > 0 ? total : 0;
  }

  int get itemCount {
    return state.items.fold<int>(0, (int sum, CartItem item) => sum + item.quantity);
  }
}

final cartProvider = NotifierProvider<CartNotifier, CartState>(() {
  return CartNotifier();
});
