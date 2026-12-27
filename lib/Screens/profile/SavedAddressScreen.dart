import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:ob_park/widgets/liquid_glass_bottom_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/customer_garage_service.dart';
import '../../providers/cart_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/store_location_mismatch_service.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';

class SavedAddressScreen extends ConsumerStatefulWidget {
  const SavedAddressScreen({super.key});

  @override
  ConsumerState<SavedAddressScreen> createState() => _SavedAddressScreenState();
}

class _SavedAddressScreenState extends ConsumerState<SavedAddressScreen> {
  final CustomerGarageService _garageService = CustomerGarageService();
  final GlobalKey _addFabKey = GlobalKey();
  bool _isFabExpanded = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(_loadRemoteAddresses);
  }

  Future<void> _loadRemoteAddresses() async {
    if (!mounted) return;
    try {
      final remote = await _garageService.getAddresses();
      if (!mounted) return;
      final cartNotifier = ref.read(cartProvider.notifier);
      for (final dto in remote) {
        final uiMap = dto.toUiMap();
        if (dto.isDefault) {
          cartNotifier.setAddress(uiMap);
        } else {
          final exists = ref.read(cartProvider).savedAddresses.any(
                (a) => a['id'] == dto.id,
              );
          if (!exists) {
            cartNotifier.setAddress(uiMap);
          }
        }
      }
    } catch (_) {
      // Fall back silently to locally persisted addresses if offline
    }
  }

  void _showAddressDialog({Map<String, dynamic>? existingAddress}) {
    final isEditing = existingAddress != null;
    if (isEditing) {
      showLiquidGlassBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (sheetCtx) => _buildAddressForm(
          sheetCtx,
          existingAddress: existingAddress,
        ),
      );
      return;
    }

    // True container morph: the Add Address button itself expands into the menu
    final screenSize = MediaQuery.of(context).size;
    Rect fabRect = Rect.fromLTWH(
      screenSize.width - 168,
      screenSize.height - 84,
      152,
      56,
    );
    final renderObj = _addFabKey.currentContext?.findRenderObject();
    if (renderObj is RenderBox && renderObj.hasSize) {
      final topLeft = renderObj.localToGlobal(Offset.zero);
      fabRect = topLeft & renderObj.size;
    }

    setState(() => _isFabExpanded = true);

    Navigator.of(context)
        .push(
      PageRouteBuilder<void>(
        opaque: false,
        barrierDismissible: true,
        barrierColor: const Color(0xFF263431).withValues(alpha: 0.16),
        transitionDuration: const Duration(milliseconds: 380),
        reverseTransitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (routeCtx, animation, secondaryAnimation) {
          final mq = MediaQuery.of(routeCtx);
          final bottomInset = mq.viewInsets.bottom;
          final safeBottom = mq.padding.bottom;
          final safeTop = mq.padding.top;
          final targetBottom = bottomInset > 0 ? bottomInset + 10 : safeBottom + 14;
          final maxCardHeight = (mq.size.height - targetBottom - safeTop - 24).clamp(320.0, 620.0);
          final targetRect = Rect.fromLTRB(
            14,
            mq.size.height - targetBottom - maxCardHeight,
            mq.size.width - 14,
            mq.size.height - targetBottom,
          );

          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );

          return AnimatedBuilder(
            animation: curved,
            builder: (context, child) {
              final t = curved.value;
              final rect = Rect.lerp(fabRect, targetRect, t)!;
              final easeT = Curves.easeOut.transform(t);
              final gradTop = Color.lerp(
                AppColors.brandPrimary,
                Colors.white.withValues(alpha: 0.46),
                easeT,
              )!;
              final gradMid = Color.lerp(
                AppColors.brandPrimary,
                Colors.white.withValues(alpha: 0.24),
                easeT,
              )!;
              final gradBottom = Color.lerp(
                AppColors.brandPrimary,
                const Color(0xFFF2F5F3).withValues(alpha: 0.36),
                easeT,
              )!;
              final borderColor = Color.lerp(
                Colors.white.withValues(alpha: 0.94),
                Colors.white.withValues(alpha: 0.78),
                easeT,
              )!;
              final fabLabelOpacity = (1.0 - t * 4.5).clamp(0.0, 1.0);
              final formOpacity = ((t - 0.28) / 0.65).clamp(0.0, 1.0);

              return Stack(
                children: [
                  Positioned.fromRect(
                    rect: rect,
                    child: Material(
                      type: MaterialType.transparency,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [gradTop, gradMid, gradBottom],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: borderColor,
                                width: 1.15,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.textPrimary
                                      .withValues(alpha: 0.10),
                                  blurRadius: 22,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Stack(
                            fit: StackFit.expand,
                            children: [
                              if (formOpacity > 0.01)
                                Opacity(
                                  opacity: formOpacity,
                                  child: child,
                                ),
                              if (fabLabelOpacity > 0.01)
                                IgnorePointer(
                                  child: Opacity(
                                    opacity: fabLabelOpacity,
                                    child: const Center(
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.add,
                                            color: AppColors.brandContrast,
                                          ),
                                          SizedBox(width: 8),
                                          Text(
                                            'Add Address',
                                            style: TextStyle(
                                              fontFamily: 'HelveticaNeue',
                                              color: AppColors.brandContrast,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13,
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
                      ),
                    ),
                  ),
                ),
                ],
              );
            },
            child: _buildAddressForm(routeCtx),
          );
        },
        transitionsBuilder: (_, __, ___, child) => child,
      ),
    )
        .whenComplete(() {
      if (mounted) {
        setState(() => _isFabExpanded = false);
      }
    });
  }

  Widget _buildAddressForm(
    BuildContext context, {
    Map<String, dynamic>? existingAddress,
  }) {
    final userState = ref.read(userProvider);
    final isEditing = existingAddress != null;
    String selectedType = existingAddress?['type'] ?? existingAddress?['label'] ?? 'Home';
    final houseNoController = TextEditingController(text: existingAddress?['houseNo'] ?? '');
    final landmarkController = TextEditingController(text: existingAddress?['city'] ?? existingAddress?['landmark'] ?? '');
    final zipController = TextEditingController(text: existingAddress?['zipCode'] ?? '');
    final fullAddressController = TextEditingController(
      text: existingAddress?['streetAddress'] ?? existingAddress?['fullAddress'] ?? existingAddress?['address'] ?? '',
    );
    final nameController = TextEditingController(
      text: existingAddress?['name'] ?? userState.name,
    );
    final contactController = TextEditingController(
      text: existingAddress?['contact'] ?? userState.phoneNumber,
    );

    return StatefulBuilder(
      builder: (context, setSheetState) {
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
                        Text(
                          isEditing ? 'Edit Address' : 'Add New Address',
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            color: AppColors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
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
                              color: isSelected ? AppColors.brandContrast : AppColors.frostedDivider,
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
                    const SizedBox(height: 16),
                    TextField(
                      controller: houseNoController,
                      decoration: InputDecoration(
                        labelText: 'House no. / Building / Floor',
                        labelStyle: const TextStyle(fontFamily: 'HelveticaNeue', fontSize: 13),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      style: const TextStyle(fontFamily: 'HelveticaNeue', fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: landmarkController,
                      decoration: InputDecoration(
                        labelText: 'Landmark (Optional)',
                        labelStyle: const TextStyle(fontFamily: 'HelveticaNeue', fontSize: 13),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      style: const TextStyle(fontFamily: 'HelveticaNeue', fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: fullAddressController,
                      decoration: InputDecoration(
                        labelText: 'Complete Address (Road, Area, City, Pin)',
                        labelStyle: const TextStyle(fontFamily: 'HelveticaNeue', fontSize: 13),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      maxLines: 2,
                      style: const TextStyle(fontFamily: 'HelveticaNeue', fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: zipController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: InputDecoration(
                        counterText: '',
                        labelText: 'PIN Code (6 digits)',
                        labelStyle: const TextStyle(fontFamily: 'HelveticaNeue', fontSize: 13),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      style: const TextStyle(fontFamily: 'HelveticaNeue', fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: nameController,
                            decoration: InputDecoration(
                              labelText: 'Receiver Name',
                              labelStyle: const TextStyle(fontFamily: 'HelveticaNeue', fontSize: 13),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                            style: const TextStyle(fontFamily: 'HelveticaNeue', fontSize: 14),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: contactController,
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(
                              labelText: 'Contact Number',
                              labelStyle: const TextStyle(fontFamily: 'HelveticaNeue', fontSize: 13),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                            style: const TextStyle(fontFamily: 'HelveticaNeue', fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.brandPrimary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                        ),
                        onPressed: () async {
                          final addrText = fullAddressController.text.trim();
                          if (addrText.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please enter an address')),
                            );
                            return;
                          }

                          final cityText = landmarkController.text.trim().isNotEmpty
                              ? landmarkController.text.trim()
                              : (addrText.contains(',')
                                  ? addrText.split(',').last.trim()
                                  : 'City');
                          final zipText = zipController.text.trim();
                          if (zipText.length < 6) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please enter a valid 6-digit ZIP / PIN code')),
                            );
                            return;
                          }
                          final rawPhone = contactController.text
                              .replaceAll(RegExp(r'\D'), '');
                          if (rawPhone.length < 10) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please enter a valid 10-digit phone number')),
                            );
                            return;
                          }
                          final phone10 = rawPhone.substring(rawPhone.length - 10);
                          final fullName = nameController.text.trim().isNotEmpty
                              ? nameController.text.trim()
                              : (userState.name.trim().isNotEmpty ? userState.name.trim() : selectedType);
                          final nameParts = fullName.split(RegExp(r'\s+'));
                          final fName = nameParts.first;
                          final lName = nameParts.length > 1
                              ? nameParts.sublist(1).join(' ')
                              : '-';
                          final emailVal = userState.email.trim();
                          if (emailVal.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please add an email in Profile before saving an address')),
                            );
                            return;
                          }
                          final apiLabel = selectedType.toUpperCase() == 'OFFICE'
                              ? 'WORK'
                              : (selectedType.toUpperCase() == 'OTHER'
                                  ? 'OTHER'
                                  : 'HOME');

                          // Retain existing coordinates if available
                          double? lat;
                          double? lng;
                          if (existingAddress?['latitude'] != null) {
                            lat = double.tryParse(existingAddress!['latitude'].toString());
                          }
                          if (existingAddress?['longitude'] != null) {
                            lng = double.tryParse(existingAddress!['longitude'].toString());
                          }
                          if (lat == null || lng == null || isEditing) {
                            final geocoded = await StoreLocationMismatchService.geocodeAddress(addrText);
                            if (geocoded != null) {
                              lat = geocoded['lat'];
                              lng = geocoded['lng'];
                            }
                          }

                          Map<String, dynamic> savedMap;
                          try {
                            if (isEditing && existingAddress['id'] != null) {
                              final updated = await _garageService.updateAddress(
                                existingAddress['id'].toString(),
                                firstName: fName,
                                lastName: lName,
                                streetAddress: addrText,
                                apartmentSuite: houseNoController.text.trim(),
                                city: cityText,
                                zipCode: zipText,
                                phoneNumber: phone10,
                                email: emailVal,
                                label: apiLabel,
                                type: apiLabel,
                              );
                              savedMap = updated.toUiMap();
                            } else {
                              final created = await _garageService.addAddress(
                                firstName: fName,
                                lastName: lName,
                                streetAddress: addrText,
                                apartmentSuite: houseNoController.text.trim(),
                                city: cityText,
                                zipCode: zipText,
                                phoneNumber: phone10,
                                email: emailVal,
                                label: apiLabel,
                                type: apiLabel,
                                latitude: lat,
                                longitude: lng,
                              );
                              savedMap = created.toUiMap();
                            }
                          } catch (e) {
                            if (!mounted) return;
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              SnackBar(
                                content: Text(e.toString()),
                                backgroundColor: Colors.red.shade700,
                              ),
                            );
                            return;
                          }

                          if (!mounted) return;
                          if (isEditing) {
                            ref
                                .read(cartProvider.notifier)
                                .updateSavedAddress(existingAddress, savedMap);
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              const SnackBar(content: Text('Address updated successfully')),
                            );
                          } else {
                            ref.read(cartProvider.notifier).setAddress(savedMap);
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              const SnackBar(content: Text('Address saved successfully')),
                            );
                          }

                          if (context.mounted) Navigator.pop(context);
                        },
                        child: Text(
                          isEditing ? 'Save Changes' : 'Save Address',
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            color: AppColors.brandContrast,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
      },
    );
  }

  void _confirmDelete(Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Delete Address',
            style: TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 16,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Are you sure you want to remove this address?',
            style: TextStyle(fontFamily: 'HelveticaNeue', fontSize: 13, color: AppColors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              onPressed: () async {
                Navigator.pop(context);
                if (item['id'] != null) {
                  try {
                    await _garageService.deleteAddress(item['id'].toString());
                  } catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(content: Text(e.toString())),
                    );
                    return;
                  }
                }
                if (!mounted) return;
                ref.read(cartProvider.notifier).removeSavedAddress(item);
                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(content: Text('Address deleted')),
                );
              },
              child: const Text('Delete', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartState = ref.watch(cartProvider);
    final addresses = cartState.savedAddresses;
    final selectedAddress = cartState.selectedAddress;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: const CustomBackButton(),
        title: const Text(
          'Saved Addresses',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: addresses.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.location_off_outlined, size: 64, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  const Text(
                    'No saved addresses yet.',
                    style: TextStyle(fontFamily: 'HelveticaNeue', fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
              itemCount: addresses.length,
              itemBuilder: (context, index) {
                final item = addresses[index];
                final isDefault = selectedAddress != null &&
                    ((item['id'] != null &&
                            selectedAddress['id'] != null &&
                            item['id'] == selectedAddress['id']) ||
                        (item['fullAddress'] == selectedAddress['fullAddress'] &&
                            item['houseNo'] == selectedAddress['houseNo']) ||
                        (item['fullAddress'] == selectedAddress['fullAddress'] &&
                            item['name'] == selectedAddress['name']));

                final type = (item['type'] ?? item['label'] ?? 'Home').toString().toUpperCase();
                final icon = type == 'OFFICE' || type == 'WORK'
                    ? Icons.business_outlined
                    : (type == 'HOME' ? Icons.home_outlined : Icons.location_on_outlined);

                final fullDetails = [
                  if (item['houseNo'] != null && item['houseNo'].toString().trim().isNotEmpty)
                    item['houseNo'],
                  if (item['landmark'] != null && item['landmark'].toString().trim().isNotEmpty)
                    item['landmark'],
                  if (item['fullAddress'] != null &&
                      item['fullAddress'].toString().trim().isNotEmpty)
                    item['fullAddress'],
                  if (item['address'] != null &&
                      item['fullAddress'] == null &&
                      item['address'].toString().trim().isNotEmpty)
                    item['address'],
                ].join(', ');

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16.0),
                  decoration: isDefault
                      ? AppColors.frostedDecoration(
                          selected: true,
                          borderRadius: 22,
                        )
                      : AppColors.claymorphicDecoration(borderRadius: 22),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isDefault
                                    ? AppColors.brandPrimary
                                    : Colors.white.withValues(alpha: 0.90),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                icon,
                                size: 18,
                                color: AppColors.brandContrast,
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
                                        item['label'] ?? item['type'] ?? item['title'] ?? 'Address',
                                        style: const TextStyle(
                                          fontFamily: 'HelveticaNeue',
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      if (isDefault) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.brandPrimary,
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: const Text(
                                            'DEFAULT',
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
                                  const SizedBox(height: 6),
                                  Text(
                                    fullDetails.isNotEmpty
                                        ? fullDetails
                                        : (item['city'] ?? 'Saved Address'),
                                    style: TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 13,
                                      color: Colors.grey.shade700,
                                      height: 1.35,
                                    ),
                                  ),
                                  if (item['contact'] != null &&
                                      item['contact'].toString().trim().isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      '${item['name'] ?? ''} • ${item['contact']}',
                                      style: TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 12,
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 20, color: AppColors.border),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if (!isDefault)
                              TextButton.icon(
                                onPressed: () async {
                                  if (item['id'] != null) {
                                    try {
                                      await _garageService.setDefaultAddress(
                                        item['id'].toString(),
                                      );
                                    } catch (e) {
                                      if (!mounted) return;
                                      ScaffoldMessenger.of(this.context).showSnackBar(
                                        SnackBar(content: Text(e.toString())),
                                      );
                                      return;
                                    }
                                  }
                                  if (!mounted) return;
                                  ref.read(cartProvider.notifier).selectAddress(item);
                                  ScaffoldMessenger.of(this.context).showSnackBar(
                                    SnackBar(
                                      content: Text('Set ${item['label'] ?? 'address'} as default'),
                                    ),
                                  );
                                },
                                icon: const Icon(
                                  Icons.check_circle_outline,
                                  size: 16,
                                  color: AppColors.brandContrast,
                                ),
                                label: const Text(
                                  'Set as Default',
                                  style: TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 11,
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              )
                            else
                              const Text(
                                'Active Delivery Address',
                                style: TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 11,
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    color: AppColors.brandContrast,
                                    size: 20,
                                  ),
                                  onPressed: () => _showAddressDialog(existingAddress: item),
                                  tooltip: 'Edit Address',
                                  constraints: const BoxConstraints(),
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: AppColors.error,
                                    size: 20,
                                  ),
                                  onPressed: () => _confirmDelete(item),
                                  tooltip: 'Delete Address',
                                  constraints: const BoxConstraints(),
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                );
              },
            ),
      floatingActionButton: Visibility(
        visible: !_isFabExpanded,
        maintainSize: true,
        maintainAnimation: true,
        maintainState: true,
        child: FloatingActionButton.extended(
          key: _addFabKey,
          backgroundColor: AppColors.brandPrimary,
          onPressed: () => _showAddressDialog(),
          icon: const Icon(Icons.add, color: AppColors.brandContrast),
          label: const Text(
            'Add Address',
            style: TextStyle(
              fontFamily: 'HelveticaNeue',
              color: AppColors.brandContrast,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
