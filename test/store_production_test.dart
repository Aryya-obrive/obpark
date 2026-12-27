import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ob_park/data/models/store_models.dart';
import 'package:ob_park/data/repositories/store_repository_impl.dart';
import 'package:ob_park/data/services/api_client.dart';
import 'package:ob_park/providers/cart_provider.dart';
import 'package:ob_park/providers/wishlist_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StubApiClient extends ApiClient {
  _StubApiClient(http.Client client) : super(client: client);

  @override
  Future<String?> getAccessToken() async => 'test-token';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('StoreCategoryDto B2B filtering', () {
    test('marks B2B, Smart Parking, and Auto Security as B2B categories', () {
      expect(
        StoreCategoryDto(id: '1', name: 'FOR B2B ONLY', slug: 'for-b2b-only')
            .isB2bCategory,
        isTrue,
      );
      expect(
        StoreCategoryDto(id: '2', name: 'Smart Parking', slug: 'smart-parking')
            .isB2bCategory,
        isTrue,
      );
      expect(
        StoreCategoryDto(id: '3', name: 'Auto Security', slug: 'auto-security')
            .isB2bCategory,
        isTrue,
      );
      expect(
        StoreCategoryDto(id: '4', name: 'Car Care', slug: 'car-care')
            .isB2bCategory,
        isFalse,
      );
    });
  });

  group('StoreProductDto dynamic editions & round-trip', () {
    test('omits editions when backend does not send any', () {
      final prod = StoreProductDto.fromJson({
        'id': 10,
        'productId': 'prod_10',
        'productName': 'Dashboard Cleaner',
        'productCost': 399,
        'category': {'id': 'cat_1', 'name': 'Car Care', 'slug': 'car-care'},
      });

      expect(prod.editions, isEmpty);
      expect(prod.categoryId, 'cat_1');
      expect(prod.categorySlug, 'car-care');
      expect(prod.categoryName, 'Car Care');
    });

    test('parses backend editions and serializes round-trip cleanly', () {
      final prod = StoreProductDto.fromJson({
        'id': 11,
        'productId': 'prod_11',
        'productName': 'Dash Cam',
        'productCost': 1999,
        'editions': [
          {'id': 'ed_std', 'name': 'Standard', 'price': 1999},
          {'id': 'ed_pro', 'name': 'Pro Edition', 'price': 2899},
        ],
      });

      expect(prod.editions.length, 2);
      expect(prod.editions.first.name, 'Standard');
      expect(prod.editions.last.price, 2899.0);

      final cartItem = CartItem.fromProduct(
        prod,
        edition: prod.editions.last,
      );
      expect(cartItem.currentPrice, 2899.0);
      expect(cartItem.size, 'Pro Edition');

      final roundTrip = StoreProductDto.fromJson(prod.toJson());
      expect(roundTrip.editions.length, 2);
      expect(roundTrip.editions.last.name, 'Pro Edition');
    });
  });

  group('WishlistNotifier persistence', () {
    test('toggles and removes products cleanly', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final prod = StoreProductDto(
        id: 21,
        productId: 'prod_21',
        productHeading: 'Microfiber Towel',
        productName: 'Microfiber Towel',
        productCost: 249,
      );

      final notifier = container.read(wishlistProvider.notifier);
      final added = await notifier.toggle(prod);
      expect(added, isTrue);
      expect(container.read(wishlistProvider).length, 1);

      final removed = await notifier.toggle(prod);
      expect(removed, isFalse);
      expect(container.read(wishlistProvider), isEmpty);
    });
  });

  group('PaymentOrderResponseDto & StoreRepositoryImpl.createPaymentOrder', () {
    test('parses nested data and gatewayPayload envelopes for keyId & orderId', () {
      final wrapped = PaymentOrderResponseDto.fromJson({
        'success': true,
        'data': {
          'razorpayOrderId': 'order_TEST999',
          'razorpayKeyId': 'rzp_live_nested',
          'amountInPaise': 161700,
          'currency': 'INR',
        },
      });
      expect(wrapped.orderId, 'order_TEST999');
      expect(wrapped.keyId, 'rzp_live_nested');
      expect(wrapped.amount, 161700.0);

      final gatewayWrapped = PaymentOrderResponseDto.fromJson({
        'orderId': 'internal_1',
        'gatewayPayload': {
          'order_id': 'order_GW123',
          'key_id': 'rzp_test_gw',
          'amount': 50000,
        },
      });
      expect(gatewayWrapped.orderId, 'order_GW123');
      expect(gatewayWrapped.keyId, 'rzp_test_gw');
    });

    test('createPaymentOrder surfaces backend HTTP error instead of returning null', () async {
      final client = MockClient((req) async {
        expect(req.url.path, '/payment/create');
        return http.Response(
          jsonEncode({'message': 'Invalid productId for store order'}),
          400,
        );
      });
      final repo = StoreRepositoryImpl(apiClient: _StubApiClient(client));
      await expectLater(
        repo.createPaymentOrder(
          CreatePaymentOrderDto(
            items: [
              {'productId': 'p1', 'quantity': 1},
            ],
            expectedAmount: 1617,
          ),
        ),
        throwsA(
          predicate((e) => e.toString().contains('Invalid productId for store order')),
        ),
      );
    });

    test('getBillingAddresses and createBillingAddress support wrapped data payloads and surface errors', () async {
      final client = MockClient((req) async {
        if (req.url.path == '/billing' && req.method == 'GET') {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': [
                {
                  'id': 'bill_1',
                  'firstName': 'Aryya',
                  'lastName': 'Paul',
                  'phoneNumber': '+919876543210',
                  'email': 'a@obpark.in',
                  'addressLine1': '12 MG Road',
                  'city': 'Bengaluru',
                  'state': 'Karnataka',
                  'zipCode': '560001',
                  'isDefault': true,
                },
              ],
            }),
            200,
          );
        }
        if (req.url.path == '/billing' && req.method == 'POST') {
          final body = jsonDecode(req.body) as Map<String, dynamic>;
          if ((body['zipCode']?.toString() ?? '').isEmpty) {
            return http.Response(jsonEncode({'message': 'zipCode required'}), 400);
          }
          return http.Response(
            jsonEncode({
              'data': {
                'id': 'bill_2',
                ...body,
              },
            }),
            201,
          );
        }
        return http.Response('{}', 404);
      });

      final repo = StoreRepositoryImpl(apiClient: _StubApiClient(client));
      final list = await repo.getBillingAddresses();
      expect(list.length, 1);
      expect(list.first.city, 'Bengaluru');

      final created = await repo.createBillingAddress(
        CreateBillingDetailsDto(
          firstName: 'Aryya',
          lastName: 'Paul',
          phoneNumber: '+919876543210',
          email: 'a@obpark.in',
          addressLine1: '12 MG Road',
          city: 'Bengaluru',
          state: 'Karnataka',
          zipCode: '560001',
        ),
      );
      expect(created?.id, 'bill_2');
      expect(created?.zipCode, '560001');
    });
  });
}
