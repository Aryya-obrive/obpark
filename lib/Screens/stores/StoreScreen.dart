import 'CartLocationMapScreen.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ob_park/widgets/liquid_glass_bottom_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ob_park/widgets/obpark_loader.dart';
import '../../data/models/store_models.dart';
import '../../providers/cart_provider.dart';
import '../../providers/store_provider.dart';
import 'CartScreen.dart';
import 'ProductDetailScreen.dart';
import '../../services/store_location_mismatch_service.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class StoreScreen extends ConsumerStatefulWidget {
  final VoidCallback? onBackPressed;
  const StoreScreen({super.key, this.onBackPressed});

  @override
  ConsumerState<StoreScreen> createState() => StoreScreenState();
}

class StoreScreenState extends ConsumerState<StoreScreen> {
  int _selectedPriceFilterIndex = 0;
  final List<String> _priceFilters = ['All', 'Under ₹199', 'Under ₹499', 'Under ₹999', 'Under ₹1999'];
  String _searchQuery = '';
  String? _selectedCategorySlug;
  final TextEditingController _searchController = TextEditingController();
  
  Timer? _flashSaleTimer;
  Duration _flashSaleDuration = const Duration(hours: 4, minutes: 22, seconds: 15);

  bool get isFilterActive =>
      _selectedCategorySlug != null ||
      _searchQuery.isNotEmpty ||
      _selectedPriceFilterIndex != 0;

  void clearFilters() {
    if (isFilterActive) {
      setState(() {
        _selectedCategorySlug = null;
        _searchQuery = '';
        _searchController.clear();
        _selectedPriceFilterIndex = 0;
      });
    }
  }

