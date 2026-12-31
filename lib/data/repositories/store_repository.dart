import '../models/store_models.dart';

abstract class StoreRepository {
  Future<List<StoreCategoryDto>> getCategories();
  Future<List<StoreProductDto>> getProducts({
    String? category,
    String? categorySlug,
    String? search,
    int? limit,
    int? offset,
  });
  Future<List<StoreProductDto>> getFeaturedProducts();
  Future<StoreProductDto?> getProductById(String id);

  // Cart
  Future<StoreCartDto?> getCart();
  Future<StoreCartDto?> addToCart({
    required String productId,
    int quantity = 1,
    String? color,
    String? size,
  });
  Future<StoreCartDto?> updateCartItemQuantity({
    required String itemId,
    required int quantity,
  });
  Future<bool> removeFromCart(String itemId);

  // Billing / Address
  Future<List<BillingAddressDto>> getBillingAddresses();
  Future<BillingAddressDto?> createBillingAddress(CreateBillingDetailsDto dto);
  Future<BillingAddressDto?> getBillingAddressById(String id);
  Future<BillingAddressDto?> updateBillingAddress(String id, Map<String, dynamic> data);
  Future<bool> deleteBillingAddress(String id);

  // Payment, Orders & Coupons
  Future<PaymentOrderResponseDto?> createPaymentOrder(CreatePaymentOrderDto dto);
  Future<Map<String, dynamic>?> verifyPayment(VerifyPaymentDto dto);
  Future<List<StoreOrderDto>> getMyOrders();
  Future<List<StoreCouponDto>> getCoupons();
}
