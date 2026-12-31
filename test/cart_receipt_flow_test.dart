import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ob_park/Screens/homescreen/book_driver/BookDriverPreferenceScreen.dart';
import 'package:ob_park/Screens/homescreen/book_driver/BookDriverTripCompletedScreen.dart';
import 'package:ob_park/Screens/homescreen/book_mechanic/BookMechanicCompletedScreen.dart';
import 'package:ob_park/Screens/profile/MyOrdersScreen.dart';
import 'package:ob_park/Screens/stores/CartPaymentFailedScreen.dart';
import 'package:ob_park/Screens/stores/CartPaymentSuccessScreen.dart';
import 'package:ob_park/Screens/stores/CartReceiptScreen.dart';
import 'package:ob_park/Screens/stores/CouponScreen.dart';
import 'package:ob_park/data/models/store_models.dart';
import 'package:ob_park/data/repositories/store_repository.dart';
import 'package:ob_park/providers/cart_provider.dart';
import 'package:ob_park/providers/store_provider.dart';
import 'package:ob_park/services/receipt_service.dart';

class _FakeStoreRepository implements StoreRepository {
  final List<StoreOrderDto> ordersToReturn;
  final List<StoreCouponDto> couponsToReturn;

  _FakeStoreRepository({
    this.ordersToReturn = const [],
    this.couponsToReturn = const [],
  });

  @override
  Future<List<StoreOrderDto>> getMyOrders() async => ordersToReturn;

  @override
  Future<List<StoreCouponDto>> getCoupons() async => couponsToReturn;

  @override
  Future<StoreCartDto?> addToCart({
    required String productId,
    int quantity = 1,
    String? color,
    String? size,
  }) async =>
      null;

  @override
  Future<BillingAddressDto?> createBillingAddress(
          CreateBillingDetailsDto dto) async =>
      null;

  @override
  Future<PaymentOrderResponseDto?> createPaymentOrder(
          CreatePaymentOrderDto dto) async =>
      null;

  @override
  Future<bool> deleteBillingAddress(String id) async => true;

  @override
  Future<BillingAddressDto?> getBillingAddressById(String id) async => null;

  @override
  Future<List<BillingAddressDto>> getBillingAddresses() async => const [];

  @override
  Future<StoreCartDto?> getCart() async => null;

  @override
  Future<List<StoreCategoryDto>> getCategories() async => const [];

  @override
  Future<List<StoreProductDto>> getFeaturedProducts() async => const [];

  @override
  Future<StoreProductDto?> getProductById(String id) async => null;

  @override
  Future<List<StoreProductDto>> getProducts({
    String? category,
    String? categorySlug,
    String? search,
    int? limit,
    int? offset,
  }) async =>
      const [];

  @override
  Future<bool> removeFromCart(String itemId) async => true;

  @override
  Future<BillingAddressDto?> updateBillingAddress(
          String id, Map<String, dynamic> data) async =>
      null;

  @override
  Future<StoreCartDto?> updateCartItemQuantity({
    required String itemId,
    required int quantity,
  }) async =>
      null;

