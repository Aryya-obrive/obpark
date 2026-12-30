import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/widgets/pressable.dart';
import '../../data/models/store_models.dart';
import '../../providers/cart_provider.dart';
import '../../providers/store_provider.dart';
import '../../providers/wishlist_provider.dart';
import 'CartScreen.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final StoreProductDto product;
  final String? heroTag;

  const ProductDetailScreen({
    super.key,
    required this.product,
    this.heroTag,
  });

  @override
  ConsumerState<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int _currentImageIndex = 0;
  int _quantity = 1;
  int _selectedEditionIndex = 0;
  bool _descriptionExpanded = true;
  bool _shippingExpanded = false;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  StoreProductEditionDto? get _selectedEdition {
    if (widget.product.editions.isEmpty) return null;
    final idx =
        _selectedEditionIndex.clamp(0, widget.product.editions.length - 1);
    return widget.product.editions[idx];
  }

  List<String> get _allImages {
    final List<String> list = [];
    final editionImg = _selectedEdition?.fullImageUrl ?? '';
    if (editionImg.isNotEmpty) {
      list.add(editionImg);
    }
    if (widget.product.fullImageUrl.isNotEmpty &&
        !list.contains(widget.product.fullImageUrl)) {
      list.add(widget.product.fullImageUrl);
    }
    for (final img in widget.product.galleryImages) {
      final full = resolveStoreImageUrl(img);
      if (full.isNotEmpty && !list.contains(full)) {
        list.add(full);
      }
    }
    return list;
  }

  List<String> get _resolvedSpecifications {
    if (widget.product.productFeatures.isNotEmpty) {
      return widget.product.productFeatures.take(4).toList();
    }
    return const [
      'Automotive-grade tested quality',
      'Designed for daily Indian driving',
      'Easy quick-fit installation',
      'Backed by OBPARK warranty',
    ];
  }

  void _addToCart({bool navigateToCart = false}) {
    final item = CartItem.fromProduct(
      widget.product,
      quantity: _quantity,
      edition: _selectedEdition,
    );
    ref.read(cartProvider.notifier).addItem(item);

    if (navigateToCart) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const CartScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle,
                  color: AppColors.brandPrimary, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Added $_quantity x ${widget.product.productName.isNotEmpty ? widget.product.productName : "Product"} to basket',
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.darkBackground,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          action: SnackBarAction(
            label: 'VIEW CART',
            textColor: AppColors.brandPrimary,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CartScreen()),
              );
            },
          ),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final prod = widget.product;
    final images = _allImages;
    final cartState = ref.watch(cartProvider);
    final totalCartItems = cartState.itemCount;
    final wishlist = ref.watch(wishlistProvider);
    final isFavorite = wishlist.any(
      (p) =>
          WishlistNotifier.resolveKey(p) == WishlistNotifier.resolveKey(prod),
    );
    final specs = _resolvedSpecifications;
    final selectedEdition = _selectedEdition;
    final double displayPrice = selectedEdition?.price ?? prod.productCost;
    final relatedAsync =
        ref.watch(productsProvider(const ProductFilter(limit: 20)));

    final String descriptionBody =
        (prod.longDescription != null && prod.longDescription!.trim().isNotEmpty)
            ? prod.longDescription!.trim()
            : ((prod.productDescription != null &&
                    prod.productDescription!.trim().isNotEmpty)
                ? prod.productDescription!.trim()
                : 'Built for everyday automotive reliability with clean OBPARK quality standards.');

    final String shippingBody = (prod.shippingInformation != null &&
            prod.shippingInformation!.trim().isNotEmpty)
        ? prod.shippingInformation!.trim()
        : 'Dispatched within 24 hours across India. Free shipping on orders over ₹1,500.';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Clean header without app logo
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 16, 6),
              child: Row(
                children: [
                  const CustomBackButton(),
                  Expanded(
                    child: Text(
                      (prod.categoryName != null &&
                              prod.categoryName!.trim().isNotEmpty)
                          ? prod.categoryName!.trim()
                          : 'Product Details',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Pressable(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const CartScreen()),
                      );
                    },
                    child: Container(
                      width: 40,
                      height: 36,
                      decoration: AppColors.neumorphicDecoration(borderRadius: 10),
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          const Icon(
                            Icons.shopping_bag_outlined,
                            size: 19,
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
                                '$totalCartItems',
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

            // Scrollable editorial product detail body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Neumorphic uncropped product image stage
                    Hero(
                      tag: widget.heroTag ??
                          'product_detail_${widget.product.id}_${widget.product.productId}',
                      child: Container(
                        height: 300,
                        width: double.infinity,
                        decoration: AppColors.neumorphicDecoration(borderRadius: 12),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(11),
                          child: Container(
                            color: Colors.white,
                            child: images.isNotEmpty
                                ? PageView.builder(
                                    controller: _pageController,
                                    itemCount: images.length,
                                    onPageChanged: (idx) {
                                      setState(() => _currentImageIndex = idx);
                                    },
                                    itemBuilder: (context, index) {
                                      return Image.network(
                                        images[index],
                                        fit: BoxFit.contain,
                                        width: double.infinity,
                                        height: double.infinity,
                                        errorBuilder: (_, __, ___) => const Icon(
                                          Icons.directions_car_outlined,
                                          size: 72,
                                          color: AppColors.textSecondary,
                                        ),
                                      );
                                    },
                                  )
                                : const Center(
                                    child: Icon(
                                      Icons.directions_car_outlined,
                                      size: 72,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        images.isNotEmpty ? images.length : 1,
                        (index) {
                          final active = _currentImageIndex == index;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: active ? 8 : 6,
                            height: active ? 8 : 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: active
                                  ? AppColors.brandContrast
                                  : AppColors.border,
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 20),

                    // 2. Title, Price & Free Shipping note
                    Text(
                      (prod.productName.isNotEmpty
                              ? prod.productName
                              : prod.productHeading)
                          .toUpperCase(),
                      style: const TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '₹${displayPrice.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const Text(
                          'Free Shipping over ₹1,500',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),

                    // 3. Dynamic Edition Selector — ONLY rendered if backend product has editions
                    if (prod.editions.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Text(
                        'EDITION: ${selectedEdition!.name.toUpperCase()}',
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: List.generate(prod.editions.length, (index) {
                          final edition = prod.editions[index];
                          final selected = _selectedEditionIndex == index;
                          final thumbUrl = edition.fullImageUrl.isNotEmpty
                              ? edition.fullImageUrl
                              : prod.fullImageUrl;
                          return Pressable(
                            onTap: () {
                              setState(() {
                                _selectedEditionIndex = index;
                                _currentImageIndex = 0;
                              });
                              if (_pageController.hasClients) {
                                _pageController.jumpToPage(0);
                              }
                            },
                            child: Container(
                              constraints: const BoxConstraints(minWidth: 136),
                              padding: const EdgeInsets.all(8),
                              decoration: selected
                                  ? AppColors.neumorphicDecoration(borderRadius: 10)
                                      .copyWith(
                                      border: Border.all(
                                        color: AppColors.brandContrast,
                                        width: 1.5,
                                      ),
                                    )
                                  : AppColors.neumorphicDecoration(borderRadius: 10),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: Container(
                                      width: 30,
                                      height: 30,
                                      color: Colors.white,
                                      child: thumbUrl.isNotEmpty
                                          ? Image.network(
                                              thumbUrl,
                                              fit: BoxFit.contain,
                                              errorBuilder: (_, __, ___) =>
                                                  const Icon(
                                                Icons.inventory_2_outlined,
                                                size: 14,
                                                color: AppColors.textSecondary,
                                              ),
                                            )
                                          : const Icon(
                                              Icons.inventory_2_outlined,
                                              size: 14,
                                              color: AppColors.textSecondary,
                                            ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    edition.name.toUpperCase(),
                                    style: TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 11.5,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: selected
                                          ? AppColors.textPrimary
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ],

                    const SizedBox(height: 20),

                    // 4. Specifications 2x2 Grid with lime square dots
                    const Text(
                      'SPECIFICATIONS',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.4,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: specs.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 2.55,
                      ),
                      itemBuilder: (context, index) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: AppColors.neumorphicDecoration(borderRadius: 10),
                          child: Row(
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: AppColors.brandPrimary,
                                  borderRadius: BorderRadius.circular(1.5),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  specs[index],
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 20),

                    // 5. Synced Wishlist + Quantity + ADD TO BASKET CTA
                    Row(
                      children: [
                        Pressable(
                          onTap: () async {
                            final added = await ref
                                .read(wishlistProvider.notifier)
                                .toggle(prod);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context)
                              ..clearSnackBars()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text(
                                    added
                                        ? 'Saved ${prod.productName} to wishlist'
                                        : 'Removed from wishlist',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  duration: const Duration(milliseconds: 1400),
                                ),
                              );
                          },
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: AppColors.neumorphicDecoration(borderRadius: 10),
                            child: Icon(
                              isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: isFavorite
                                  ? AppColors.error
                                  : AppColors.brandContrast,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: AppColors.neumorphicDecoration(borderRadius: 10),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  if (_quantity > 1) {
                                    setState(() => _quantity--);
                                  }
                                },
                                child: const Padding(
                                  padding: EdgeInsets.all(6),
                                  child: Icon(
                                    Icons.remove,
                                    size: 16,
                                    color: AppColors.brandContrast,
                                  ),
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 6),
                                child: Text(
                                  '$_quantity',
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => setState(() => _quantity++),
                                child: const Padding(
                                  padding: EdgeInsets.all(6),
                                  child: Icon(
                                    Icons.add,
                                    size: 16,
                                    color: AppColors.brandContrast,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Pressable(
                            onTap: () => _addToCart(navigateToCart: false),
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppColors.brandContrast,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Center(
                                child: Text(
                                  'ADD TO BASKET',
                                  style: TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.7,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // 6. Collapsible Description & Shipping Information in Neumorphic Card
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: AppColors.neumorphicDecoration(borderRadius: 12),
                      child: Column(
                        children: [
                          _buildAccordion(
                            title: 'Description',
                            expanded: _descriptionExpanded,
                            body: descriptionBody,
                            onToggle: () => setState(
                                () => _descriptionExpanded = !_descriptionExpanded),
                          ),
                          const Divider(height: 1, color: AppColors.frostedDivider),
                          _buildAccordion(
                            title: 'Shipping information',
                            expanded: _shippingExpanded,
                            body: shippingBody,
                            onToggle: () =>
                                setState(() => _shippingExpanded = !_shippingExpanded),
                          ),
                        ],
                      ),
                    ),

                    // 7. YOU MAY ALSO LIKE (excludes B2B items)
                    relatedAsync.when(
                      data: (allProducts) {
                        final related = allProducts
                            .where((p) =>
                                !p.isB2b && p.productId != prod.productId)
                            .take(4)
                            .toList();
                        if (related.isEmpty) return const SizedBox.shrink();
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 28),
                            const Text(
                              'YOU MAY ALSO LIKE',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.4,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              height: 210,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: related.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(width: 12),
                                itemBuilder: (context, index) {
                                  final item = related[index];
                                  return SizedBox(
                                    width: 158,
                                    child: Pressable(
                                      onTap: () {
                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                ProductDetailScreen(product: item),
                                          ),
                                        );
                                      },
                                      child: Container(
                                        decoration: AppColors.neumorphicDecoration(
                                          borderRadius: 12,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: ClipRRect(
                                                borderRadius:
                                                    const BorderRadius.vertical(
                                                  top: Radius.circular(11),
                                                ),
                                                child: Container(
                                                  width: double.infinity,
                                                  color: Colors.white,
                                                  child: item.fullImageUrl.isNotEmpty
                                                      ? Image.network(
                                                          item.fullImageUrl,
                                                          fit: BoxFit.contain,
                                                          errorBuilder: (_, __, ___) =>
                                                              const Icon(
                                                            Icons
                                                                .directions_car_outlined,
                                                            color: AppColors
                                                                .textSecondary,
                                                          ),
                                                        )
                                                      : const Icon(
                                                          Icons
                                                              .directions_car_outlined,
                                                          color: AppColors
                                                              .textSecondary,
                                                        ),
                                                ),
                                              ),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.fromLTRB(
                                                  10, 8, 10, 9),
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      item.productName.toUpperCase(),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                        fontFamily: 'HelveticaNeue',
                                                        fontSize: 11,
                                                        fontWeight: FontWeight.w700,
                                                        color:
                                                            AppColors.textPrimary,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    '₹${item.productCost.toStringAsFixed(0)}',
                                                    style: const TextStyle(
                                                      fontFamily: 'HelveticaNeue',
                                                      fontSize: 11,
                                                      fontWeight: FontWeight.w700,
                                                      color:
                                                          AppColors.brandContrast,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        );
                      },
                      loading: () => const SizedBox.shrink(),
                      error: (_, __) => const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccordion({
    required String title,
    required bool expanded,
    required String body,
    required VoidCallback onToggle,
  }) {
    return InkWell(
      onTap: onToggle,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Icon(
                  expanded ? Icons.remove : Icons.add,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 220),
              crossFadeState: expanded
                  ? CrossFadeState.showFirst
                  : CrossFadeState.showSecond,
              firstChild: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  body,
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 13,
                    height: 1.45,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              secondChild: const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}
