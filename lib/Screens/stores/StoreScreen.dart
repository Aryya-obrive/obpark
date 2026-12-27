import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/widgets/liquid_glass_bottom_sheet.dart';
import 'package:ob_park/widgets/obpark_loader.dart';
import 'package:ob_park/widgets/pressable.dart';
import '../../data/models/store_models.dart';
import '../../providers/cart_provider.dart';
import '../../providers/store_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../services/store_location_mismatch_service.dart';
import 'CartLocationMapScreen.dart';
import 'CartScreen.dart';
import 'ProductDetailScreen.dart';

class StoreScreen extends ConsumerStatefulWidget {
  final VoidCallback? onBackPressed;
  const StoreScreen({super.key, this.onBackPressed});

  @override
  ConsumerState<StoreScreen> createState() => StoreScreenState();
}

enum _StoreSortOption {
  featured('Featured'),
  priceLowHigh('Price: Low to High'),
  priceHighLow('Price: High to Low'),
  topRated('Top Rated');

  final String label;
  const _StoreSortOption(this.label);
}

class _StoreCategoryMenuItem {
  final String label;
  final String? slug;
  final bool expandable;

  const _StoreCategoryMenuItem({
    required this.label,
    this.slug,
    this.expandable = true,
  });
}

class StoreScreenState extends ConsumerState<StoreScreen> {
  String _searchQuery = '';
  String? _selectedCategoryId;
  String? _selectedCategorySlug;
  String? _selectedCategoryLabel;
  _StoreSortOption _sortOption = _StoreSortOption.featured;
  final TextEditingController _searchController = TextEditingController();

  static const int _pageSize = 6;
  int _visibleCount = _pageSize;
  List<StoreProductDto> _featuredCache = const [];
  String _featuredCatalogSignature = '';
  Timer? _flashTimer;
  Duration _flashRemaining = const Duration(hours: 5, minutes: 59, seconds: 59);

  static const List<_StoreCategoryMenuItem> _consumerCategories = [
    _StoreCategoryMenuItem(label: 'LATEST PRODUCTS', expandable: false),
    _StoreCategoryMenuItem(label: 'CAR GEAR', slug: 'car-gear'),
    _StoreCategoryMenuItem(label: 'CAR CARE', slug: 'car-care'),
    _StoreCategoryMenuItem(label: 'AUTO TECH', slug: 'auto-tech'),
    _StoreCategoryMenuItem(label: 'ROAD SAFETY', slug: 'road-safety'),
    _StoreCategoryMenuItem(label: 'EV STORE', slug: 'ev-store'),
    _StoreCategoryMenuItem(label: 'PARTS & TYRES', slug: 'parts-tyres'),
    _StoreCategoryMenuItem(label: 'TRAVEL GEAR', slug: 'travel-gear'),
    _StoreCategoryMenuItem(label: 'BIKE GEAR', slug: 'bike-gear'),
  ];

  bool get isFilterActive =>
      _selectedCategoryId != null ||
      _selectedCategorySlug != null ||
      _selectedCategoryLabel != null ||
      _searchQuery.isNotEmpty ||
      _sortOption != _StoreSortOption.featured;

  void clearFilters() {
    if (isFilterActive) {
      setState(() {
        _selectedCategoryId = null;
        _selectedCategorySlug = null;
        _selectedCategoryLabel = null;
        _searchQuery = '';
        _searchController.clear();
        _sortOption = _StoreSortOption.featured;
        _visibleCount = _pageSize;
      });
    }
  }

  void refreshStore() {
    setState(() {
      _visibleCount = _pageSize;
      _featuredCatalogSignature = '';
    });
    ref.invalidate(categoriesProvider);
    ref.invalidate(featuredProductsProvider);
    ref.invalidate(productsProvider(const ProductFilter(limit: 100)));
  }

  void _handleBackPress() {
    if (isFilterActive) {
      clearFilters();
    } else {
      widget.onBackPressed?.call();
    }
  }