  @override
  Future<Map<String, dynamic>?> verifyPayment(VerifyPaymentDto dto) async =>
      {'verified': true};
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'CartPaymentSuccessScreen empties cart on confirmed payment while CartReceiptScreen keeps snapshot items',
    (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(cartProvider.notifier).addItem(
            CartItem(
              id: 'item-1',
              name: 'OBPARK Dashcam Pro',
              brand: 'OBPARK',
              originalPrice: 3999,
              currentPrice: 2999,
              quantity: 1,
            ),
          );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const CartPaymentSuccessScreen(
                            orderId: 'PREVIEW-12345',
                            paymentId: 'pay_debug_123',
                            amount: 2999,
                            autoTransitionDelay: Duration(milliseconds: 200),
                          ),
                        ),
                      );
                    },
                    child: const Text('Go'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Go'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Payment Successful!'), findsOneWidget);
      // Cart is emptied automatically on confirmed payment while receipt keeps snapshot
      expect(container.read(cartProvider).items, isEmpty);

      // Advance past autoTransitionDelay + route transition
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(CartReceiptScreen), findsOneWidget);
      expect(find.text('Printing receipt...'), findsOneWidget);
      expect(find.text('TOTAL:'), findsOneWidget);
      expect(find.text('OBPARK Dashcam Pro x1'), findsOneWidget);

      // Wait for printer animation (3200ms default) + PAID stamp to complete
      await tester.pump(const Duration(milliseconds: 3300));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('*** PAID E-RECEIPT ***'), findsOneWidget);
      expect(find.text('PAID'), findsOneWidget);

      // Scroll down to bottom of receipt to see SAVE and SHARE pill buttons
      await tester.drag(
          find.byType(SingleChildScrollView), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(find.text('SAVE'), findsOneWidget);
      expect(find.text('SHARE'), findsOneWidget);

      // Scroll back to top and tap simple Home icon button -> pops back to root
      await tester.drag(
          find.byType(SingleChildScrollView), const Offset(0, 400));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.home_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Go'), findsOneWidget);
      expect(container.read(cartProvider).items, isEmpty);
    },
  );

  testWidgets(
    'CartPaymentFailedScreen preserves cart items and returns on Retry Payment',
    (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(cartProvider.notifier).addItem(
            CartItem(
              id: 'item-1',
              name: 'OBPARK Dashcam Pro',
              brand: 'OBPARK',
              originalPrice: 3999,
              currentPrice: 2999,
              quantity: 1,
            ),
          );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const CartPaymentFailedScreen(
                            orderId: 'FAILED-999',
                            amount: 2999,
                            errorMessage: 'Insufficient balance',
                          ),
                        ),
                      );
                    },
                    child: const Text('Fail'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Fail'));
      await tester.pumpAndSettle();

      expect(find.text('PAYMENT FAILED'), findsOneWidget);
      expect(find.text('Insufficient balance'), findsOneWidget);
      expect(find.text('Retry Payment'), findsOneWidget);
      expect(container.read(cartProvider).items, isNotEmpty);

      await tester.tap(find.text('Retry Payment'));
      await tester.pumpAndSettle();

      expect(find.text('Fail'), findsOneWidget);
      expect(container.read(cartProvider).items, isNotEmpty);
    },
  );

  testWidgets(
    'MyOrdersScreen displays store orders with View, Download, and Share options',
    (tester) async {
      final fakeRepo = _FakeStoreRepository(
        ordersToReturn: [
          StoreOrderDto(
            id: 'ord_pending_abandoned',
            orderCode: 'OP-1767160000000',
            status: 'PENDING',
            paymentStatus: 'PENDING',
            totalAmount: 12397,
            items: const [
              StoreOrderItemDto(
                id: 'it_pending',
                productId: 'p_pending',
                name: 'Abandoned Pending Item',
                quantity: 1,
                unitPrice: 12397,
                totalPrice: 12397,
              ),
            ],
          ),
          StoreOrderDto(
            id: 'ord_live_77',
            orderCode: 'OBP-7701',
            paymentId: 'pay_live_77',
            status: 'IN_TRANSIT',
            paymentStatus: 'PAID',
            totalAmount: 1499,
            subtotal: 1799,
            discount: 300,
            shippingSummary: 'Bengaluru 560001',
            createdAt: DateTime(2026, 12, 31, 10, 30),
            items: const [
              StoreOrderItemDto(
                id: 'it_1',
                productId: 'p_1',
                name: 'OBPARK Tyre Inflator',
                quantity: 1,
                unitPrice: 1499,
                totalPrice: 1499,
              ),
            ],
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            storeRepositoryProvider.overrideWithValue(fakeRepo),
          ],
          child: const MaterialApp(
            home: MyOrdersScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Abandoned Pending Item × 1'), findsNothing);
      expect(find.text('Order #OBP-7701'), findsOneWidget);
      expect(find.text('IN TRANSIT'), findsOneWidget);
      expect(find.text('OBPARK Tyre Inflator × 1'), findsOneWidget);
      expect(find.text('View'), findsOneWidget);
      expect(find.text('Download'), findsOneWidget);
      expect(find.text('Share'), findsOneWidget);
      expect(find.text('Book Driver'), findsNothing);
      expect(find.text('Book Mechanic'), findsNothing);

      // Tapping View opens animated CartReceiptScreen without clearing active cart
      await tester.tap(find.text('View'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(CartReceiptScreen), findsOneWidget);
    },
  );

  testWidgets(
    'CouponScreen fetches real backend coupons, rejects unknown codes, and applies discount to Cart',
    (tester) async {
      final fakeRepo = _FakeStoreRepository(
        couponsToReturn: [
          const StoreCouponDto(
            id: 'c_1',
            code: 'OBP200',
            title: 'Festive Flat Off',
            discountType: 'FLAT',
            discountValue: 200,
            minOrderAmount: 500,
            isActive: true,
          ),
        ],
      );

      final container = ProviderContainer(
        overrides: [
          storeRepositoryProvider.overrideWithValue(fakeRepo),
        ],
      );
      addTearDown(container.dispose);

      container.read(cartProvider.notifier).addItem(
            CartItem(
              id: 'item-1',
              name: 'OBPARK Dashcam Pro',
              brand: 'OBPARK',
              originalPrice: 2500,
              currentPrice: 2000,
              quantity: 1,
            ),
          );
      final totalBefore = container.read(cartProvider.notifier).grandTotal;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: CouponScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Shows real backend coupon
      expect(find.text('OBP200'), findsOneWidget);

      // Typing a non-existent mock code is rejected
      await tester.enterText(find.byType(TextField), 'FAKE100');
      await tester.tap(find.text('APPLY').first);
      await tester.pumpAndSettle();
      expect(container.read(cartProvider).appliedCoupon, isNull);

      // Applying the real backend coupon updates discount and grandTotal
      await tester.tap(find.text('APPLY').last);
      await tester.pumpAndSettle();

      expect(container.read(cartProvider).appliedCoupon, 'OBP200');
      expect(container.read(cartProvider.notifier).discountFreeDelivery, 200.0);
      expect(
        container.read(cartProvider.notifier).grandTotal,
        closeTo(totalBefore - 200.0, 0.01),
      );
    },
  );

  testWidgets(
    'Driver invoice CartReceiptScreen uses back button and renders customReceiptData',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => CartReceiptScreen(
                            useBackButton: true,
                            orderId: 'OBD-555',
                            amount: 549,
                            printDuration: const Duration(milliseconds: 200),
                            customReceiptData: ReceiptData(
                              title: 'Trip Receipt & Invoice',
                              serviceType: 'Book Driver',
                              bookingCode: 'OBD-555',
                              dateTime: DateTime(2026, 12, 31),
                              crewName: 'Ramesh Kumar',
                              locationSummary: 'MG Road -> Indiranagar',
                              serviceDetail: 'One Way (Experienced Driver)',
                              items: const [
                                ReceiptLineItem(
                                  label: 'Driver Trip Fare',
                                  amount: 549,
                                ),
                              ],
                              totalAmount: 549,
                              paymentStatus: 'PAID',
                              paymentMethod: 'Razorpay',
                            ),
                          ),
                        ),
                      );
                    },
                    child: const Text('Trip Complete'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Trip Complete'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
      expect(find.byIcon(Icons.home_rounded), findsNothing);
      expect(find.text('Book Driver'), findsOneWidget);
      expect(find.text('Ramesh Kumar'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Trip Complete'), findsOneWidget);
    },
  );

  testWidgets(
    'BookMechanicCompletedScreen hides payment/inline rating and opens reactive-star review popup on Go Home',
    (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: BookMechanicCompletedScreen(
              serviceTitle: 'Brake Pad Replacement',
              paymentMethod: 'Razorpay (Online)',
              totalPaid: 1950,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Service Completed!'), findsOneWidget);
      expect(find.text('View Invoice'), findsOneWidget);
      expect(find.text('Go Home'), findsOneWidget);
      expect(find.textContaining('Pay Now'), findsNothing);
      expect(find.text('Submit Rating'), findsNothing);
      expect(find.text('Book Again'), findsNothing);

      // Tap Go Home -> opens animated Review popup
      await tester.tap(find.text('Go Home'));
      await tester.pumpAndSettle();

      expect(find.text('Rate Your Service'), findsOneWidget);
      expect(find.text('Excellent Service!'), findsOneWidget);
      expect(find.text('Submit & Go Home'), findsOneWidget);
      expect(find.text('Skip & Go Home'), findsOneWidget);

      // Tap 2nd star -> mood updates reactively
      await tester.tap(find.byIcon(Icons.star_rounded).at(1));
      await tester.pumpAndSettle();

      expect(find.text('Fair Experience'), findsOneWidget);
    },
  );

  testWidgets(
    'BookDriverTripCompletedScreen hides payment/inline rating and opens reactive-star review popup on Go Home',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: BookDriverTripCompletedScreen(
              driverPreference: DriverPreferenceOption(
                id: 'standard',
                title: 'Sedan Driver',
                subtitle: 'Manual & Automatic',
                priceText: '₹851',
                icon: Icons.directions_car_rounded,
              ),
              pickupLocation: 'Tinsukia, Assam',
              dropoffLocation: 'Dibrugarh, Assam',
              tripType: 'One Way',
              driverName: 'Arenor',
              estimatedFare: 851,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Trip Completed!'), findsOneWidget);
      expect(find.text('View Invoice'), findsOneWidget);
      expect(find.text('Go Home'), findsOneWidget);
      expect(find.textContaining('Pay Fare Online'), findsNothing);
      expect(find.text('Submit Rating & Go Home'), findsNothing);
      expect(find.text('Skip & Back to Home'), findsNothing);

      // Tap Go Home -> opens animated Review popup
      await tester.tap(find.text('Go Home'));
      await tester.pumpAndSettle();

      expect(find.text('Rate Arenor'), findsOneWidget);
      expect(find.text('Excellent Ride!'), findsOneWidget);
      expect(find.text('Submit & Go Home'), findsOneWidget);
      expect(find.text('Skip & Go Home'), findsOneWidget);

      // Tap 2nd star -> mood updates reactively
      await tester.tap(find.byIcon(Icons.star_rounded).at(1));
      await tester.pumpAndSettle();

      expect(find.text('Fair Trip'), findsOneWidget);
    },
  );
}
