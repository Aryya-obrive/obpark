import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/store_models.dart';
import '../data/repositories/store_repository.dart';
import '../data/repositories/store_repository_impl.dart';

final storeRepositoryProvider = Provider<StoreRepository>((ref) {
  return StoreRepositoryImpl();
});

final categoriesProvider = FutureProvider.autoDispose<List<StoreCategoryDto>>((ref) async {
  final repo = ref.watch(storeRepositoryProvider);
  return await repo.getCategories();
});

final featuredProductsProvider = FutureProvider.autoDispose<List<StoreProductDto>>((ref) async {
  final repo = ref.watch(storeRepositoryProvider);
  return await repo.getFeaturedProducts();
});

class ProductFilter {
  final String? category;
  final String? categorySlug;
  final String? search;
  final int? limit;
  final int? offset;

  const ProductFilter({
    this.category,
    this.categorySlug,
    this.search,
    this.limit,
    this.offset,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductFilter &&
          runtimeType == other.runtimeType &&
          category == other.category &&
          categorySlug == other.categorySlug &&
          search == other.search &&
          limit == other.limit &&
          offset == other.offset;

  @override
  int get hashCode =>
      category.hashCode ^
      categorySlug.hashCode ^
      search.hashCode ^
      limit.hashCode ^
      offset.hashCode;
}

final productsProvider = FutureProvider.autoDispose.family<List<StoreProductDto>, ProductFilter>((ref, filter) async {
  final repo = ref.watch(storeRepositoryProvider);
  return await repo.getProducts(
    category: filter.category,
    categorySlug: filter.categorySlug,
    search: filter.search,
    limit: filter.limit,
    offset: filter.offset,
  );
});

final billingAddressesProvider = AsyncNotifierProvider<BillingAddressesNotifier, List<BillingAddressDto>>(() {
  return BillingAddressesNotifier();
});

class BillingAddressesNotifier extends AsyncNotifier<List<BillingAddressDto>> {
  @override
  Future<List<BillingAddressDto>> build() async {
    final repo = ref.watch(storeRepositoryProvider);
    return await repo.getBillingAddresses();
  }

  Future<BillingAddressDto?> addAddress(CreateBillingDetailsDto dto) async {
    final repo = ref.read(storeRepositoryProvider);
    final newAddress = await repo.createBillingAddress(dto);
    if (newAddress != null) {
      state = AsyncData([...state.value ?? [], newAddress]);
    }
    return newAddress;
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(storeRepositoryProvider);
      return await repo.getBillingAddresses();
    });
  }

  Future<bool> deleteAddress(String id) async {
    final repo = ref.read(storeRepositoryProvider);
    final success = await repo.deleteBillingAddress(id);
    if (success) {
      state = AsyncData(
        (state.value ?? []).where((addr) => addr.id != id).toList(),
      );
    }
    return success;
  }
}
