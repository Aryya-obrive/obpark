import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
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
import 'store_taxonomy.dart';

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

class StoreScreenState extends ConsumerState<StoreScreen> {
  String _searchQuery = '';
  List<String> _selectedCategorySlugs = const [];
  Set<String> _selectedCategoryIds = const {};
  String? _selectedTypeSlug;
  String? _selectedCategoryLabel;
  String? _selectedParentLabel;
  _StoreSortOption _sortOption = _StoreSortOption.featured;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final GlobalKey _menuButtonKey = GlobalKey();
  final GlobalKey _sortButtonKey = GlobalKey();
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;

  static const int _pageSize = 16;
  int _visibleCount = _pageSize;
  List<StoreProductDto> _featuredCache = const [];
  String _featuredCatalogSignature = '';

  bool get isFilterActive =>
      _selectedCategorySlugs.isNotEmpty ||
      _selectedCategoryIds.isNotEmpty ||
      _selectedTypeSlug != null ||
      _selectedCategoryLabel != null ||
      _searchQuery.isNotEmpty ||
      _sortOption != _StoreSortOption.featured;

  void clearFilters() {
    if (isFilterActive) {
      setState(() {
        _selectedCategorySlugs = const [];
        _selectedCategoryIds = const {};
        _selectedTypeSlug = null;
        _selectedCategoryLabel = null;
        _selectedParentLabel = null;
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
    ref.invalidate(productsProvider(const ProductFilter(limit: 250)));
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      refreshStore();
      StoreLocationMismatchService.checkLocationMismatch(context, ref);
    });
  }

  @override
  void dispose() {
    if (_isListening) {
      _speech.stop();
    }
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _toggleVoiceSearch() async {
    if (_isListening) {
      await _speech.stop();
      if (mounted) setState(() => _isListening = false);
      return;
    }

    var status = await Permission.microphone.status;
    if (!status.isGranted) {
      status = await Permission.microphone.request();
    }
    if (!status.isGranted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Microphone permission is needed for voice search.'),
          ),
        );
      }
      return;
    }

    final available = await _speech.initialize(
      onStatus: (s) {
        if ((s == 'done' || s == 'notListening') && mounted) {
          setState(() => _isListening = false);
        }
      },
      onError: (_) {
        if (mounted) setState(() => _isListening = false);
      },
    );

