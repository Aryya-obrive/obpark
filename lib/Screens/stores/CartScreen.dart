import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/cart_provider.dart';
import '../../providers/store_provider.dart';
import 'CouponScreen.dart';
import 'CartLocationMapScreen.dart';
import 'CartPaymentGatewayScreen.dart';
import '../../services/store_location_mismatch_service.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  bool _isPaymentSummaryExpanded = true;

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
      backgroundColor: const Color(0xFFFAFAFA),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(cartItems.length),
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (cartItems.isNotEmpty) ...[
                        _buildSavingsBanner(cartNotifier.totalDiscount),
                        const SizedBox(height: 16),
                        _buildSectionTitle('Items in this order'),
                        const SizedBox(height: 12),
                        _buildItemsList(cartItems, cartNotifier),
                        const SizedBox(height: 24),
                      ] else ...[
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 40.0),
                          child: Center(
                            child: Text(
                              'Your cart is empty',
                              style: TextStyle(
                                fontFamily: 'Microgramma',
                                fontSize: 16,
                                color: Color(0xFF555555),
                              ),
                            ),
                          ),
                        ),
                      ],
                      _buildSectionTitle('Special offers for you'),
                      const SizedBox(height: 12),
                      _buildSpecialOffers(cartState, cartNotifier),
                      const SizedBox(height: 24),
                      if (cartState.items.isNotEmpty) ...[
                        _buildCouponSection(cartState, cartNotifier),
                        const SizedBox(height: 24),
                        _buildPaymentSummary(cartState, cartNotifier),
                        const SizedBox(height: 40),
                      ]
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: cartState.items.isNotEmpty 
          ? _buildBottomCheckoutButton(cartState, cartNotifier) 
          : null,
    );
  }

  Widget _buildTopBar(int itemCount) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CustomBackButton(),
          const Text(
            'My Cart',
            style: TextStyle(
              fontFamily: 'Microgramma',
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: Color(0xFF00392F),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFEEEEEE)),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.shopping_cart_outlined, size: 18, color: Color(0xFF00392F)),
                if (itemCount > 0)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Color(0xFFE53935),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$itemCount',
                        style: const TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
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

  Widget _buildSavingsBanner(double savings) {
    if (savings <= 0) return const SizedBox.shrink();
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFD3F9D8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF8CE99A)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              color: Color(0xFF00392F),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.attach_money, size: 14, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'You Saved ₹${savings.toStringAsFixed(0)} on this order',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Microgramma',
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: Color(0xFF00392F),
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
        fontFamily: 'Microgramma',
        fontSize: 12,
        fontWeight: FontWeight.w900,
        color: Color(0xFF00392F),
      ),
    );
  }

  Widget _buildItemsList(List<CartItem> items, CartNotifier cartNotifier) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEEEE)),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (context, index) => const Divider(color: Color(0xFFEEEEEE), height: 1),
        itemBuilder: (context, index) {
          final item = items[index];
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        width: 50,
                        height: 50,
                        color: Colors.white,
                        child: (item.imageUrl != null && item.imageUrl!.isNotEmpty)
                            ? Image.network(
                                item.imageUrl!,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => const Icon(Icons.image_outlined, color: Color(0xFFCCCCCC)),
                              )
                            : const Icon(Icons.image_outlined, color: Color(0xFFCCCCCC)),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: const TextStyle(
                              fontFamily: 'Microgramma',
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF00392F),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.brand,
                            style: const TextStyle(
                              fontFamily: 'Microgramma',
                              fontSize: 8,
                              color: Color(0xFFAAAAAA),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text(
                                '₹${item.originalPrice.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontFamily: 'Microgramma',
                                  fontSize: 8,
                                  color: Color(0xFFAAAAAA),
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '₹${item.currentPrice.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontFamily: 'Microgramma',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF00392F),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => cartNotifier.decrementQuantity(item.id),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8FCEB),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFF8CE99A)),
                            ),
                            child: const Icon(Icons.remove, size: 16, color: Color(0xFF00392F)),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0),
                          child: Text(
                            '${item.quantity}',
                            style: const TextStyle(
                              fontFamily: 'Microgramma',
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF00392F),
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => cartNotifier.incrementQuantity(item.id),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8FCEB),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFF8CE99A)),
                            ),
                            child: const Icon(Icons.add, size: 16, color: Color(0xFF00392F)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Row(
                  children: [
                    Icon(Icons.local_shipping_outlined, size: 12, color: Color(0xFFAAAAAA)),
                    SizedBox(width: 4),
                    Text(
                      'Delivery within 15 mins',
                      style: TextStyle(
                        fontFamily: 'Microgramma',
                        fontSize: 8,
                        color: Color(0xFFAAAAAA),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSpecialOffers(CartState cartState, CartNotifier cartNotifier) {
    final featuredAsync = ref.watch(featuredProductsProvider);

    return featuredAsync.when(
      data: (products) {
        if (products.isEmpty) {
          return _buildFallbackSpecialOffers(cartState, cartNotifier);
        }

        final cardWidth = (MediaQuery.of(context).size.width * 0.74).clamp(280.0, 320.0);

        return SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              final origPrice = product.productCost > 0 ? (product.productCost * 1.25) : 499.0;
              final currentPrice = product.productCost > 0 ? product.productCost : 399.0;
              final savings = (origPrice - currentPrice).toInt();
              final offerText = savings > 0 ? 'Save ₹$savings' : 'Special Offer';
              final offerItemIndex = cartState.items.indexWhere((item) => item.productId == product.productId || item.id == product.id.toString());
              final bool isInCart = offerItemIndex != -1;

              return Container(
                width: cardWidth,
                margin: const EdgeInsets.only(right: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEEEEEE)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: Color(0xFF00392F),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.percent, size: 10, color: Colors.white),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              offerText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Microgramma',
                                fontSize: 10,
                                color: Color(0xFF555555),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(color: Color(0xFFEEEEEE), height: 1),
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              width: 48,
                              height: 48,
                              color: Colors.white,
                              child: (product.fullImageUrl != null && product.fullImageUrl!.isNotEmpty)
                                  ? Image.network(
                                      product.fullImageUrl!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => const Icon(Icons.image_outlined, color: Color(0xFFCCCCCC)),
                                    )
                                  : const Icon(Icons.image_outlined, color: Color(0xFFCCCCCC)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.productName.isNotEmpty ? product.productName : product.productHeading,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'Microgramma',
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF00392F),
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  (product.categoryName != null && product.categoryName!.isNotEmpty)
                                      ? product.categoryName!
                                      : 'Car Accessories',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'Microgramma',
                                    fontSize: 8,
                                    color: Color(0xFFAAAAAA),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '₹${origPrice.toInt()}',
                                        style: const TextStyle(
                                          fontFamily: 'Microgramma',
                                          fontSize: 8,
                                          color: Color(0xFFAAAAAA),
                                          decoration: TextDecoration.lineThrough,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '₹${currentPrice.toInt()}',
                                        style: const TextStyle(
                                          fontFamily: 'Microgramma',
                                          fontSize: 10,
                                          fontWeight: FontWeight.w900,
                                          color: Color(0xFF00392F),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (isInCart) ...[
                            Builder(builder: (context) {
                              final item = cartState.items[offerItemIndex];
                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  GestureDetector(
                                    onTap: () => cartNotifier.decrementQuantity(item.id),
                                    child: Container(
                                      padding: const EdgeInsets.all(3),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE8FCEB),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(color: const Color(0xFF8CE99A)),
                                      ),
                                      child: const Icon(Icons.remove, size: 14, color: Color(0xFF00392F)),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 5.0),
                                    child: Text(
                                      '${item.quantity}',
                                      style: const TextStyle(
                                        fontFamily: 'Microgramma',
                                        fontSize: 11,
                                        fontWeight: FontWeight.w900,
                                        color: Color(0xFF00392F),
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => cartNotifier.incrementQuantity(item.id),
                                    child: Container(
                                      padding: const EdgeInsets.all(3),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE8FCEB),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(color: const Color(0xFF8CE99A)),
                                      ),
                                      child: const Icon(Icons.add, size: 14, color: Color(0xFF00392F)),
                                    ),
                                  ),
                                ],
                              );
                            }),
                          ] else ...[
                            GestureDetector(
                              onTap: () {
                                cartNotifier.addProduct(product);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Offer added to cart!'), duration: Duration(seconds: 1)),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: const Color(0xFF00392F)),
                                ),
                                child: const Text(
                                  'ADD',
                                  style: TextStyle(
                                    fontFamily: 'Microgramma',
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF00392F),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
      loading: () => const SizedBox(
        height: 180,
        child: Center(child: CircularProgressIndicator(color: Color(0xFF00392F))),
      ),
      error: (_, __) => _buildFallbackSpecialOffers(cartState, cartNotifier),
    );
  }

  Widget _buildFallbackSpecialOffers(CartState cartState, CartNotifier cartNotifier) {
    final List<Map<String, dynamic>> specialOffers = [
      {
        'id': 'offer_cloth',
        'name': 'Microfiber cloth',
        'brand': 'The Old Natural',
        'originalPrice': 549.0,
        'currentPrice': 489.0,
        'offerText': 'Get this at just ₹18',
        'imageUrl': 'https://images.unsplash.com/photo-1607860108855-64acf2078ed9?w=200&auto=format&fit=crop&q=60',
      },
      {
        'id': 'offer_spray',
        'name': 'Dashboard Polish Spray',
        'brand': 'AutoCare',
        'originalPrice': 299.0,
        'currentPrice': 199.0,
        'offerText': 'Save ₹100',
        'imageUrl': 'https://images.unsplash.com/photo-1563720223185-11003d516935?w=200&auto=format&fit=crop&q=60',
      },
    ];

    final cardWidth = (MediaQuery.of(context).size.width * 0.74).clamp(280.0, 320.0);

    return SizedBox(
      height: 180,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: specialOffers.length,
        itemBuilder: (context, index) {
          final offer = specialOffers[index];
          final offerItemIndex = cartState.items.indexWhere((item) => item.id == offer['id']);
          final bool isInCart = offerItemIndex != -1;

          return Container(
            width: cardWidth,
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEEEEEE)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: Color(0xFF00392F),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.percent, size: 10, color: Colors.white),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          offer['offerText'],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Microgramma',
                            fontSize: 10,
                            color: Color(0xFF555555),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(color: Color(0xFFEEEEEE), height: 1),
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: 48,
                          height: 48,
                          color: Colors.white,
                          child: (offer['imageUrl'] != null && (offer['imageUrl'] as String).isNotEmpty)
                              ? Image.network(
                                  offer['imageUrl'],
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Icon(Icons.image_outlined, color: Color(0xFFCCCCCC)),
                                )
                              : const Icon(Icons.image_outlined, color: Color(0xFFCCCCCC)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              offer['name'],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Microgramma',
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF00392F),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              offer['brand'],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Microgramma',
                                fontSize: 8,
                                color: Color(0xFFAAAAAA),
                              ),
                            ),
                            const SizedBox(height: 6),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '₹${offer['originalPrice'].toInt()}',
                                    style: const TextStyle(
                                      fontFamily: 'Microgramma',
                                      fontSize: 8,
                                      color: Color(0xFFAAAAAA),
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '₹${offer['currentPrice'].toInt()}',
                                    style: const TextStyle(
                                      fontFamily: 'Microgramma',
                                      fontSize: 10,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF00392F),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (isInCart) ...[
                        Builder(builder: (context) {
                          final item = cartState.items[offerItemIndex];
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              GestureDetector(
                                onTap: () => cartNotifier.decrementQuantity(item.id),
                                child: Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8FCEB),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: const Color(0xFF8CE99A)),
                                  ),
                                  child: const Icon(Icons.remove, size: 14, color: Color(0xFF00392F)),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 5.0),
                                child: Text(
                                  '${item.quantity}',
                                  style: const TextStyle(
                                    fontFamily: 'Microgramma',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF00392F),
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => cartNotifier.incrementQuantity(item.id),
                                child: Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8FCEB),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: const Color(0xFF8CE99A)),
                                  ),
                                  child: const Icon(Icons.add, size: 14, color: Color(0xFF00392F)),
                                ),
                              ),
                            ],
                          );
                        }),
                      ] else ...[
                        GestureDetector(
                          onTap: () {
                            cartNotifier.addItem(CartItem(
                              id: offer['id'],
                              name: offer['name'],
                              brand: offer['brand'],
                              originalPrice: offer['originalPrice'],
                              currentPrice: offer['currentPrice'],
                              imageUrl: offer['imageUrl'],
                            ));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Offer added to cart!'), duration: Duration(seconds: 1)),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFF00392F)),
                            ),
                            child: const Text(
                              'ADD',
                              style: TextStyle(
                                fontFamily: 'Microgramma',
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF00392F),
                              ),
                            ),
                          ),
                        ),
                      ],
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
    if (cartState.appliedCoupon != null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFEEEEEE)),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2)),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Color(0xFF00392F),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.percent, size: 12, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '"${cartState.appliedCoupon}" applied',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Microgramma',
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF00392F),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          cartState.appliedCoupon == 'FREEDELIVERY' 
                              ? 'Get your delivery fee waived off' 
                              : 'Discount applied to your order',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Microgramma',
                            fontSize: 8,
                            color: Color(0xFFAAAAAA),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  cartState.appliedCoupon == 'FREEDELIVERY' ? '-₹35' : '-₹50',
                  style: const TextStyle(
                    fontFamily: 'Microgramma',
                    fontSize: 10,
                    color: Color(0xFF00392F),
                  ),
                ),
                const SizedBox(height: 4),
                GestureDetector(
                  onTap: () {
                    cartNotifier.removeCoupon();
                  },
                  child: const Text(
                    'Remove',
                    style: TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF00392F),
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    } else {
      return GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CouponScreen()),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFE8FCEB),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF8CE99A)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.local_offer_outlined, size: 16, color: Color(0xFF00392F)),
                  SizedBox(width: 12),
                  Text(
                    'Apply Coupon',
                    style: TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF00392F),
                    ),
                  ),
                ],
              ),
              const Icon(Icons.arrow_forward_ios, size: 12, color: Color(0xFF00392F)),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildPaymentSummary(CartState cartState, CartNotifier cartNotifier) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEEEE)),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                _isPaymentSummaryExpanded = !_isPaymentSummaryExpanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Payment Summary',
                    style: TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF00392F),
                    ),
                  ),
                  Icon(
                    _isPaymentSummaryExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: const Color(0xFF00392F),
                  ),
                ],
              ),
            ),
          ),
          if (_isPaymentSummaryExpanded) ...[
            const Divider(color: Color(0xFFEEEEEE), height: 1),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildSummaryRow('Total MRP', '₹${cartNotifier.totalMRP.toStringAsFixed(0)}', true),
                  const SizedBox(height: 12),
                  _buildSummaryRow('Discount On MRP', '-₹${cartNotifier.totalDiscount.toStringAsFixed(2)}', false),
                  const SizedBox(height: 12),
                  _buildSummaryRow('GST (Tax)', '₹${cartNotifier.gstAmount.toStringAsFixed(2)}', false),
                  const SizedBox(height: 12),
                  _buildSummaryRow('Shipping Charges', '₹${cartNotifier.deliveryCharges.toStringAsFixed(2)}', false),
                  const SizedBox(height: 12),
                  _buildSummaryRow('Platform Fee', '₹${cartNotifier.handlingCharges.toStringAsFixed(2)}', false),
                  if (cartState.appliedCoupon != null) ...[
                    const SizedBox(height: 12),
                    _buildSummaryRow('Discount (${cartState.appliedCoupon})', '-₹${cartNotifier.discountFreeDelivery.toStringAsFixed(2)}', false),
                  ],
                  const SizedBox(height: 16),
                  const Divider(color: Color(0xFFEEEEEE), height: 1),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Grand Total',
                        style: TextStyle(
                          fontFamily: 'Microgramma',
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF00392F),
                        ),
                      ),
                      Text(
                        '₹${cartNotifier.grandTotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontFamily: 'Microgramma',
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF00392F),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, bool isBoldValue) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Microgramma',
              fontSize: 10,
              color: Color(0xFF757575),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 10,
            fontWeight: isBoldValue ? FontWeight.w900 : FontWeight.normal,
            color: const Color(0xFF555555),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomCheckoutButton(CartState cartState, CartNotifier cartNotifier) {
    final hasAddress = cartState.selectedAddress != null;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: Color(0xFFEEEEEE))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Container(
            width: double.infinity,
        height: 50,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1A817F), Color(0xFF59D0B5)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(25),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(25),
            onTap: () async {
              if (hasAddress) {
                _showAddressConfirmationBottomSheet(cartState, cartNotifier);
              } else {
                // Go to Location Map Screen
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CartLocationMapScreen()),
                );
              }
            },
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  hasAddress ? 'Proceed to Payment (₹${cartNotifier.grandTotal.toStringAsFixed(0)})' : 'Add/Select Address',
                  style: const TextStyle(
                    fontFamily: 'Microgramma',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      ),
      ),
    );
  }

  void _showAddressConfirmationBottomSheet(CartState cartState, CartNotifier cartNotifier) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Consumer(
          builder: (context, ref, _) {
            final liveCartState = ref.watch(cartProvider);
            final addresses = liveCartState.savedAddresses.isNotEmpty
                ? liveCartState.savedAddresses
                : (liveCartState.selectedAddress != null ? [liveCartState.selectedAddress!] : <Map<String, dynamic>>[]);
            final currentSelected = liveCartState.selectedAddress;

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Confirm Delivery Address',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Microgramma',
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF00392F),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 20, color: Color(0xFF555555)),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.35,
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: addresses.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final addr = addresses[index];
                          final isSelected = currentSelected != null &&
                              (currentSelected['fullAddress'] == addr['fullAddress'] &&
                               currentSelected['houseNo'] == addr['houseNo']);
                          final fullDetails = [
                            if (addr['houseNo'] != null && addr['houseNo'].toString().trim().isNotEmpty) addr['houseNo'],
                            if (addr['landmark'] != null && addr['landmark'].toString().trim().isNotEmpty) addr['landmark'],
                            if (addr['fullAddress'] != null && addr['fullAddress'].toString().trim().isNotEmpty) addr['fullAddress'],
                          ].join(', ');

                          return GestureDetector(
                            onTap: () {
                              ref.read(cartProvider.notifier).selectAddress(addr);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFFE8FCEB) : const Color(0xFFF9F9F9),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected ? const Color(0xFF00392F) : const Color(0xFFEEEEEE),
                                  width: isSelected ? 1.5 : 1,
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    isSelected ? Icons.check_circle : Icons.location_on,
                                    color: const Color(0xFF00392F),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${addr['name'] ?? addr['label'] ?? 'Home'}',
                                          style: const TextStyle(
                                            fontFamily: 'Microgramma',
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF00392F),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          fullDetails.isNotEmpty ? fullDetails : (addr['city'] ?? 'Saved Address'),
                                          style: const TextStyle(
                                            fontFamily: 'Microgramma',
                                            fontSize: 12,
                                            color: Color(0xFF555555),
                                            height: 1.4,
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
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1A817F), Color(0xFF59D0B5)],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context); // close sheet
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CartPaymentGatewayScreen(amount: cartNotifier.grandTotal),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          child: const Text(
                            'Continue with this address',
                            style: TextStyle(
                              fontFamily: 'Microgramma',
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(context); // close sheet
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const CartLocationMapScreen()),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFF074139)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: const Text(
                          'Add Another Address',
                          style: TextStyle(
                            fontFamily: 'Microgramma',
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF074139),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