  @override
  void initState() {
    super.initState();
    _flashTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_flashRemaining.inSeconds > 1) {
          _flashRemaining -= const Duration(seconds: 1);
        } else {
          _flashRemaining = const Duration(hours: 6);
        }
      });
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      refreshStore();
      StoreLocationMismatchService.checkLocationMismatch(context, ref);
    });
  }

  @override
  void dispose() {
    _flashTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  List<StoreProductDto> _resolveRandomFeatured(List<StoreProductDto> raw) {
    final consumerPool = raw.where((p) => !p.isB2b).toList();
    if (consumerPool.isEmpty) return const [];
    final sig = '${consumerPool.length}_${consumerPool.first.id}';
    if (_featuredCatalogSignature != sig || _featuredCache.isEmpty) {
      final shuffled = List<StoreProductDto>.from(consumerPool)..shuffle(Random());
      _featuredCache = shuffled.take(6).toList();
      _featuredCatalogSignature = sig;
    }
    return _featuredCache;
  }

  void _reshuffleFeatured(List<StoreProductDto> raw) {
    final consumerPool = raw.where((p) => !p.isB2b).toList();
    if (consumerPool.isEmpty) return;
    final shuffled = List<StoreProductDto>.from(consumerPool)..shuffle(Random());
    setState(() {
      _featuredCache = shuffled.take(6).toList();
    });
  }

  String _normalizeToken(String value) =>
      value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  bool _matchesSelectedCategory(StoreProductDto p) {
    if (_selectedCategoryLabel == null &&
        _selectedCategorySlug == null &&
        _selectedCategoryId == null) {
      return true;
    }

    if (_selectedCategoryId != null &&
        _selectedCategoryId!.isNotEmpty &&
        p.categoryId == _selectedCategoryId) {
      return true;
    }

    final pSlug = p.categorySlug != null ? _normalizeToken(p.categorySlug!) : '';
    final pName = p.categoryName != null ? _normalizeToken(p.categoryName!) : '';
    final selSlug =
        _selectedCategorySlug != null ? _normalizeToken(_selectedCategorySlug!) : '';
    final selLabel =
        _selectedCategoryLabel != null ? _normalizeToken(_selectedCategoryLabel!) : '';

    if (selSlug.isNotEmpty && (pSlug == selSlug || pName == selSlug)) {
      return true;
    }
    if (selLabel.isNotEmpty &&
        (pName == selLabel ||
            pSlug == selLabel ||
            (pName.isNotEmpty && (pName.contains(selLabel) || selLabel.contains(pName))))) {
      return true;
    }
    return false;
  }

  List<StoreProductDto> _applyLocalFilterAndSort(List<StoreProductDto> input) {
    // Always exclude B2B-only items from the consumer store feed, and apply
    // resilient category matching so newly created backend items display cleanly.
    var list = input
        .where((p) => !p.isB2b)
        .where(_matchesSelectedCategory)
        .toList();

    final q = _searchQuery.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((p) {
        final name = p.productName.toLowerCase();
        final heading = p.productHeading.toLowerCase();
        final cat = (p.categoryName ?? '').toLowerCase();
        return name.contains(q) || heading.contains(q) || cat.contains(q);
      }).toList();
    }

    switch (_sortOption) {
      case _StoreSortOption.featured:
        // Keep newest backend items surfaced first when createdAt is available.
        list.sort((a, b) {
          if (a.createdAt != null && b.createdAt != null) {
            return b.createdAt!.compareTo(a.createdAt!);
          }
          if (b.createdAt != null) return 1;
          if (a.createdAt != null) return -1;
          return 0;
        });
        break;
      case _StoreSortOption.priceLowHigh:
        list.sort((a, b) => a.productCost.compareTo(b.productCost));
        break;
      case _StoreSortOption.priceHighLow:
        list.sort((a, b) => b.productCost.compareTo(a.productCost));
        break;
      case _StoreSortOption.topRated:
        list.sort((a, b) => b.productRating.compareTo(a.productRating));
        break;
    }
    return list;
  }

  StoreCategoryDto? _matchBackendCategory(
    String targetLabel,
    String? fallbackSlug,
    List<StoreCategoryDto> backendCategories,
  ) {
    final normTarget = _normalizeToken(targetLabel);
    final normFallback =
        fallbackSlug != null ? _normalizeToken(fallbackSlug) : '';
    for (final cat in backendCategories) {
      if (cat.isB2bCategory) continue;
      final cName = _normalizeToken(cat.name);
      final cSlug = _normalizeToken(cat.slug);
      if (cName == normTarget ||
          cSlug == normTarget ||
          (normFallback.isNotEmpty && cSlug == normFallback) ||
          (cName.isNotEmpty &&
              (cName.contains(normTarget) || normTarget.contains(cName)))) {
        return cat;
      }
    }
    return null;
  }

  void _openCategoriesSheet(List<StoreCategoryDto> backendCategories) {
    final consumerBackendCats =
        backendCategories.where((c) => !c.isB2bCategory).toList();

    showLiquidGlassBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'CATEGORIES',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(sheetCtx),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.brandContrast,
                      size: 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              ..._consumerCategories.map((item) {
                final bool isSelected = item.slug == null
                    ? _selectedCategorySlug == null &&
                        _selectedCategoryLabel == null
                    : _selectedCategoryLabel == item.label;
                return InkWell(
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    if (item.slug == null) {
                      clearFilters();
                      return;
                    }
                    final matchedCat = _matchBackendCategory(
                      item.label,
                      item.slug,
                      consumerBackendCats,
                    );
                    setState(() {
                      _selectedCategoryId = matchedCat?.id;
                      _selectedCategorySlug = matchedCat?.slug ?? item.slug;
                      _selectedCategoryLabel = item.label;
                    });
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 4,
                    ),
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: AppColors.frostedDivider,
                          width: 0.8,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.label,
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 14,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              letterSpacing: 0.3,
                              color: isSelected
                                  ? AppColors.brandContrast
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (isSelected)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: AppColors.brandPrimary,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        if (item.expandable)
                          Icon(
                            isSelected ? Icons.remove : Icons.add,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                      ],
                    ),
                  ),
                );
              }),
              // Any new consumer categories added from backend automatically show up here
              ...consumerBackendCats
                  .where((c) => !_consumerCategories.any((m) =>
                      _normalizeToken(m.label) == _normalizeToken(c.name) ||
                      (m.slug != null &&
                          _normalizeToken(m.slug!) == _normalizeToken(c.slug))))
                  .map((cat) {
                final isSelected = _selectedCategorySlug == cat.slug ||
                    _selectedCategoryId == cat.id;
                return InkWell(
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    setState(() {
                      _selectedCategoryId = cat.id;
                      _selectedCategorySlug = cat.slug;
                      _selectedCategoryLabel = cat.name.toUpperCase();
                    });
                  },
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: AppColors.frostedDivider,
                          width: 0.8,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            cat.name.toUpperCase(),
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 14,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected
                                  ? AppColors.brandContrast
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Icon(
                          isSelected ? Icons.remove : Icons.add,
                          size: 18,
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _openWishlistSheet() {
    showLiquidGlassBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) {
        return Consumer(
          builder: (context, ref, _) {
            final liked = ref.watch(wishlistProvider);
            final wishlistNotifier = ref.read(wishlistProvider.notifier);
            final cartNotifier = ref.read(cartProvider.notifier);

            return Padding(
              padding: const EdgeInsets.fromLTRB(18, 6, 18, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.favorite_rounded,
                            color: AppColors.error,
                            size: 19,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'MY WISHLIST (${liked.length})',
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(sheetCtx),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.brandContrast,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 1, color: AppColors.frostedDivider),
                  if (liked.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 36),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.favorite_border_rounded,
                              size: 40,
                              color: AppColors.textSecondary,
                            ),
                            SizedBox(height: 10),
                            Text(
                              'No liked products yet',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Tap the heart on any item to save it here.',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else ...[
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.45,
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        itemCount: liked.length,
                        separatorBuilder: (_, __) => const Divider(
                          height: 16,
                          color: AppColors.frostedDivider,
                        ),
                        itemBuilder: (_, index) {
                          final prod = liked[index];
                          final pKey = WishlistNotifier.resolveKey(prod);
                          return Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  Navigator.pop(sheetCtx);
                                  Navigator.push(
                                    this.context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          ProductDetailScreen(product: prod),
                                    ),
                                  );
                                },
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    width: 56,
                                    height: 56,
                                    color: Colors.white,
                                    child: prod.fullImageUrl.isNotEmpty
                                        ? Image.network(
                                            prod.fullImageUrl,
                                            fit: BoxFit.contain,
                                            errorBuilder: (_, __, ___) =>
                                                const Icon(
                                              Icons.directions_car_outlined,
                                              color: AppColors.textSecondary,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.directions_car_outlined,
                                            color: AppColors.textSecondary,
                                          ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      prod.productName.toUpperCase(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '₹${prod.productCost.toStringAsFixed(0)}',
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Pressable(
                                onTap: () {
                                  cartNotifier.addProduct(prod);
                                  ScaffoldMessenger.of(this.context)
                                    ..clearSnackBars()
                                    ..showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Added ${prod.productName} to cart',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        duration: const Duration(seconds: 2),
                                        action: SnackBarAction(
                                          label: 'VIEW CART',
                                          textColor: AppColors.brandPrimary,
                                          onPressed: () {
                                            Navigator.pop(sheetCtx);
                                            Navigator.push(
                                              this.context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    const CartScreen(),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.brandContrast,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Text(
                                    'Add to Cart',
                                    style: TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              IconButton(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 30,
                                  minHeight: 30,
                                ),
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                  color: AppColors.textSecondary,
                                ),
                                onPressed: () => wishlistNotifier.remove(pKey),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    Pressable(
                      onTap: () async {
                        final count = liked.length;
                        await cartNotifier.addProducts(liked);
                        if (!sheetCtx.mounted) return;
                        Navigator.pop(sheetCtx);
                        if (!mounted) return;
                        ScaffoldMessenger.of(this.context)
                          ..clearSnackBars()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                'Added all $count wishlist items to cart',
                              ),
                              action: SnackBarAction(
                                label: 'VIEW CART',
                                textColor: AppColors.brandPrimary,
                                onPressed: () {
                                  Navigator.push(
                                    this.context,
                                    MaterialPageRoute(
                                      builder: (_) => const CartScreen(),
                                    ),
                                  );
                                },
                              ),
                            ),
                          );
                      },
                      child: Container(
                        width: double.infinity,
                        height: 48,
                        decoration: AppColors.skeuomorphicCtaDecoration(
                          borderRadius: 10,
                        ),
                        child: Center(
                          child: Text(
                            'Add Entire Wishlist to Cart (${liked.length})',
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.brandContrast,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartState = ref.watch(cartProvider);
    final wishlist = ref.watch(wishlistProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final backendCategories =
        categoriesAsync.value ?? const <StoreCategoryDto>[];

    // Fetch live store catalog from backend so newly added items appear immediately
    final productsAsync =
        ref.watch(productsProvider(const ProductFilter(limit: 100)));

    final bottomClearance = MediaQuery.viewPaddingOf(context).bottom + 104;

    return PopScope(
      canPop: !isFilterActive,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && isFilterActive) {
          clearFilters();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: AppColors.brandContrast,
            onRefresh: () async {
              refreshStore();
              await Future<void>.delayed(const Duration(milliseconds: 350));
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: _buildTopHeader(
                    cartState,
                    wishlist.length,
                    backendCategories,
                  ),
                ),
                SliverToBoxAdapter(
                  child: productsAsync.when(
                    data: (raw) {
                      final items = _applyLocalFilterAndSort(raw);
                      final featured = !isFilterActive
                          ? _resolveRandomFeatured(raw)
                          : const <StoreProductDto>[];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (!isFilterActive && featured.isNotEmpty) ...[
                            _buildFeaturedSection(
                              featured,
                              wishlist,
                              onShuffle: () => _reshuffleFeatured(raw),
                            ),
                            _buildFlashSaleBanner(),
                          ],
                          _buildSectionHeaderAndFilterBar(items.length),
                        ],
                      );
                    },
                    loading: () => _buildSectionHeaderAndFilterBar(null),
                    error: (_, __) => _buildSectionHeaderAndFilterBar(0),
                  ),
                ),
                productsAsync.when(
                  data: (raw) {
                    final products = _applyLocalFilterAndSort(raw);
                    if (products.isEmpty) {
                      return SliverToBoxAdapter(
                        child: Padding(
                          padding:
                              EdgeInsets.fromLTRB(20, 40, 20, bottomClearance),
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration:
                                AppColors.claymorphicDecoration(borderRadius: 14),
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.inventory_2_outlined,
                                  size: 40,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'No products found',
                                  style: TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Try another category or clear your search filter.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 12.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                if (isFilterActive) ...[
                                  const SizedBox(height: 16),
                                  Pressable(
                                    onTap: clearFilters,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 18,
                                        vertical: 10,
                                      ),
                                      decoration:
                                          AppColors.skeuomorphicCtaDecoration(
                                        borderRadius: 10,
                                      ),
                                      child: const Text(
                                        'Show Latest Products',
                                        style: TextStyle(
                                          fontFamily: 'HelveticaNeue',
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.brandContrast,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    }

                    final visibleCount = _visibleCount.clamp(0, products.length);
                    final displayed = products.take(visibleCount).toList();
                    final remaining = products.length - visibleCount;

                    return SliverMainAxisGroup(
                      slivers: [
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(
                            16,
                            12,
                            16,
                            remaining > 0 ? 18 : bottomClearance,
                          ),
                          sliver: SliverGrid(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 18,
                              childAspectRatio: 0.76,
                            ),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) => _buildProductCard(
                                displayed[index],
                                wishlist,
                              ),
                              childCount: displayed.length,
                            ),
                          ),
                        ),
                        if (remaining > 0)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(
                                  16, 4, 16, bottomClearance),
                              child: Column(
                                children: [
                                  Text(
                                    'Showing ${displayed.length} of ${products.length} products',
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Pressable(
                                    onTap: () {
                                      setState(() {
                                        _visibleCount = (_visibleCount +
                                                _pageSize)
                                            .clamp(0, products.length);
                                      });
                                    },
                                    child: Container(
                                      width: double.infinity,
                                      height: 48,
                                      decoration: AppColors.neumorphicDecoration(
                                          borderRadius: 10),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'Load More (${remaining > _pageSize ? _pageSize : remaining} more)',
                                            style: const TextStyle(
                                              fontFamily: 'HelveticaNeue',
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.brandContrast,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          const Icon(
                                            Icons.expand_more_rounded,
                                            size: 20,
                                            color: AppColors.brandContrast,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                  loading: () => SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16, 48, 16, bottomClearance),
                      child: const Center(
                        child: ObparkLoader(
                          size: 64,
                          message: 'Loading OBPARK Store...',
                        ),
                      ),
                    ),
                  ),
                  error: (err, _) => SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20, 40, 20, bottomClearance),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: AppColors.frostedDecoration(borderRadius: 12),
                        child: Column(
                          children: [
                            const Text(
                              'Could not load store products',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: refreshStore,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopHeader(
    CartState cartState,
    int wishlistCount,
    List<StoreCategoryDto> backendCategories,
  ) {
    String addressLabel = 'Select Location...';
    if (cartState.selectedAddress != null) {
      addressLabel = cartState.selectedAddress!['label'] ??
          cartState.selectedAddress!['address'] ??
          cartState.selectedAddress!['city'] ??
          'Selected Location';
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Row(
        children: [
          if (isFilterActive)
            CustomBackButton(onPressed: _handleBackPress)
          else
            Pressable(
              onTap: () => _openCategoriesSheet(backendCategories),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: AppColors.neumorphicDecoration(borderRadius: 10),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.menu_rounded,
                      size: 16,
                      color: AppColors.brandContrast,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'MENU',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: AppColors.brandContrast,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(width: 10),
          // Location selector button (replaces app logo in header)
          Expanded(
            child: Pressable(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CartLocationMapScreen(),
                  ),
                );
              },
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: AppColors.neumorphicDecoration(borderRadius: 10),
                child: Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 15,
                      color: AppColors.brandContrast,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        addressLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 17,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Wishlist Menu Button
          Pressable(
            onTap: _openWishlistSheet,
            child: Container(
              width: 38,
              height: 36,
              decoration: AppColors.neumorphicDecoration(borderRadius: 10),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Icon(
                    wishlistCount > 0
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 18,
                    color: wishlistCount > 0
                        ? AppColors.error
                        : AppColors.brandContrast,
                  ),
                  if (wishlistCount > 0)
                    Positioned(
                      top: -4,
                      right: -4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.brandPrimary,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.white, width: 1),
                        ),
                        child: Text(
                          '$wishlistCount',
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brandContrast,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Cart / Bag Button
          Pressable(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CartScreen()),
              );
            },
            child: Container(
              width: 38,
              height: 36,
              decoration: AppColors.neumorphicDecoration(borderRadius: 10),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  const Icon(
                    Icons.shopping_bag_outlined,
                    size: 18,
                    color: AppColors.brandContrast,
                  ),
                  Positioned(
                    top: -4,
                    right: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.brandPrimary,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white, width: 1),
                      ),
                      child: Text(
                        '${cartState.itemCount}',
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.brandContrast,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedSection(
    List<StoreProductDto> featured,
    List<StoreProductDto> wishlist, {
    required VoidCallback onShuffle,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 12, 0, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Text(
                  'FEATURED',
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.secondarySurface,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'RANDOM PICKS',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.brandContrast,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
                const Spacer(),
                Pressable(
                  onTap: onShuffle,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: AppColors.tactileTileDecoration(borderRadius: 8),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.shuffle_rounded,
                          size: 13,
                          color: AppColors.brandContrast,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Shuffle',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brandContrast,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 204,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              scrollDirection: Axis.horizontal,
              itemCount: featured.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, index) => SizedBox(
                width: 152,
                child: _buildProductCard(featured[index], wishlist),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlashSaleBanner() {
    final hours = _flashRemaining.inHours.toString().padLeft(2, '0');
    final mins = (_flashRemaining.inMinutes % 60).toString().padLeft(2, '0');
    final secs = (_flashRemaining.inSeconds % 60).toString().padLeft(2, '0');

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.darkBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.brandPrimary.withValues(alpha: 0.45),
            width: 1.1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.darkBackground.withValues(alpha: 0.16),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: AppColors.brandPrimary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.bolt_rounded,
                color: AppColors.brandContrast,
                size: 26,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'FLASH SALE • LIMITED HOURS',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                      color: AppColors.brandPrimary,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Special Discounts on Auto Gear',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Row(
              children: [
                _countdownPill('${hours}h'),
                const SizedBox(width: 4),
                _countdownPill('${mins}m'),
                const SizedBox(width: 4),
                _countdownPill('${secs}s'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _countdownPill(String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: AppColors.brandPrimary.withValues(alpha: 0.5),
          width: 0.8,
        ),
      ),
      child: Text(
        value,
        style: const TextStyle(
          fontFamily: 'HelveticaNeue',
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: AppColors.brandPrimary,
        ),
      ),
    );
  }

  Widget _buildSectionHeaderAndFilterBar(int? count) {
    final String heading = _selectedCategoryLabel ?? 'ALL PRODUCTS';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  heading,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (isFilterActive)
                GestureDetector(
                  onTap: clearFilters,
                  child: const Text(
                    'Reset',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.brandContrast,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            count == null ? 'Loading products...' : '$count products',
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Container(
                  height: 42,
                  decoration: AppColors.neumorphicDecoration(borderRadius: 10),
                  child: Row(
                    children: [
                      const SizedBox(width: 10),
                      const Icon(
                        Icons.search_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: (v) => setState(() {
                            _searchQuery = v;
                            _visibleCount = _pageSize;
                          }),
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 13,
                            color: AppColors.textPrimary,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Search',
                            hintStyle: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            isCollapsed: true,
                          ),
                        ),
                      ),
                      if (_searchQuery.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: Container(
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: AppColors.neumorphicDecoration(borderRadius: 10),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<_StoreSortOption>(
                      value: _sortOption,
                      isExpanded: true,
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 18,
                        color: AppColors.textPrimary,
                      ),
                      style: const TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                      items: _StoreSortOption.values
                          .map(
                            (opt) => DropdownMenuItem(
                              value: opt,
                              child: Text(
                                opt.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (opt) {
                        if (opt != null) {
                          setState(() => _sortOption = opt);
                        }
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.frostedDivider),
        ],
      ),
    );
  }

  Widget _buildProductCard(
    StoreProductDto product,
    List<StoreProductDto> wishlist,
  ) {
    final String pid = WishlistNotifier.resolveKey(product);
    final bool isFav =
        wishlist.any((p) => WishlistNotifier.resolveKey(p) == pid);

    return Pressable(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailScreen(product: product),
          ),
        );
      },
      child: Container(
        decoration: AppColors.neumorphicDecoration(borderRadius: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Uncropped full-frame product image without awkward colored outline
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(11),
                      ),
                      child: Container(
                        color: Colors.white,
                        child: product.fullImageUrl.isNotEmpty
                            ? Image.network(
                                product.fullImageUrl,
                                fit: BoxFit.contain,
                                cacheWidth: 420,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.directions_car_outlined,
                                  size: 40,
                                  color: AppColors.textSecondary,
                                ),
                              )
                            : const Icon(
                                Icons.directions_car_outlined,
                                size: 40,
                                color: AppColors.textSecondary,
                              ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () async {
                        final added =
                            await ref.read(wishlistProvider.notifier).toggle(product);
                        if (!mounted) return;
                        ScaffoldMessenger.of(context)
                          ..clearSnackBars()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                added
                                    ? 'Saved ${product.productName} to wishlist'
                                    : 'Removed ${product.productName} from wishlist',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              duration: const Duration(milliseconds: 1400),
                            ),
                          );
                      },
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          isFav
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 16,
                          color: isFav
                              ? AppColors.error
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      product.productName.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '₹${product.productCost.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandContrast,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
