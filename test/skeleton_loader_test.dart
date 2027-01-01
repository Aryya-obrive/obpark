import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ob_park/Screens/profile/MyOrdersScreen.dart';
import 'package:ob_park/Screens/stores/CouponScreen.dart';
import 'package:ob_park/data/models/store_models.dart';
import 'package:ob_park/data/repositories/store_repository.dart';
import 'package:ob_park/providers/store_provider.dart';
import 'package:ob_park/widgets/obpark_loader.dart';

class _PendingStoreRepository implements StoreRepository {
  final Completer<List<StoreCouponDto>> couponsCompleter;
  final Completer<List<StoreOrderDto>> ordersCompleter;

  _PendingStoreRepository({
    required this.couponsCompleter,
    required this.ordersCompleter,
  });

  @override
  Future<List<StoreCouponDto>> getCoupons() => couponsCompleter.future;

  @override
  Future<List<StoreOrderDto>> getMyOrders() => ordersCompleter.future;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('Skeleton loading widgets', () {
    testWidgets('ObparkHomeDashboardSkeleton renders without overflow',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ObparkHomeDashboardSkeleton(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(ObparkHomeDashboardSkeleton), findsOneWidget);
      expect(find.byType(ObparkShimmerBox), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Store skeletons render cleanly without overflow',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: ObparkStoreFeaturedSkeleton(),
                ),
                ObparkStoreProductGridSkeleton(
                  itemCount: 4,
                  bottomClearance: 80,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(ObparkStoreFeaturedSkeleton), findsOneWidget);
      expect(find.byType(ObparkStoreProductGridSkeleton), findsOneWidget);
      expect(find.byType(ObparkShimmerBox), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ObparkCartSkeleton renders cleanly without overflow',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ObparkCartSkeleton(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(ObparkCartSkeleton), findsOneWidget);
      expect(find.byType(ObparkShimmerBox), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'ObparkCouponListSkeleton and ObparkOrderCardSkeleton render cleanly',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  ObparkCouponListSkeleton(count: 2),
                  SizedBox(height: 16),
                  ObparkOrderCardSkeleton(),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(ObparkCouponListSkeleton), findsOneWidget);
      expect(find.byType(ObparkOrderCardSkeleton), findsOneWidget);
      expect(find.byType(ObparkShimmerBox), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('CouponScreen shows ObparkCouponListSkeleton while loading',
        (tester) async {
      final couponsCompleter = Completer<List<StoreCouponDto>>();
      final ordersCompleter = Completer<List<StoreOrderDto>>();
      final repo = _PendingStoreRepository(
        couponsCompleter: couponsCompleter,
        ordersCompleter: ordersCompleter,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            storeRepositoryProvider.overrideWithValue(repo),
          ],
          child: const MaterialApp(
            home: CouponScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(ObparkCouponListSkeleton), findsOneWidget);
      expect(tester.takeException(), isNull);

      couponsCompleter.complete(const []);
      await tester.pumpAndSettle();
    });

    testWidgets('MyOrdersScreen shows ObparkOrderCardSkeleton while loading',
        (tester) async {
      final couponsCompleter = Completer<List<StoreCouponDto>>();
      final ordersCompleter = Completer<List<StoreOrderDto>>();
      final repo = _PendingStoreRepository(
        couponsCompleter: couponsCompleter,
        ordersCompleter: ordersCompleter,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            storeRepositoryProvider.overrideWithValue(repo),
          ],
          child: const MaterialApp(
            home: MyOrdersScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(ObparkOrderCardSkeleton), findsWidgets);
      expect(tester.takeException(), isNull);

      ordersCompleter.complete(const []);
      await tester.pumpAndSettle();
    });
  });
}