  void refreshStore() {
    final filter = ProductFilter(
      categorySlug: _selectedCategorySlug,
      search: _searchQuery.isNotEmpty ? _searchQuery : null,
      limit: 100,
    );
    ref.invalidate(categoriesProvider);
    ref.invalidate(featuredProductsProvider);
    ref.invalidate(productsProvider(filter));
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
    _startFlashSaleTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(categoriesProvider);
      ref.invalidate(featuredProductsProvider);
      ref.invalidate(productsProvider(const ProductFilter(limit: 100)));
      StoreLocationMismatchService.checkLocationMismatch(context, ref);
    });
  }

  @override
  void dispose() {
    _flashSaleTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _startFlashSaleTimer() {
    _flashSaleTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_flashSaleDuration.inSeconds > 0) {
        setState(() {
          _flashSaleDuration = _flashSaleDuration - const Duration(seconds: 1);
        });
      } else {
        timer.cancel();
      }
    });
  }
  
  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(d.inHours);
    final minutes = twoDigits(d.inMinutes.remainder(60));
    final seconds = twoDigits(d.inSeconds.remainder(60));
    return "$hours : $minutes : $seconds";
  }

  @override
  Widget build(BuildContext context) {
    final cartState = ref.watch(cartProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final featuredAsync = ref.watch(featuredProductsProvider);
    
    final filter = ProductFilter(
      categorySlug: _selectedCategorySlug,
      search: _searchQuery.isNotEmpty ? _searchQuery : null,
      limit: 100,
    );
    final productsAsync = ref.watch(productsProvider(filter));
    
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBackPress();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
        bottom: false,
        child: Column(
            children: [
              _buildTopBar(cartState),
              _buildSearchBar(),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(categoriesProvider);
                    ref.invalidate(featuredProductsProvider);
                    ref.invalidate(productsProvider(filter));
                    await ref.read(productsProvider(filter).future);
                  },
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_searchQuery.isEmpty && _selectedCategorySlug == null) ...[
                              _buildCategoriesRow(categoriesAsync),
                              _buildFlashSaleBanner(),
                              _buildFeaturedProductCard(cartState, featuredAsync),
                              _buildPromoBanner(),
                              _buildSectionHeader('TRENDING CATEGORIES!'),
                              _buildTrendingCategoriesGrid(categoriesAsync),
                              _buildShopBanner(),
                            ],
                            if (_selectedCategorySlug != null)
                              _buildActiveCategoryFilterHeader(),
                            _buildProductsSection(cartState, productsAsync, filter),
                            _buildBrowseByPriceHeader(productsAsync),
                          ],
                        ),
                      ),
                      _buildBrowseByPriceSliver(cartState, productsAsync),
                      SliverToBoxAdapter(
                        child: SizedBox(
                          height: MediaQuery.of(context).padding.bottom + 96,
                        ),
                      ), // Clearance for floating Liquid Glass navbar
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

  Widget _buildActiveCategoryFilterHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Text(
        'Category: ${_selectedCategorySlug?.replaceAll('-', ' ').toUpperCase()}',
        style: const TextStyle(
          fontFamily: 'HelveticaNeue',
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildAddOrQuantityButton(CartItem item, CartState cartState) {
    final index = cartState.items.indexWhere((e) => e.id == item.id);
    if (index != -1) {
      final cartItem = cartState.items[index];
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () => ref.read(cartProvider.notifier).decrementQuantity(item.id),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.secondarySurface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(Icons.remove, size: 16, color: AppColors.brandContrast),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6.0),
            child: Text(
              '${cartItem.quantity}',
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => ref.read(cartProvider.notifier).incrementQuantity(item.id),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.secondarySurface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(Icons.add, size: 16, color: AppColors.brandContrast),
            ),
          ),
        ],
      );
    }

    return GestureDetector(
      onTap: () {
        ref.read(cartProvider.notifier).addItem(item);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Added ${item.name} to cart!'), duration: const Duration(seconds: 1)),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.brandContrast),
        ),
        child: const Text(
          'ADD',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  void _showEditAddressDialog(BuildContext context, Map<String, dynamic> addr) {
    String selectedType = addr['type'] ?? addr['label'] ?? 'Home';
    final houseNoController = TextEditingController(text: addr['houseNo'] ?? '');
    final landmarkController = TextEditingController(text: addr['landmark'] ?? '');
    final fullAddressController = TextEditingController(
      text: addr['fullAddress'] ?? addr['address'] ?? '',
    );
    final nameController = TextEditingController(text: addr['name'] ?? '');
    final contactController = TextEditingController(text: addr['contact'] ?? '');

    showLiquidGlassBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Edit Saved Address',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Save As',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: ['Home', 'Office', 'Other'].map((type) {
                        final isSelected = selectedType.toUpperCase() == type.toUpperCase();
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(type),
                            selected: isSelected,
                            selectedColor: AppColors.brandPrimary,
                            labelStyle: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 12,
                              color: isSelected ? AppColors.brandContrast : AppColors.textPrimary,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                            backgroundColor: Colors.white,
                            side: BorderSide(
                              color: isSelected ? AppColors.brandPrimary : Colors.grey.shade300,
                            ),
                            onSelected: (val) {
                              if (val) {
                                setSheetState(() => selectedType = type);
                              }
                            },
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: houseNoController,
                      decoration: InputDecoration(
                        labelText: 'House no. / Building / Floor',
                        labelStyle: const TextStyle(fontFamily: 'HelveticaNeue', fontSize: 11),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                      style: const TextStyle(fontFamily: 'HelveticaNeue', fontSize: 12),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: landmarkController,
                      decoration: InputDecoration(
                        labelText: 'Landmark (Optional)',
                        labelStyle: const TextStyle(fontFamily: 'HelveticaNeue', fontSize: 11),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                      style: const TextStyle(fontFamily: 'HelveticaNeue', fontSize: 12),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: fullAddressController,
                      decoration: InputDecoration(
                        labelText: 'Full Address',
                        labelStyle: const TextStyle(fontFamily: 'HelveticaNeue', fontSize: 11),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                      maxLines: 2,
                      style: const TextStyle(fontFamily: 'HelveticaNeue', fontSize: 12),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: nameController,
                            decoration: InputDecoration(
                              labelText: 'Receiver Name',
                              labelStyle: const TextStyle(fontFamily: 'HelveticaNeue', fontSize: 11),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            ),
                            style: const TextStyle(fontFamily: 'HelveticaNeue', fontSize: 12),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: contactController,
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(
                              labelText: 'Contact Number',
                              labelStyle: const TextStyle(fontFamily: 'HelveticaNeue', fontSize: 11),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            ),
                            style: const TextStyle(fontFamily: 'HelveticaNeue', fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.brandPrimary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                        ),
                        onPressed: () {
                          final addrText = fullAddressController.text.trim();
                          if (addrText.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please enter an address')),
                            );
                            return;
                          }

                          final updated = {
                            if (addr['id'] != null) 'id': addr['id'],
                            'houseNo': houseNoController.text.trim(),
                            'landmark': landmarkController.text.trim(),
                            'name': nameController.text.trim().isNotEmpty ? nameController.text.trim() : selectedType,
                            'contact': contactController.text.trim(),
                            'type': selectedType,
                            'fullAddress': addrText,
                            'address': addrText,
                            'city': addrText.contains(',') ? addrText.split(',').last.trim() : 'City',
                            'label': selectedType,
                          };

                          ref.read(cartProvider.notifier).updateSavedAddress(addr, updated);
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Address updated successfully'), duration: Duration(seconds: 1)),
                          );
                        },
                        child: const Text(
                          'Save Changes',
                          style: TextStyle(fontFamily: 'HelveticaNeue', color: AppColors.brandContrast, fontSize: 13, fontWeight: FontWeight.bold),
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

  void _confirmDeleteAddress(BuildContext context, Map<String, dynamic> addr) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Delete Address',
            style: TextStyle(fontFamily: 'HelveticaNeue', fontSize: 16, color: AppColors.textPrimary, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Are you sure you want to remove this saved address?',
            style: TextStyle(fontFamily: 'HelveticaNeue', fontSize: 12, color: AppColors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              onPressed: () {
                Navigator.pop(ctx);
                ref.read(cartProvider.notifier).removeSavedAddress(addr);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Address deleted'), duration: Duration(seconds: 1)),
                );
              },
              child: const Text('Delete', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _showAddressSelectionBottomSheet(CartState cartState) {
    final addresses = cartState.savedAddresses.isNotEmpty
        ? cartState.savedAddresses
        : (cartState.selectedAddress != null ? [cartState.selectedAddress!] : <Map<String, dynamic>>[]);

    if (addresses.isEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const CartLocationMapScreen()),
      );
      return;
    }

    showLiquidGlassBottomSheet(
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
            final liveAddresses = liveCartState.savedAddresses.isNotEmpty
                ? liveCartState.savedAddresses
                : (liveCartState.selectedAddress != null ? [liveCartState.selectedAddress!] : <Map<String, dynamic>>[]);
            final currentSelected = liveCartState.selectedAddress;

            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Select Delivery Location',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 20, color: AppColors.textSecondary),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.45,
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: liveAddresses.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final addr = liveAddresses[index];
                          final isSelected = currentSelected != null &&
                              (currentSelected['fullAddress'] == addr['fullAddress'] &&
                               currentSelected['houseNo'] == addr['houseNo']);
                          final type = (addr['type'] ?? addr['label'] ?? 'Home').toString().toUpperCase();
                          final icon = type == 'OFFICE' || type == 'WORK'
                              ? Icons.business_outlined
                              : (type == 'HOME' ? Icons.home_outlined : Icons.location_on_outlined);

                          final fullDetails = [
                            if (addr['houseNo'] != null && addr['houseNo'].toString().trim().isNotEmpty) addr['houseNo'],
                            if (addr['landmark'] != null && addr['landmark'].toString().trim().isNotEmpty) addr['landmark'],
                            if (addr['fullAddress'] != null && addr['fullAddress'].toString().trim().isNotEmpty) addr['fullAddress'],
                          ].join(', ');

                          return GestureDetector(
                            onTap: () {
                              ref.read(cartProvider.notifier).selectAddress(addr);
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Delivering to ${addr['label'] ?? addr['type'] ?? 'selected address'}'),
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.secondarySurface : AppColors.background,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isSelected ? AppColors.brandContrast : AppColors.border,
                                  width: isSelected ? 1.5 : 1,
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: isSelected ? AppColors.brandContrast : Colors.white,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: AppColors.border),
                                    ),
                                    child: Icon(
                                      icon,
                                      size: 16,
                                      color: isSelected ? AppColors.brandContrast : AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              addr['label'] ?? addr['type'] ?? 'Home',
                                              style: const TextStyle(
                                                fontFamily: 'HelveticaNeue',
                                                fontSize: 13,
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                            if (isSelected) ...[
                                              const SizedBox(width: 8),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: AppColors.brandPrimary,
                                                  borderRadius: BorderRadius.circular(8),
                                                ),
                                                child: const Text(
                                                  'SELECTED',
                                                  style: TextStyle(
                                                    fontFamily: 'HelveticaNeue',
                                                    fontSize: 8,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors.brandContrast,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          fullDetails.isNotEmpty ? fullDetails : (addr['city'] ?? 'Saved Address'),
                                          style: const TextStyle(
                                            fontFamily: 'HelveticaNeue',
                                            fontSize: 11,
                                            color: AppColors.textSecondary,
                                            height: 1.3,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        if (addr['contact'] != null && addr['contact'].toString().trim().isNotEmpty) ...[
                                          const SizedBox(height: 2),
                                          Text(
                                            '${addr['name'] ?? ''} • ${addr['contact']}',
                                            style: const TextStyle(
                                              fontFamily: 'HelveticaNeue',
                                              fontSize: 10,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  Column(
                                    children: [
                                      if (isSelected)
                                        const Padding(
                                          padding: EdgeInsets.only(bottom: 4),
                                          child: Icon(Icons.check_circle, color: AppColors.brandContrast, size: 18),
                                        ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.edit_outlined, color: AppColors.brandContrast, size: 18),
                                            constraints: const BoxConstraints(),
                                            padding: const EdgeInsets.all(4),
                                            tooltip: 'Edit Address',
                                            onPressed: () => _showEditAddressDialog(context, addr),
                                          ),
                                          const SizedBox(width: 4),
                                          IconButton(
                                            icon: Icon(Icons.delete_outline, color: Colors.red.shade400, size: 18),
                                            constraints: const BoxConstraints(),
                                            padding: const EdgeInsets.all(4),
                                            tooltip: 'Delete Address',
                                            onPressed: () => _confirmDeleteAddress(context, addr),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(context); // close sheet
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const CartLocationMapScreen()),
                          );
                        },
                        icon: const Icon(Icons.add, size: 16, color: AppColors.brandContrast),
                        label: const Text(
                          'Add New Address',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.brandContrast, width: 1.2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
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

  Widget _buildTopBar(CartState cartState) {
    String addressLabel = 'Select Location...';
    if (cartState.selectedAddress != null) {
      addressLabel = cartState.selectedAddress!['label'] ?? cartState.selectedAddress!['address'] ?? cartState.selectedAddress!['city'] ?? 'Selected Location';
      if (addressLabel.length > 15) {
        addressLabel = '${addressLabel.substring(0, 15)}...';
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CustomBackButton(onPressed: _handleBackPress),
          GestureDetector(
            onTap: () {
              _showAddressSelectionBottomSheet(cartState);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.brandContrast),
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_on, size: 14, color: AppColors.brandContrast),
                  const SizedBox(width: 4),
                  Text(
                    addressLabel,
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CartScreen()),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.shopping_cart_outlined, size: 18, color: AppColors.brandContrast),
                  if (cartState.items.isNotEmpty)
                    Positioned(
                      right: -4,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.error,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${cartState.itemCount}',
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
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.border),
        ),
        child: TextField(
          controller: _searchController,
          onChanged: (value) {
            setState(() {
              _searchQuery = value;
            });
          },
          decoration: InputDecoration(
            hintText: 'What you are looking for...',
            hintStyle: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            disabledBorder: InputBorder.none,
            filled: false,
            icon: const Icon(Icons.search, color: AppColors.textSecondary, size: 20),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 18, color: AppColors.textSecondary),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {
                        _searchQuery = '';
                      });
                    },
                  )
                : const Icon(Icons.camera_alt_outlined, color: AppColors.border, size: 20),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoriesRow(AsyncValue<List<StoreCategoryDto>> categoriesAsync) {
    return categoriesAsync.when(
      data: (categories) {
        if (categories.isEmpty) return const SizedBox.shrink();
        return SizedBox(
          height: 105,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final cat = categories[index];
              final isSelected = _selectedCategorySlug == cat.slug;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedCategorySlug = isSelected ? null : cat.slug;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 55,
                        height: 55,
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.brandPrimary : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? AppColors.brandPrimary : AppColors.border,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            _getCategoryIcon(cat.slug),
                            color: isSelected ? AppColors.brandContrast : AppColors.textPrimary,
                            size: 26,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        width: 65,
                        child: Text(
                          cat.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 8,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
      loading: () => SizedBox(
        height: 100,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          itemCount: 5,
          separatorBuilder: (_, __) => const SizedBox(width: 14),
          itemBuilder: (_, __) => const Column(
            children: [
              ObparkShimmerBox(width: 56, height: 56, borderRadius: 28),
              SizedBox(height: 6),
              ObparkShimmerBox(width: 48, height: 10, borderRadius: 4),
            ],
          ),
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  IconData _getCategoryIcon(String slug) {
    if (slug.contains('clean') || slug.contains('detail')) return Icons.cleaning_services;
    if (slug.contains('perfume') || slug.contains('fresh')) return Icons.air;
    if (slug.contains('electronic') || slug.contains('gadget')) return Icons.devices;
    if (slug.contains('emergency') || slug.contains('safety')) return Icons.shield;
    if (slug.contains('travel') || slug.contains('road')) return Icons.backpack;
    if (slug.contains('ev')) return Icons.electric_car;
    if (slug.contains('bike')) return Icons.two_wheeler;
    if (slug.contains('gift')) return Icons.card_giftcard;
    return Icons.directions_car;
  }

  Widget _buildFlashSaleBanner() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          color: const Color(0xFF2E5E60),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.flash_on, color: Colors.yellow, size: 20),
            const SizedBox(width: 4),
            const Text(
              'FLASH SALE',
              style: TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 18,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 16),
            Text(
              'ENDS IN  ${_formatDuration(_flashSaleDuration)}',
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 10,
                color: Colors.white,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedProductCard(CartState cartState, AsyncValue<List<StoreProductDto>> featuredAsync) {
    return featuredAsync.when(
      data: (featured) {
        if (featured.isEmpty) return const SizedBox.shrink();
        final prod = featured.first;
        final item = CartItem.fromProduct(prod);

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProductDetailScreen(product: prod),
                ),
              );
            },
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Image
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    child: Container(
                      height: 180,
                      width: double.infinity,
                      color: Colors.white,
                      child: prod.fullImageUrl.isNotEmpty
                          ? Image.network(
                              prod.fullImageUrl,
                              fit: BoxFit.contain,
                              cacheWidth: 480,
                              filterQuality: FilterQuality.medium,
                              errorBuilder: (_, __, ___) => const Icon(Icons.image_outlined, size: 50, color: AppColors.border),
                            )
                          : const Icon(Icons.image_outlined, size: 50, color: AppColors.border),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.secondarySurface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.brandContrast.withValues(alpha: 0.35)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star, size: 12, color: AppColors.brandContrast),
                              const SizedBox(width: 4),
                              Text(
                                '${prod.productRating} ★ FEATURED',
                                style: const TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 8,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          prod.productHeading,
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '₹${prod.productCost.toInt()}',
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '₹${(prod.productCost * 1.25).toInt()}',
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              ],
                            ),
                            _buildAddOrQuantityButton(item, cartState),
                          ],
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
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildPromoBanner() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.brandPrimary,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Free Delivery with FREEDELIVERY',
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: AppColors.brandContrast,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'APPLY AT CHECKOUT',
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 8,
                    color: Color(0xFF88A8A2),
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'SAVE100',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 8,
                  fontWeight: FontWeight.w900,
                  color: AppColors.brandContrast,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: 'HelveticaNeue',
          fontSize: 14,
          fontWeight: FontWeight.w900,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildTrendingCategoriesGrid(AsyncValue<List<StoreCategoryDto>> categoriesAsync) {
    return categoriesAsync.when(
      data: (categories) {
        if (categories.isEmpty) return const SizedBox.shrink();
        final displayCats = categories;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.85,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: displayCats.length,
            itemBuilder: (context, index) {
              final cat = displayCats[index];
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedCategorySlug = cat.slug;
                  });
                },
                child: Column(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Center(
                          child: Icon(
                            _getCategoryIcon(cat.slug),
                            size: 32,
                            color: AppColors.brandContrast,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      cat.name.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 8,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildShopBanner() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        height: 80,
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFF1E2F2D),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Obpark Car Shop',
              style: TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'PREMIUM CAR ACCESSORIES & ESSENTIALS',
              style: TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 9,
                color: Color(0xFF88A8A2),
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductsSection(
    CartState cartState,
    AsyncValue<List<StoreProductDto>> productsAsync,
    ProductFilter filter,
  ) {
    void refreshStore() {
      ref.invalidate(categoriesProvider);
      ref.invalidate(featuredProductsProvider);
      ref.invalidate(productsProvider(filter));
    }

    return productsAsync.when(
      data: (products) {
        if (products.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Center(
              child: Column(
                children: [
                  const Text(
                    'No products found.',
                    style: TextStyle(fontFamily: 'HelveticaNeue', color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: isFilterActive ? clearFilters : refreshStore,
                    icon: Icon(
                      isFilterActive ? Icons.filter_alt_off : Icons.refresh,
                      size: 16,
                      color: AppColors.brandPrimary,
                    ),
                    label: Text(
                      isFilterActive ? 'Clear Filters' : 'Retry',
                      style: const TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 12,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final displayList = products;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                'FEATURED COLLECTION',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 240,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: displayList.length,
                itemBuilder: (context, index) {
                  final prod = displayList[index];
                  final item = CartItem.fromProduct(prod);

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6.0),
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ProductDetailScreen(product: prod),
                          ),
                        );
                      },
                      child: Container(
                        width: 160,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                              child: Container(
                                height: 120,
                                width: double.infinity,
                                color: Colors.white,
                                child: prod.fullImageUrl.isNotEmpty
                                    ? Image.network(
                                        prod.fullImageUrl,
                                        fit: BoxFit.contain,
                                        cacheWidth: 320,
                                        filterQuality: FilterQuality.medium,
                                        errorBuilder: (_, __, ___) => const Icon(Icons.image_outlined, size: 40, color: AppColors.border),
                                      )
                                    : const Icon(Icons.image_outlined, size: 40, color: AppColors.border),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(10.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    prod.productName.isNotEmpty ? prod.productName : prod.productHeading,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    prod.categoryName ?? 'Accessories',
                                    maxLines: 1,
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 8,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Flexible(
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            '₹${prod.productCost.toInt()}',
                                            style: const TextStyle(
                                              fontFamily: 'HelveticaNeue',
                                              fontSize: 13,
                                              fontWeight: FontWeight.w900,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      _buildAddOrQuantityButton(item, cartState),
                                    ],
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
      loading: () => SizedBox(
        height: 240,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: 3,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, __) => const ObparkShimmerBox(
            width: 160,
            height: 240,
            borderRadius: 12,
          ),
        ),
      ),
      error: (err, _) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8F6),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.red.shade100),
          ),
          child: Column(
            children: [
              const Icon(Icons.store_mall_directory_outlined, size: 32, color: AppColors.brandContrast),
              const SizedBox(height: 8),
              const Text(
                'Could not load store products',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                err.toString().replaceFirst('Exception: ', ''),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: refreshStore,
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text(
                  'Retry',
                  style: TextStyle(fontFamily: 'HelveticaNeue', fontSize: 12),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandPrimary,
                  foregroundColor: AppColors.brandContrast,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<StoreProductDto> _filterProductsByPrice(List<StoreProductDto> products) {
    double maxPrice = double.infinity;
    if (_selectedPriceFilterIndex == 1) {
      maxPrice = 199;
    } else if (_selectedPriceFilterIndex == 2) {
      maxPrice = 499;
    } else if (_selectedPriceFilterIndex == 3) {
      maxPrice = 999;
    } else if (_selectedPriceFilterIndex == 4) {
      maxPrice = 1999;
    }
    return products.where((p) => p.productCost <= maxPrice).toList();
  }

  Widget _buildBrowseByPriceHeader(AsyncValue<List<StoreProductDto>> productsAsync) {
    return productsAsync.when(
      data: (products) {
        if (products.isEmpty) return const SizedBox.shrink();
        final filtered = _filterProductsByPrice(products);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('BROWSE ALL PRODUCTS (${filtered.length})'),
            // Price Filter Chips
            SizedBox(
              height: 38,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _priceFilters.length,
                itemBuilder: (context, index) {
                  final isSelected = _selectedPriceFilterIndex == index;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedPriceFilterIndex = index),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.brandPrimary : AppColors.background,
                        borderRadius: BorderRadius.circular(19),
                      ),
                      child: Center(
                        child: Text(
                          _priceFilters[index],
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isSelected ? AppColors.brandContrast : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildBrowseByPriceSliver(CartState cartState, AsyncValue<List<StoreProductDto>> productsAsync) {
    return productsAsync.when(
      data: (products) {
        if (products.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());
        final filtered = _filterProductsByPrice(products);

        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList.builder(
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final prod = filtered[index];
              final item = CartItem.fromProduct(prod);

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProductDetailScreen(product: prod),
                    ),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: 60,
                          height: 60,
                          color: Colors.white,
                          child: prod.fullImageUrl.isNotEmpty
                              ? Image.network(
                                  prod.fullImageUrl,
                                  fit: BoxFit.contain,
                                  cacheWidth: 200,
                                  filterQuality: FilterQuality.medium,
                                  errorBuilder: (_, __, ___) => const Icon(Icons.image_outlined, color: AppColors.border),
                                )
                              : const Icon(Icons.image_outlined, color: AppColors.border),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              prod.productName.isNotEmpty ? prod.productName : prod.productHeading,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              prod.categoryName ?? 'Obpark Store',
                              style: const TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 10,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Text(
                                  '₹${(prod.productCost * 1.25).toInt()}',
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 10,
                                    color: AppColors.textSecondary,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '₹${prod.productCost.toInt()}',
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      _buildAddOrQuantityButton(item, cartState),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
      loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
      error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
    );
  }
}