    if (!available) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Speech recognition is not available on this device.'),
          ),
        );
      }
      return;
    }

    if (mounted) setState(() => _isListening = true);
    await _speech.listen(
      listenOptions: stt.SpeechListenOptions(listenMode: stt.ListenMode.search),
      onResult: (result) {
        if (!mounted) return;
        final words = result.recognizedWords;
        setState(() {
          _searchController.text = words;
          _searchController.selection = TextSelection.fromPosition(
            TextPosition(offset: words.length),
          );
          _searchQuery = words;
          _visibleCount = _pageSize;
        });
        if (result.finalResult) {
          setState(() => _isListening = false);
        }
      },
    );
  }

  void _openLocationSheet() {
    showLiquidGlassBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) {
        return Consumer(
          builder: (context, ref, _) {
            final liveCart = ref.watch(cartProvider);
            final saved = liveCart.savedAddresses;
            final current = liveCart.selectedAddress;

            int findSelectedIdx(List<Map<String, dynamic>> list) {
              if (current == null) return -1;
              final byIdentity = list.indexWhere((a) => identical(a, current));
              if (byIdentity != -1) return byIdentity;

              final curId = current['id']?.toString().trim() ?? '';
              if (curId.isNotEmpty) {
                final byId = list.indexWhere(
                  (a) => (a['id']?.toString().trim() ?? '') == curId,
                );
                if (byId != -1) return byId;
              }

              final curAddr = (current['fullAddress'] ?? current['address'] ?? '')
                  .toString()
                  .trim();
              final curHouse = (current['houseNo'] ?? '').toString().trim();
              final curLabel = (current['label'] ?? current['type'] ?? '')
                  .toString()
                  .trim();
              if (curAddr.isNotEmpty) {
                final exact = list.indexWhere((a) {
                  final aAddr = (a['fullAddress'] ?? a['address'] ?? '')
                      .toString()
                      .trim();
                  final aHouse = (a['houseNo'] ?? '').toString().trim();
                  final aLabel =
                      (a['label'] ?? a['type'] ?? '').toString().trim();
                  return aAddr == curAddr &&
                      aHouse == curHouse &&
                      aLabel == curLabel;
                });
                if (exact != -1) return exact;

                final byAddr = list.indexWhere((a) {
                  final aAddr = (a['fullAddress'] ?? a['address'] ?? '')
                      .toString()
                      .trim();
                  return aAddr == curAddr;
                });
                if (byAddr != -1) return byAddr;
              }
              return -1;
            }

            var displayList = List<Map<String, dynamic>>.from(saved);
            var selectedIdx = findSelectedIdx(displayList);
            if (selectedIdx == -1 && current != null) {
              displayList = [current, ...displayList];
              selectedIdx = 0;
            }

            final bottomPad = MediaQuery.viewPaddingOf(sheetCtx).bottom;
            return ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(sheetCtx).height * 0.62,
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + bottomPad),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Delivery Address',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Pressable(
                          onTap: () => Navigator.pop(sheetCtx),
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: AppColors.brandContrast,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Divider(height: 1, color: AppColors.frostedDivider),
                    if (displayList.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 18),
                        child: Text(
                          'No saved addresses yet.',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          itemCount: displayList.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (_, idx) {
                            final addr = displayList[idx];
                            final label = (addr['label'] ??
                                    addr['type'] ??
                                    addr['city'] ??
                                    'Saved')
                                .toString();
                            final subtitle = (addr['fullAddress'] ??
                                    addr['address'] ??
                                    addr['city'] ??
                                    '')
                                .toString();
                            final isSelected = idx == selectedIdx;
                            return InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () {
                                ref
                                    .read(cartProvider.notifier)
                                    .selectAddress(addr);
                                Navigator.pop(sheetCtx);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 11,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.brandPrimary
                                          .withValues(alpha: 0.28)
                                      : Colors.white.withValues(alpha: 0.65),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.brandContrast
                                        : Colors.white.withValues(alpha: 0.85),
                                    width: isSelected ? 1.3 : 1.0,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.location_on_rounded,
                                      size: 17,
                                      color: AppColors.brandContrast,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            label,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontFamily: 'HelveticaNeue',
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                          if (subtitle.isNotEmpty)
                                            Text(
                                              subtitle,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontFamily: 'HelveticaNeue',
                                                fontSize: 11.5,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    if (isSelected)
                                      const Icon(
                                        Icons.check_circle_rounded,
                                        size: 18,
                                        color: AppColors.brandContrast,
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: 8),
                    Pressable(
                      onTap: () {
                        Navigator.pop(sheetCtx);
                        Navigator.push(
                          context,
                          _smoothRoute(const CartLocationMapScreen()),
                        );
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: AppColors.skeuomorphicCtaDecoration(
                          borderRadius: 10,
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_location_alt_outlined,
                              size: 17,
                              color: AppColors.brandContrast,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Add New Address',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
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
            );
          },
        );
      },
    );
  }

  Route<T> _smoothRoute<T>(Widget page) {
    return PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 260),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.03),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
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

  bool _matchesSelectedCategory(StoreProductDto p) {
    return matchesStoreCategoryAndType(
      p,
      categorySlugs: _selectedCategorySlugs,
      categoryIds: _selectedCategoryIds,
      categoryLabel: _selectedCategoryLabel,
      typeSlug: _selectedTypeSlug,
    );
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

  Set<String> _resolveBackendCategoryIds(
    List<String> targetSlugs,
    List<StoreCategoryDto> backendCategories,
  ) {
    final normTargets = targetSlugs.map(normalizeStoreToken).toSet();
    final ids = <String>{};
    for (final cat in backendCategories) {
      if (cat.isB2bCategory) continue;
      final cSlug = normalizeStoreToken(cat.slug);
      final cName = normalizeStoreToken(cat.name);
      if (normTargets.contains(cSlug) || normTargets.contains(cName)) {
        if (cat.id.trim().isNotEmpty) {
          ids.add(cat.id.trim());
        }
      }
    }
    return ids;
  }

  bool _isSubCategorySelected(StoreSubCategoryItem sub) {
    if (_selectedCategoryLabel == sub.label) return true;
    if (_selectedCategorySlugs.length != sub.categorySlugs.length) return false;
    final currentSet = _selectedCategorySlugs.map(normalizeStoreToken).toSet();
    final subSet = sub.categorySlugs.map(normalizeStoreToken).toSet();
    return currentSet.containsAll(subSet) &&
        (_selectedTypeSlug ?? '') == (sub.typeSlug ?? '');
  }

  void _selectSubCategory(
    StoreSubCategoryItem sub,
    String parentLabel,
    List<StoreCategoryDto> consumerBackendCats,
  ) {
    final matchedIds =
        _resolveBackendCategoryIds(sub.categorySlugs, consumerBackendCats);
    setState(() {
      _selectedCategorySlugs = sub.categorySlugs;
      _selectedCategoryIds = matchedIds;
      _selectedTypeSlug = sub.typeSlug;
      _selectedCategoryLabel = sub.label;
      _selectedParentLabel = parentLabel;
      _visibleCount = _pageSize;
    });
  }

  void _openCategoriesSheet(List<StoreCategoryDto> backendCategories) {
    final consumerBackendCats =
        backendCategories.where((c) => !c.isB2bCategory).toList();
    final normalizedCovered =
        coveredBackendCategorySlugs.map(normalizeStoreToken).toSet();
    final extraBackendCats = consumerBackendCats.where((cat) {
      final normSlug = normalizeStoreToken(cat.slug);
      final normName = normalizeStoreToken(cat.name);
      return !normalizedCovered.contains(normSlug) &&
          !normalizedCovered.contains(normName);
    }).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    final expandedSections = <String>{};
    if (_selectedParentLabel != null) {
      expandedSections.add(_selectedParentLabel!);
    }

    showAnchoredGlassMenu<void>(
      context: context,
      anchorKey: _menuButtonKey,
      maxHeight: MediaQuery.of(context).size.height * 0.78,
      minWidth: MediaQuery.of(context).size.width - 32,
      horizontalInset: 16,
      useBlur: false,
      surfaceDecoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8E6), width: 1.1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A2521).withValues(alpha: 0.14),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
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
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(sheetCtx),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            color: AppColors.brandContrast,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Divider(height: 1, color: Color(0xFFEAEFEE)),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                            ...storeConsumerMenuSections.map((section) {
                              if (section.isAllProducts) {
                                final isLatestSelected =
                                    _selectedCategorySlugs.isEmpty &&
                                        _selectedCategoryIds.isEmpty &&
                                        _selectedCategoryLabel == null &&
                                        _selectedTypeSlug == null;
                                return InkWell(
                                  onTap: () {
                                    Navigator.pop(sheetCtx);
                                    clearFilters();
                                  },
                                  borderRadius: BorderRadius.circular(8),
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
                                            section.label,
                                            style: TextStyle(
                                              fontFamily: 'HelveticaNeue',
                                              fontSize: 14,
                                              fontWeight: isLatestSelected
                                                  ? FontWeight.w700
                                                  : FontWeight.w600,
                                              letterSpacing: 0.3,
                                              color: isLatestSelected
                                                  ? AppColors.brandContrast
                                                  : AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                        if (isLatestSelected)
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              color: AppColors.brandPrimary,
                                              borderRadius:
                                                  BorderRadius.circular(2),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              }

                              final isExpanded =
                                  expandedSections.contains(section.label);
                              final hasSelectedChild = section.children
                                  .any(_isSubCategorySelected);

                              return Container(
                                decoration: const BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: AppColors.frostedDivider,
                                      width: 0.8,
                                    ),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    InkWell(
                                      onTap: () {
                                        setSheetState(() {
                                          if (isExpanded) {
                                            expandedSections
                                                .remove(section.label);
                                          } else {
                                            expandedSections.add(section.label);
                                          }
                                        });
                                      },
                                      borderRadius: BorderRadius.circular(8),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                          horizontal: 4,
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                section.label,
                                                style: TextStyle(
                                                  fontFamily: 'HelveticaNeue',
                                                  fontSize: 14,
                                                  fontWeight: (isExpanded ||
                                                          hasSelectedChild)
                                                      ? FontWeight.w700
                                                      : FontWeight.w500,
                                                  letterSpacing: 0.3,
                                                  color: (isExpanded ||
                                                          hasSelectedChild)
                                                      ? AppColors.brandContrast
                                                      : AppColors.textPrimary,
                                                ),
                                              ),
                                            ),
                                            if (hasSelectedChild && !isExpanded)
                                              Container(
                                                width: 7,
                                                height: 7,
                                                margin: const EdgeInsets.only(
                                                  right: 8,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: AppColors.brandPrimary,
                                                  borderRadius:
                                                      BorderRadius.circular(2),
                                                ),
                                              ),
                                            Icon(
                                              isExpanded
                                                  ? Icons.remove
                                                  : Icons.add,
                                              size: 18,
                                              color: isExpanded
                                                  ? AppColors.brandContrast
                                                  : AppColors.textSecondary,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    AnimatedCrossFade(
                                      firstChild: const SizedBox.shrink(),
                                      secondChild: Padding(
                                        padding: const EdgeInsets.only(
                                          left: 16,
                                          right: 4,
                                          bottom: 10,
                                          top: 2,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children:
                                              section.children.map((sub) {
                                            final isSubSelected =
                                                _isSubCategorySelected(sub);
                                            return InkWell(
                                              onTap: () {
                                                Navigator.pop(sheetCtx);
                                                _selectSubCategory(
                                                  sub,
                                                  section.label,
                                                  consumerBackendCats,
                                                );
                                              },
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              child: Container(
                                                width: double.infinity,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  vertical: 7.5,
                                                  horizontal: 8,
                                                ),
                                                decoration: isSubSelected
                                                    ? BoxDecoration(
                                                        color: AppColors
                                                            .brandPrimary
                                                            .withValues(
                                                          alpha: 0.22,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(6),
                                                        border: Border.all(
                                                          color: AppColors
                                                              .brandPrimary,
                                                          width: 0.9,
                                                        ),
                                                      )
                                                    : null,
                                                child: Row(
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        sub.label,
                                                        style: TextStyle(
                                                          fontFamily:
                                                              'HelveticaNeue',
                                                          fontSize: 12.5,
                                                          fontWeight:
                                                              isSubSelected
                                                                  ? FontWeight
                                                                      .w700
                                                                  : FontWeight
                                                                      .w500,
                                                          letterSpacing: 0.35,
                                                          color: isSubSelected
                                                              ? AppColors
                                                                  .brandContrast
                                                              : const Color(
                                                                  0xFF426E86,
                                                                ),
                                                        ),
                                                      ),
                                                    ),
                                                    if (isSubSelected)
                                                      Container(
                                                        width: 7,
                                                        height: 7,
                                                        decoration:
                                                            BoxDecoration(
                                                          color: AppColors
                                                              .brandContrast,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(2),
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ),
                                      crossFadeState: isExpanded
                                          ? CrossFadeState.showSecond
                                          : CrossFadeState.showFirst,
                                      duration:
                                          const Duration(milliseconds: 180),
                                    ),
                                  ],
                                ),
                              );
                            }),
                            // Any additional consumer categories from backend (e.g., Guest Gifting)
                            ...extraBackendCats.map((cat) {
                              final catLabel = cat.name.toUpperCase();
                              final hasChildren = cat.children.isNotEmpty;
                              final isCatExpanded =
                                  expandedSections.contains(catLabel);
                              final isSelected = _selectedTypeSlug == null &&
                                  (_selectedCategorySlugs.contains(cat.slug) ||
                                      _selectedCategoryIds.contains(cat.id));

                              return Container(
                                decoration: const BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: AppColors.frostedDivider,
                                      width: 0.8,
                                    ),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    InkWell(
                                      onTap: () {
                                        if (hasChildren) {
                                          setSheetState(() {
                                            if (isCatExpanded) {
                                              expandedSections.remove(catLabel);
                                            } else {
                                              expandedSections.add(catLabel);
                                            }
                                          });
                                          return;
                                        }
                                        Navigator.pop(sheetCtx);
                                        setState(() {
                                          _selectedCategorySlugs = [cat.slug];
                                          _selectedCategoryIds = {
                                            if (cat.id.isNotEmpty) cat.id,
                                          };
                                          _selectedTypeSlug = null;
                                          _selectedCategoryLabel = catLabel;
                                          _selectedParentLabel = null;
                                          _visibleCount = _pageSize;
                                        });
                                      },
                                      borderRadius: BorderRadius.circular(8),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                          horizontal: 4,
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                catLabel,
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
                                                margin: const EdgeInsets.only(
                                                  right: 8,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: AppColors.brandPrimary,
                                                  borderRadius:
                                                      BorderRadius.circular(2),
                                                ),
                                              ),
                                            if (hasChildren)
                                              Icon(
                                                isCatExpanded
                                                    ? Icons.remove
                                                    : Icons.add,
                                                size: 18,
                                                color: AppColors.textSecondary,
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    if (hasChildren)
                                      AnimatedCrossFade(
                                        firstChild: const SizedBox.shrink(),
                                        secondChild: Padding(
                                          padding: const EdgeInsets.only(
                                            left: 16,
                                            right: 4,
                                            bottom: 10,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: cat.children.map((child) {
                                              final childSelected =
                                                  _selectedTypeSlug ==
                                                      child.slug;
                                              return InkWell(
                                                onTap: () {
                                                  Navigator.pop(sheetCtx);
                                                  setState(() {
                                                    _selectedCategorySlugs = [
                                                      cat.slug,
                                                    ];
                                                    _selectedCategoryIds = {
                                                      if (cat.id.isNotEmpty)
                                                        cat.id,
                                                    };
                                                    _selectedTypeSlug =
                                                        child.slug;
                                                    _selectedCategoryLabel =
                                                        child.name
                                                            .toUpperCase();
                                                    _selectedParentLabel =
                                                        catLabel;
                                                    _visibleCount = _pageSize;
                                                  });
                                                },
                                                child: Padding(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    vertical: 7.5,
                                                    horizontal: 8,
                                                  ),
                                                  child: Text(
                                                    child.name.toUpperCase(),
                                                    style: TextStyle(
                                                      fontFamily:
                                                          'HelveticaNeue',
                                                      fontSize: 12.5,
                                                      fontWeight: childSelected
                                                          ? FontWeight.w700
                                                          : FontWeight.w500,
                                                      color: childSelected
                                                          ? AppColors
                                                              .brandContrast
                                                          : const Color(
                                                              0xFF426E86,
                                                            ),
                                                    ),
                                                  ),
                                                ),
                                              );
                                            }).toList(),
                                          ),
                                        ),
                                        crossFadeState: isCatExpanded
                                            ? CrossFadeState.showSecond
                                            : CrossFadeState.showFirst,
                                        duration:
                                            const Duration(milliseconds: 180),
                                      ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
          },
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
        ref.watch(productsProvider(const ProductFilter(limit: 250)));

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
          child: Column(
            children: [
              _buildTopHeader(
                cartState,
                wishlist.length,
                backendCategories,
              ),
              Expanded(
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
                        child: productsAsync.when(
                          data: (raw) {
                            final items = _applyLocalFilterAndSort(raw);
                            final featured = !isFilterActive
                                ? _resolveRandomFeatured(raw)
                                : const <StoreProductDto>[];
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AnimatedSize(
                                  duration: const Duration(milliseconds: 240),
                                  curve: Curves.easeOutCubic,
                                  alignment: Alignment.topCenter,
                                  child: (!isFilterActive && featured.isNotEmpty)
                                      ? _buildFeaturedSection(
                                          featured,
                                          wishlist,
                                          onShuffle: () =>
                                              _reshuffleFeatured(raw),
                                        )
                                      : const SizedBox.shrink(),
                                ),
                                _buildSectionHeader(items.length),
                              ],
                            );
                          },
                          loading: () => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (!isFilterActive)
                                const ObparkStoreFeaturedSkeleton(),
                              _buildSectionHeader(null),
                            ],
                          ),
                          error: (_, __) => _buildSectionHeader(0),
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
                              mainAxisSpacing: 14,
                              childAspectRatio: 0.69,
                            ),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) => _buildProductCard(
                                displayed[index],
                                wishlist,
                                heroPrefix: 'grid',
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
                  loading: () => ObparkStoreProductGridSkeleton(
                    bottomClearance: bottomClearance,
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
            ],
          ),
        ),
      ),
    );
  }

  void _openSortMenu() {
    showAnchoredGlassMenu<void>(
      context: context,
      anchorKey: _sortButtonKey,
      maxHeight: 240,
      minWidth: 200,
      horizontalInset: 16,
      useBlur: false,
      surfaceDecoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8E6), width: 1.1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A2521).withValues(alpha: 0.14),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      builder: (menuCtx) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _StoreSortOption.values.map((opt) {
              final isSelected = _sortOption == opt;
              return InkWell(
                onTap: () {
                  setState(() {
                    _sortOption = opt;
                    _visibleCount = _pageSize;
                  });
                  Navigator.pop(menuCtx);
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                  decoration: isSelected
                      ? BoxDecoration(
                          color: AppColors.brandPrimary.withValues(alpha: 0.20),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.brandPrimary,
                            width: 1,
                          ),
                        )
                      : null,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          opt.label,
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 13,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected
                                ? AppColors.brandContrast
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (isSelected)
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 17,
                          color: AppColors.brandContrast,
                        ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildTopHeader(
    CartState cartState,
    int wishlistCount,
    List<StoreCategoryDto> backendCategories,
  ) {
    String addressLabel = 'Select Location';
    if (cartState.selectedAddress != null) {
      addressLabel = cartState.selectedAddress!['label'] ??
          cartState.selectedAddress!['address'] ??
          cartState.selectedAddress!['city'] ??
          'Selected Location';
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 6, 16, 10),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE6ECEA), width: 0.8),
        ),
      ),
      child: Column(
        children: [
          // Dead-center Store header bar
          SizedBox(
            height: 42,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: CustomBackButton(
                    onPressed: () {
                      if (isFilterActive) {
                        clearFilters();
                      } else if (widget.onBackPressed != null) {
                        widget.onBackPressed!();
                      } else if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
                    },
                  ),
                ),
                const Center(
                  child: Text(
                    'Store',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Pressable(
                        onTap: _openWishlistSheet,
                        child: Container(
                          width: 38,
                          height: 36,
                          decoration:
                              AppColors.neumorphicDecoration(borderRadius: 10),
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
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 1,
                                      ),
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
                      Pressable(
                        onTap: () {
                          Navigator.push(
                            context,
                            _smoothRoute(const CartScreen()),
                          );
                        },
                        child: Container(
                          width: 38,
                          height: 36,
                          decoration:
                              AppColors.neumorphicDecoration(borderRadius: 10),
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
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 1,
                                    ),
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
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // MENU + Compact Delivery Location Pill
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Row(
              children: [
                Pressable(
                  onTap: () => _openCategoriesSheet(backendCategories),
                  child: Container(
                    key: _menuButtonKey,
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration:
                        AppColors.neumorphicDecoration(borderRadius: 10),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.menu_rounded,
                          size: 16,
                          color: AppColors.brandContrast,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'MENU',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                            color: AppColors.brandContrast,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 168),
                  child: Pressable(
                    onTap: _openLocationSheet,
                    child: Container(
                      height: 34,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: AppColors.formCard,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFD5E1DC)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            size: 14,
                            color: AppColors.brandContrast,
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              addressLabel,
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
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // Full-width Stationary Search Bar (#EAF2EF + Voice Search Mic)
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Container(
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.formCard,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFD5E1DC)),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  const Icon(
                    Icons.search_rounded,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      onChanged: (v) => setState(() {
                        _searchQuery = v;
                        _visibleCount = _pageSize;
                      }),
                      style: const TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: _isListening
                            ? 'Listening...'
                            : 'Search car gear, dashcams, helmets...',
                        hintStyle: const TextStyle(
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
                        setState(() {
                          _searchQuery = '';
                          _visibleCount = _pageSize;
                        });
                      },
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6),
                        child: Icon(
                          Icons.close_rounded,
                          size: 17,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  GestureDetector(
                    onTap: _toggleVoiceSearch,
                    child: Container(
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: _isListening
                            ? AppColors.brandPrimary
                            : Colors.white.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        _isListening ? Icons.graphic_eq_rounded : Icons.mic_none_rounded,
                        size: 17,
                        color: AppColors.brandContrast,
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
      padding: const EdgeInsets.fromLTRB(0, 14, 0, 6),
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
                    fontSize: 17,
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
                    color: AppColors.brandPrimary.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'CURATED PICKS',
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
                    decoration: AppColors.neumorphicDecoration(borderRadius: 8),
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
            height: 244,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
              clipBehavior: Clip.none,
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: featured.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, index) => SizedBox(
                width: 158,
                child: _buildProductCard(
                  featured[index],
                  wishlist,
                  heroPrefix: 'feat',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(int? count) {
    final String heading = _selectedCategoryLabel ??
        (_searchQuery.trim().isNotEmpty ? 'SEARCH RESULTS' : 'ALL PRODUCTS');

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_selectedParentLabel != null &&
              _selectedParentLabel != _selectedCategoryLabel) ...[
            Text(
              _selectedParentLabel!,
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 2),
          ],
          Row(
            children: [
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Align(
                    key: ValueKey(heading),
                    alignment: Alignment.centerLeft,
                    child: Text(
                      heading,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              if (isFilterActive) ...[
                Pressable(
                  onTap: clearFilters,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.formCard,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFD5E1DC)),
                    ),
                    child: const Text(
                      'Reset',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandContrast,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Pressable(
                onTap: _openSortMenu,
                child: Container(
                  key: _sortButtonKey,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: _sortOption == _StoreSortOption.featured
                      ? AppColors.neumorphicDecoration(borderRadius: 8)
                      : BoxDecoration(
                          color: AppColors.brandPrimary.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.brandPrimary),
                        ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.swap_vert_rounded,
                        size: 14,
                        color: AppColors.brandContrast,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _sortOption == _StoreSortOption.featured
                            ? 'Sort'
                            : _sortOption.label.split(':').first,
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
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            count == null ? 'Loading products...' : '$count products',
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(
    StoreProductDto product,
    List<StoreProductDto> wishlist, {
    required String heroPrefix,
  }) {
    final String pid = WishlistNotifier.resolveKey(product);
    final bool isFav =
        wishlist.any((p) => WishlistNotifier.resolveKey(p) == pid);
    final String heroTag = '${heroPrefix}_${product.id}_${product.productId}';
    final String catTag =
        (product.categoryName ?? 'OBPARK').trim().toUpperCase();

    return Pressable(
      onTap: () {
        Navigator.push(
          context,
          _smoothRoute(
            ProductDetailScreen(
              product: product,
              heroTag: heroTag,
            ),
          ),
        );
      },
      child: Container(
        decoration: AppColors.neumorphicDecoration(borderRadius: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Hero(
                      tag: heroTag,
                      child: Container(
                        margin: const EdgeInsets.fromLTRB(7, 7, 7, 0),
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(
                            color: const Color(0xFFE9EEE4),
                            width: 0.8,
                          ),
                        ),
                        child: product.fullImageUrl.isNotEmpty
                            ? Image.network(
                                product.fullImageUrl,
                                fit: BoxFit.contain,
                                cacheWidth: 420,
                                frameBuilder: (
                                  context,
                                  child,
                                  frame,
                                  wasSynchronouslyLoaded,
                                ) {
                                  if (wasSynchronouslyLoaded) return child;
                                  return AnimatedOpacity(
                                    opacity: frame == null ? 0.0 : 1.0,
                                    duration:
                                        const Duration(milliseconds: 220),
                                    curve: Curves.easeOut,
                                    child: child,
                                  );
                                },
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
                    top: 13,
                    right: 13,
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
                          color: Colors.white.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFFE3E8DC),
                          ),
                        ),
                        child: Icon(
                          isFav
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 15,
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
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    catTag,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    product.productName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      height: 1.22,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '₹${product.productCost.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.brandContrast,
                        ),
                      ),
                      if (product.productRating > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 12,
                                color: Color(0xFFE0A100),
                              ),
                              const SizedBox(width: 2),
                              Text(
                                product.productRating.toStringAsFixed(1),
                                style: const TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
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
