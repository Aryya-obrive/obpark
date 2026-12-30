import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ob_park/Screens/stores/StoreScreen.dart';
import 'package:ob_park/Screens/stores/store_taxonomy.dart';
import 'package:ob_park/data/models/store_models.dart';
import 'package:ob_park/data/repositories/store_repository_impl.dart';
import 'package:ob_park/data/services/api_client.dart';
import 'package:ob_park/providers/cart_provider.dart';
import 'package:ob_park/providers/store_provider.dart';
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
    test('marks B2B and Smart Parking as B2B categories while keeping Auto Security consumer', () {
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
        isFalse,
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

    test('verifyPayment throws on non-2xx or verified:false and succeeds on 200', () async {
      var mode = 'fail_http';
      final client = MockClient((req) async {
        expect(req.url.path, '/payment/verify');
        if (mode == 'fail_http') {
          return http.Response(jsonEncode({'message': 'Invalid signature'}), 400);
        }
        if (mode == 'fail_flag') {
          return http.Response(jsonEncode({'verified': false, 'message': 'Signature mismatch'}), 200);
        }
        if (mode == 'ok_empty') {
          return http.Response('', 200);
        }
        return http.Response(jsonEncode({'verified': true}), 200);
      });
      final repo = StoreRepositoryImpl(apiClient: _StubApiClient(client));
      final dto = VerifyPaymentDto(
        razorpayOrderId: 'order_123',
        razorpayPaymentId: 'pay_123',
        razorpaySignature: 'sig_123',
      );

      await expectLater(
        repo.verifyPayment(dto),
        throwsA(predicate((e) => e.toString().contains('Invalid signature'))),
      );

      mode = 'fail_flag';
      await expectLater(
        repo.verifyPayment(dto),
        throwsA(predicate((e) => e.toString().contains('Signature mismatch'))),
      );

      mode = 'ok_empty';
      final emptyRes = await repo.verifyPayment(dto);
      expect(emptyRes?['verified'], isTrue);

      mode = 'ok_json';
      final okRes = await repo.verifyPayment(dto);
      expect(okRes?['verified'], isTrue);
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

    test('resolveStoreImageUrl routes /Images to obpark.in and /uploads to api.obpark.in cleanly', () {
      expect(
        resolveStoreImageUrl('/Images/products/car-interior/detachi/1.webp'),
        'https://obpark.in/Images/products/car-interior/detachi/1.webp',
      );
      expect(
        resolveStoreImageUrl('/Images/home-products/groommm/1.webp'),
        'https://obpark.in/Images/home-products/groommm/1.webp',
      );
      expect(
        resolveStoreImageUrl('https://api.obpark.in/Images/products/detachi/1.webp'),
        'https://obpark.in/Images/products/detachi/1.webp',
      );
      expect(
        resolveStoreImageUrl('/uploads/products/sounce-hydrodock/p (1).jpg'),
        'https://api.obpark.in/uploads/products/sounce-hydrodock/p%20(1).jpg',
      );
      expect(
        resolveStoreImageUrl('https://api.obpark.in/uploads/products/sounce/p%20(1).jpg'),
        'https://api.obpark.in/uploads/products/sounce/p%20(1).jpg',
      );
    });

    test('CreatePaymentOrderDto includes shippingAddress for /payment/create', () {
      final dto = CreatePaymentOrderDto(
        items: const [
          {'productId': 'prod_1', 'quantity': 2},
        ],
        expectedAmount: 999,
        shippingAddress: const {
          'firstName': 'ABX',
          'lastName': 'Lab',
          'email': 'test@obpark.in',
          'phone': '9864567599',
          'address': 'Main Rd',
          'city': 'Dibrugarh',
          'state': 'Assam',
          'country': 'IN',
          'postalCode': '786001',
        },
      );
      final json = dto.toJson();
      expect(json['shippingAddress']?['postalCode'], '786001');
      expect(json['shippingAddress']?['city'], 'Dibrugarh');
    });
  });

  group('Store category hierarchy & sub-list filtering', () {
    test('storeConsumerMenuSections matches all 9 categories and sub-lists', () {
      expect(storeConsumerMenuSections.length, 10);
      expect(storeConsumerMenuSections.first.label, 'LATEST PRODUCTS');
      expect(storeConsumerMenuSections.first.isExpandable, isFalse);

      final countsByLabel = {
        for (final s in storeConsumerMenuSections.skip(1)) s.label: s.children.length,
      };
      expect(countsByLabel, {
        'CAR GEAR': 9,
        'CAR CARE': 11,
        'AUTO TECH': 11,
        'ROAD SAFETY': 11,
        'EV STORE': 10,
        'PARTS & TYRES': 13,
        'TRAVEL GEAR': 11,
        'BIKE GEAR': 9,
        'AUTO SECURITY': 12,
      });
    });

    test('matchesStoreCategoryAndType filters by backend category slug, productIds, keywords, and subCategorySlug', () {
      final dashboardToy = StoreProductDto.fromJson({
        'id': 1,
        'productId': 'detachi-sleeping-tj-car-dashboard-figurine',
        'productName': 'DETACHI Cute Sleeping T&J Car Dashboard Figurine',
        'productCost': 258,
        'category': {'id': 'c1', 'name': 'Car Accessories', 'slug': 'car-accessories'},
      });
      final trunkOrg = StoreProductDto.fromJson({
        'id': 2,
        'productId': 'wapaw-collapsible-multi-compartment-trunk-organizer',
        'productName': 'WapaW Collapsible Multi-Compartment Trunk Organizer',
        'productCost': 899,
        'category': {'id': 'c1', 'name': 'Car Accessories', 'slug': 'car-accessories'},
      });
      final shampoo = StoreProductDto.fromJson({
        'id': 3,
        'productId': 'shinexpro-foam-wash-shampoo-concentrate',
        'productName': 'ShineXPro Foam Wash Shampoo Concentrate',
        'productCost': 499,
        'category': {'id': 'c2', 'name': 'Car Care Detailing', 'slug': 'car-care-detailing'},
      });
      final helmet = StoreProductDto.fromJson({
        'id': 4,
        'productId': 'vega-motorcycle-helmet',
        'productName': 'Vega Motorcycle Helmet',
        'productCost': 1499,
        'category': {'id': 'c8', 'name': 'Bike Shop', 'slug': 'bike-shop'},
      });
      final babySeat = StoreProductDto.fromJson({
        'id': 5,
        'productId': 'luvlap-galaxy-convertible-car-seat',
        'productName': 'LuvLap Galaxy Convertible Car Seat',
        'productCost': 5999,
        'category': {
          'id': 'c7',
          'name': 'Family & Pet Care Products',
          'slug': 'family-and-pet-care-products',
        },
      });
      final travelPillow = StoreProductDto.fromJson({
        'id': 6,
        'productId': 'ptron-ergova-travel-pillow',
        'productName': 'pTron Ergova Travel Pillow',
        'productCost': 699,
        'category': {
          'id': 'c6',
          'name': 'Travel & Road Safety',
          'slug': 'travel-and-road-safety',
        },
      });
      final cam360 = StoreProductDto.fromJson({
        'id': 7,
        'productId': 'custom-vision-pod',
        'productName': 'OB Vision Surround Pod',
        'productCost': 4999,
        'subCategorySlug': '360-cameras',
        'category': {
          'id': 'c3',
          'name': 'Electronics & Smart Gadgets',
          'slug': 'electronics-and-smart-gadgets',
        },
      });

      // Top-level "ALL CAR ACCESSORIES" matches both car-accessories items
      expect(
        matchesStoreCategoryAndType(
          dashboardToy,
          categorySlugs: ['car-accessories'],
        ),
        isTrue,
      );
      expect(
        matchesStoreCategoryAndType(
          trunkOrg,
          categorySlugs: ['car-accessories'],
        ),
        isTrue,
      );

      // Sub-list: "INTERIOR ACCESSORIES" includes dashboardToy via productId, excludes trunkOrg
      expect(
        matchesStoreCategoryAndType(
          dashboardToy,
          categorySlugs: ['car-accessories'],
          typeSlug: 'interior-accessories',
        ),
        isTrue,
      );
      expect(
        matchesStoreCategoryAndType(
          trunkOrg,
          categorySlugs: ['car-accessories'],
          typeSlug: 'interior-accessories',
        ),
        isFalse,
      );

      // Sub-list: "CAR SHAMPOO & FOAM WASH" keyword match inside car-care-detailing
      expect(
        matchesStoreCategoryAndType(
          shampoo,
          categorySlugs: ['car-care-detailing'],
          typeSlug: 'car-shampoo-foam-wash',
        ),
        isTrue,
      );

      // Sub-list: "HELMETS" inside bike-shop excludes car items
      expect(
        matchesStoreCategoryAndType(
          helmet,
          categorySlugs: ['bike-shop'],
          typeSlug: 'helmets',
        ),
        isTrue,
      );
      expect(
        matchesStoreCategoryAndType(
          dashboardToy,
          categorySlugs: ['bike-shop'],
          typeSlug: 'helmets',
        ),
        isFalse,
      );

      // "ALL TRAVEL, FAMILY & PET ESSENTIALS" covers both travel & family/pet slugs
      expect(
        matchesStoreCategoryAndType(
          babySeat,
          categorySlugs: [
            'travel-and-road-safety',
            'family-and-pet-care-products',
          ],
        ),
        isTrue,
      );
      expect(
        matchesStoreCategoryAndType(
          travelPillow,
          categorySlugs: [
            'travel-and-road-safety',
            'family-and-pet-care-products',
          ],
        ),
        isTrue,
      );
      expect(
        matchesStoreCategoryAndType(
          babySeat,
          categorySlugs: ['family-and-pet-care-products'],
          typeSlug: 'baby-car-seats',
        ),
        isTrue,
      );

      // Explicit backend subCategorySlug support
      expect(
        matchesStoreCategoryAndType(
          cam360,
          categorySlugs: ['electronics-and-smart-gadgets'],
          typeSlug: '360-cameras',
        ),
        isTrue,
      );

      // AUTO SECURITY sub-categories across backend categories
      final gpsSecurity = StoreProductDto.fromJson({
        'id': 8,
        'productId': 'ajjas-4g-lite-gps-device',
        'productName': 'Ajjas 4G Lite GPS / Remote Engine Device',
        'productCost': 2499,
        'category': {
          'id': 'c3',
          'name': 'Electronics & Smart Gadgets',
          'slug': 'electronics-and-smart-gadgets',
        },
      });
      final ppfFilm = StoreProductDto.fromJson({
        'id': 9,
        'productId': 'ob-ppf-shield',
        'productName': 'Gloss Paint Protection Film Roll',
        'productCost': 3999,
        'category': {
          'id': 'c2',
          'name': 'Car Care Detailing',
          'slug': 'car-care-detailing',
        },
      });
      expect(
        matchesStoreCategoryAndType(
          gpsSecurity,
          categorySlugs: ['auto-security', 'electronics-and-smart-gadgets'],
          typeSlug: 'gps-security-devices',
        ),
        isTrue,
      );
      expect(
        matchesStoreCategoryAndType(
          ppfFilm,
          categorySlugs: ['auto-security', 'car-care-detailing'],
          typeSlug: 'paint-protection-film-ppf',
        ),
        isTrue,
      );
      expect(
        matchesStoreCategoryAndType(
          gpsSecurity,
          categorySlugs: [
            'auto-security',
            'car-accessories',
            'electronics-and-smart-gadgets',
            'car-care-detailing',
          ],
          typeSlug: 'vehicle-security-protection',
        ),
        isTrue,
      );
    });

    test('StoreCategoryDto parses subCategories and StoreProductDto preserves subCategorySlug', () {
      final cat = StoreCategoryDto.fromJson({
        'id': 'cat_custom',
        'categoryName': 'Custom Gear',
        'slug': 'custom-gear',
        'subCategories': [
          {'id': 'sub_1', 'name': 'Sub One', 'slug': 'sub-one'},
        ],
      });
      expect(cat.name, 'Custom Gear');
      expect(cat.children.length, 1);
      expect(cat.children.first.slug, 'sub-one');
      expect(coveredBackendCategorySlugs.contains('guest-gifting'), isFalse);
      expect(coveredBackendCategorySlugs.contains('car-accessories'), isTrue);
    });

    testWidgets('MENU sheet expands CAR GEAR sub-list and filters products on sub-item tap', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            categoriesProvider.overrideWith((ref) async => [
              StoreCategoryDto(
                id: 'cat_car',
                name: 'Car Accessories',
                slug: 'car-accessories',
              ),
              StoreCategoryDto(
                id: 'cat_gift',
                name: 'Guest Gifting',
                slug: 'guest-gifting',
              ),
            ]),
            productsProvider.overrideWith((ref, filter) async => [
              StoreProductDto.fromJson({
                'id': 1,
                'productId': 'detachi-sleeping-tj-car-dashboard-figurine',
                'productName': 'DETACHI Dashboard Figurine',
                'productCost': 258,
                'category': {'id': 'cat_car', 'name': 'Car Accessories', 'slug': 'car-accessories'},
              }),
              StoreProductDto.fromJson({
                'id': 2,
                'productId': 'wapaw-collapsible-multi-compartment-trunk-organizer',
                'productName': 'WapaW Trunk Organizer',
                'productCost': 899,
                'category': {'id': 'cat_car', 'name': 'Car Accessories', 'slug': 'car-accessories'},
              }),
            ]),
          ],
          child: const MaterialApp(home: StoreScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('MENU'));
      await tester.pumpAndSettle();

      expect(find.text('CAR GEAR'), findsOneWidget);
      expect(find.text('AUTO SECURITY'), findsOneWidget);
      expect(find.text('GUEST GIFTING'), findsOneWidget);

      await tester.tap(find.text('CAR GEAR'));
      await tester.pumpAndSettle();

      expect(find.text('ALL CAR ACCESSORIES'), findsOneWidget);
      expect(find.text('INTERIOR ACCESSORIES'), findsOneWidget);

      await tester.tap(find.text('INTERIOR ACCESSORIES'));
      await tester.pumpAndSettle();

      expect(find.text('INTERIOR ACCESSORIES'), findsOneWidget);
      expect(find.text('1 products'), findsOneWidget);
    });
  });
}
