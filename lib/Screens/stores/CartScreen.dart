import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/widgets/obpark_loader.dart';
import 'package:ob_park/widgets/pressable.dart';
import '../../data/models/store_models.dart';
import '../../providers/cart_provider.dart';
import '../../providers/store_provider.dart';
import '../../services/store_location_mismatch_service.dart';
import 'CartLocationMapScreen.dart';
import 'CartPaymentFailedScreen.dart';
import 'CartPaymentGatewayScreen.dart';
import 'CartPaymentSuccessScreen.dart';
import 'CouponScreen.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  static const Color _recessedWellColor = Color(0xFFE9EEEC);
  bool _isAddressExpanded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(cartProvider.notifier).loadCartFromBackend();
      StoreLocationMismatchService.checkLocationMismatch(context, ref);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cartState = ref.watch(cartProvider);
    final cartItems = cartState.items;
    final cartNotifier = ref.read(cartProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildTopBar(cartState.itemCount),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDeliveryAddressStrip(cartState, cartNotifier),
                    const SizedBox(height: 14),
                    if (cartState.isLoading && cartItems.isEmpty) ...[
                      const ObparkCartSkeleton(),
                      const SizedBox(height: 24),
                    ] else if (cartItems.isNotEmpty) ...[
                      _buildSavingsBanner(cartNotifier.totalDiscount),
                      if (cartNotifier.totalDiscount > 0)
                        const SizedBox(height: 16),
                      _buildSectionTitle('ITEMS IN YOUR BASKET (${cartItems.length})'),
                      const SizedBox(height: 12),
                      _buildNeumorphicItemsList(cartItems, cartNotifier),
                      const SizedBox(height: 24),
                    ] else ...[
                      _buildEmptyCartCard(),
                      const SizedBox(height: 24),
                    ],
                    _buildSectionTitle('RECOMMENDED ADD-ONS'),
                    const SizedBox(height: 12),
                    _buildSpecialOffers(cartState, cartNotifier),
                    const SizedBox(height: 12),
                    if (cartState.isLoading && cartItems.isEmpty) ...[
                      const ObparkCartSkeleton(),
                      const SizedBox(height: 24),
                    ] else if (cartItems.isNotEmpty) ...[
                      _buildCouponSection(cartState, cartNotifier),
                      const SizedBox(height: 22),
                      _buildPaymentSummary(cartState, cartNotifier),
                      const SizedBox(height: 16),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: cartItems.isNotEmpty
          ? _buildBottomCheckoutDock(cartState, cartNotifier)
          : null,
    );
  }

  Widget _buildTopBar(int itemCount) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 16, 6),
      child: Row(
        children: [
          const CustomBackButton(),
          const Expanded(
            child: Text(
              'My Cart',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Container(
            width: 40,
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
                if (itemCount > 0)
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
                        '$itemCount',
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
        ],
      ),
    );
  }

  Widget _buildDeliveryAddressStrip(
    CartState cartState,
    CartNotifier cartNotifier,
  ) {
    final addr = cartState.selectedAddress;
    final String title = addr != null
        ? (addr['label'] ?? addr['name'] ?? 'Delivery Address').toString()
        : 'Add Delivery Address';
    final String subtitle = addr != null
        ? ([
            if (addr['houseNo'] != null &&
                addr['houseNo'].toString().trim().isNotEmpty)
              addr['houseNo'],
            if (addr['fullAddress'] != null &&
                addr['fullAddress'].toString().trim().isNotEmpty)
              addr['fullAddress'],
            if (addr['city'] != null &&
                addr['city'].toString().trim().isNotEmpty)
              addr['city'],
          ].join(', '))
        : 'Tap to choose where we should deliver your order';

    final addresses = cartState.savedAddresses.isNotEmpty
        ? cartState.savedAddresses
        : (addr != null ? [addr] : <Map<String, dynamic>>[]);

    return Container(
      decoration: AppColors.neumorphicDecoration(borderRadius: 12),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Pressable(
              onTap: () {
                if (addresses.isNotEmpty) {
                  setState(() => _isAddressExpanded = !_isAddressExpanded);
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CartLocationMapScreen(),
                    ),
                  );
                }
              },
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: _recessedWellColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.location_on_outlined,
                        color: AppColors.brandContrast,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Delivering to: $title',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle.isNotEmpty
                                ? subtitle
                                : 'Tap to update location',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AnimatedRotation(
                      turns: _isAddressExpanded ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 220),
                      child: Icon(
                        addresses.isNotEmpty
                            ? Icons.keyboard_arrow_down_rounded
                            : Icons.chevron_right_rounded,
                        size: 20,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_isAddressExpanded && addresses.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (int i = 0; i < addresses.length; i++) ...[
                      Builder(
                        builder: (context) {
                          final itemAddr = addresses[i];
                          final isSelected = addr != null &&
                              addr['fullAddress'] == itemAddr['fullAddress'] &&
                              addr['houseNo'] == itemAddr['houseNo'];
                          final fullDetails = [
                            if (itemAddr['houseNo'] != null &&
                                itemAddr['houseNo'].toString().trim().isNotEmpty)
                              itemAddr['houseNo'],
                            if (itemAddr['landmark'] != null &&
                                itemAddr['landmark']
                                    .toString()
                                    .trim()
                                    .isNotEmpty)
                              itemAddr['landmark'],
                            if (itemAddr['fullAddress'] != null &&
                                itemAddr['fullAddress']
                                    .toString()
                                    .trim()
                                    .isNotEmpty)
                              itemAddr['fullAddress'],
                          ].join(', ');

                          return GestureDetector(
                            onTap: () {
                              cartNotifier.selectAddress(itemAddr);
                              setState(() => _isAddressExpanded = false);
                            },
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(11),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.brandPrimary
                                        .withValues(alpha: 0.22)
                                    : AppColors.formCard,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.brandContrast
                                      : AppColors.border,
                                  width: isSelected ? 1.3 : 1.0,
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    isSelected
                                        ? Icons.check_circle_rounded
                                        : Icons.location_on_outlined,
                                    color: AppColors.brandContrast,
                                    size: 17,
                                  ),
                                  const SizedBox(width: 9),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${itemAddr['name'] ?? itemAddr['label'] ?? 'Home'}',
                                          style: const TextStyle(
                                            fontFamily: 'HelveticaNeue',
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          fullDetails.isNotEmpty
                                              ? fullDetails
                                              : (itemAddr['city'] ??
                                                  'Saved Address'),
                                          style: const TextStyle(
                                            fontFamily: 'HelveticaNeue',
                                            fontSize: 11,
                                            color: AppColors.textSecondary,
                                            height: 1.3,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                    Pressable(
                      onTap: () {
                        setState(() => _isAddressExpanded = false);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CartLocationMapScreen(),
                          ),
                        );
                      },
                      child: Container(
                        width: double.infinity,
                        height: 42,
                        decoration: AppColors.skeuomorphicCtaDecoration(
                          borderRadius: 10,
                        ),
                        child: const Center(
                          child: Text(
                            '+ Add / Change Address',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.brandContrast,
                            ),
                          ),
                        ),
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

  Widget _buildEmptyCartCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 34),
      decoration: AppColors.neumorphicDecoration(borderRadius: 14),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: _recessedWellColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              size: 28,
              color: AppColors.brandContrast,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Your basket is empty',
            style: TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Explore car gear, accessories, and safety essentials in the Store.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 12.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSavingsBanner(double savings) {
    if (savings <= 0) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: AppColors.skeuomorphicCtaDecoration(borderRadius: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: AppColors.brandContrast.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.savings_outlined,
              size: 16,
              color: AppColors.brandContrast,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'You are saving ₹${savings.toStringAsFixed(0)} on this order',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.brandContrast,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'HelveticaNeue',
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
        color: AppColors.textSecondary,
      ),
    );
  }

  Widget _buildNeumorphicItemsList(
    List<CartItem> items,
    CartNotifier cartNotifier,
  ) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = items[index];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: AppColors.neumorphicDecoration(borderRadius: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Uncropped thumbnail stage
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 68,
                  height: 68,
                  color: Colors.white,
                  child: (resolveStoreImageUrl(item.imageUrl).isNotEmpty)
                      ? Image.network(
                          resolveStoreImageUrl(item.imageUrl),
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(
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
              const SizedBox(width: 14),
              // Details + Edition tag
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name.toUpperCase(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.size != null && item.size!.isNotEmpty
                          ? '${item.brand} • ${item.size}'
                          : item.brand,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          '₹${(item.currentPrice * item.quantity).toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (item.originalPrice > item.currentPrice) ...[
                          const SizedBox(width: 6),
                          Text(
                            '₹${(item.originalPrice * item.quantity).toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 11,
                              color: AppColors.textSecondary,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Recessed Neumorphic Quantity Stepper + Delete
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  GestureDetector(
                    onTap: () => cartNotifier.removeItem(item.id),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    decoration: BoxDecoration(
                      color: _recessedWellColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          onTap: () => cartNotifier.decrementQuantity(item.id),
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: const Icon(
                              Icons.remove,
                              size: 14,
                              color: AppColors.brandContrast,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            '${item.quantity}',
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => cartNotifier.incrementQuantity(item.id),
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: AppColors.brandPrimary,
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: const Icon(
                              Icons.add,
                              size: 14,
                              color: AppColors.brandContrast,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSpecialOffers(CartState cartState, CartNotifier cartNotifier) {
    final featuredAsync = ref.watch(featuredProductsProvider);
    final productsAsync =
        ref.watch(productsProvider(const ProductFilter(limit: 10)));

    final featuredList = featuredAsync.value ?? const [];
    final allList = productsAsync.value ?? const [];
    final combined = (featuredList.isNotEmpty ? featuredList : allList)
        .where((p) => !p.isB2b)
        .take(6)
        .toList();

    if (combined.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 148,
      child: ListView.separated(
        clipBehavior: Clip.none,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(2, 10, 2, 18),
        itemCount: combined.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final product = combined[index];
          final prodKey = product.productId.isNotEmpty
              ? product.productId
              : product.id.toString();
          final inCartIdx =
              cartState.items.indexWhere((i) => i.productId == prodKey);
          final isInCart = inCartIdx != -1;

          return Container(
            width: 248,
            padding: const EdgeInsets.all(12),
            decoration: AppColors.neumorphicDecoration(borderRadius: 12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 64,
                    height: double.infinity,
                    color: Colors.white,
                    child: product.fullImageUrl.isNotEmpty
                        ? Image.network(
                            product.fullImageUrl,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(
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
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        product.productName.toUpperCase(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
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
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (!isInCart)
                            GestureDetector(
                              onTap: () => cartNotifier.addProduct(product),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.brandContrast,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'ADD',
                                  style: TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.brandPrimary,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'ADDED',
                                style: TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.brandContrast,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCouponSection(CartState cartState, CartNotifier cartNotifier) {
    final bool hasCoupon = cartState.appliedCoupon != null;

    return Pressable(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CouponScreen()),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: AppColors.neumorphicDecoration(borderRadius: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: hasCoupon ? AppColors.brandPrimary : _recessedWellColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                hasCoupon ? Icons.local_offer_rounded : Icons.local_offer_outlined,
                size: 18,
                color: AppColors.brandContrast,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasCoupon
                        ? '"${cartState.appliedCoupon}" applied'
                        : 'Apply Promo Coupon',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasCoupon
                        ? (cartNotifier.discountFreeDelivery > 0
                            ? 'Saving ₹${cartNotifier.discountFreeDelivery.toStringAsFixed(0)} on this order'
                            : 'Discount applied to total')
                        : 'View available OBPARK store offers',
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (hasCoupon)
              GestureDetector(
                onTap: () => cartNotifier.removeCoupon(),
                child: const Text(
                  'Remove',
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.error,
                  ),
                ),
              )
            else
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.textSecondary,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentSummary(CartState cartState, CartNotifier cartNotifier) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppColors.neumorphicDecoration(borderRadius: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'BILL SUMMARY',
            style: TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          _buildSummaryRow(
            'Total MRP',
            '₹${cartNotifier.totalMRP.toStringAsFixed(0)}',
          ),
          const SizedBox(height: 10),
          _buildSummaryRow(
            'Product Discount',
            '-₹${cartNotifier.totalDiscount.toStringAsFixed(2)}',
            valueColor: AppColors.success,
          ),
          const SizedBox(height: 10),
          _buildSummaryRow(
            'GST (Tax)',
            '₹${cartNotifier.gstAmount.toStringAsFixed(2)}',
          ),
          const SizedBox(height: 10),
          _buildSummaryRow(
            'Shipping Charges',
            '₹${cartNotifier.deliveryCharges.toStringAsFixed(2)}',
          ),
          const SizedBox(height: 10),
          _buildSummaryRow(
            'Platform Fee',
            '₹${cartNotifier.handlingCharges.toStringAsFixed(2)}',
          ),
          if (cartState.appliedCoupon != null) ...[
            const SizedBox(height: 10),
            _buildSummaryRow(
              'Coupon (${cartState.appliedCoupon})',
              '-₹${cartNotifier.discountFreeDelivery.toStringAsFixed(2)}',
              valueColor: AppColors.success,
            ),
          ],
          const SizedBox(height: 14),
          // Recessed Grand Total Well
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: _recessedWellColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Grand Total',
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '₹${cartNotifier.grandTotal.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brandContrast,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 12.5,
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomCheckoutDock(
    CartState cartState,
    CartNotifier cartNotifier,
  ) {
    final hasAddress = cartState.selectedAddress != null;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.9))),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TOTAL',
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        '₹${cartNotifier.grandTotal.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Pressable(
                      onTap: () {
                        if (hasAddress) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CartPaymentGatewayScreen(
                                amount: cartNotifier.grandTotal,
                              ),
                            ),
                          );
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const CartLocationMapScreen(),
                            ),
                          );
                        }
                      },
                      child: Container(
                        height: 50,
                        decoration: AppColors.skeuomorphicCtaDecoration(
                          borderRadius: 10,
                        ),
                        child: Center(
                          child: Text(
                            hasAddress
                                ? 'Proceed to Payment'
                                : 'Add Delivery Address',
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.brandContrast,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (kDebugMode) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Pressable(
                        onTap: () {
                          final now = DateTime.now().millisecondsSinceEpoch;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CartPaymentSuccessScreen(
                                orderId: 'PREVIEW-$now',
                                paymentId: 'pay_debug_$now',
                                amount: cartNotifier.grandTotal,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.formCard,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFD5E1DC)),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'Bypass Success',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.brandContrast,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Pressable(
                        onTap: () {
                          final now = DateTime.now().millisecondsSinceEpoch;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CartPaymentFailedScreen(
                                orderId: 'FAILED-$now',
                                amount: cartNotifier.grandTotal,
                                errorMessage:
                                    'Bank declined the transaction (Debug Preview).',
                              ),
                            ),
                          );
                        },
                        child: Container(
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.error.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.error.withValues(alpha: 0.35),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'Bypass Failed',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.error,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
