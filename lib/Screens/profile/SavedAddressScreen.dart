import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/customer_garage_service.dart';
import '../../providers/cart_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/store_location_mismatch_service.dart';

class SavedAddressScreen extends ConsumerStatefulWidget {
  const SavedAddressScreen({super.key});

  @override
  ConsumerState<SavedAddressScreen> createState() => _SavedAddressScreenState();
}

class _SavedAddressScreenState extends ConsumerState<SavedAddressScreen> {
  final CustomerGarageService _garageService = CustomerGarageService();
  bool _isLoadingRemote = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(_loadRemoteAddresses);
  }

  Future<void> _loadRemoteAddresses() async {
    if (!mounted) return;
    setState(() => _isLoadingRemote = true);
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
    } finally {
      if (mounted) setState(() => _isLoadingRemote = false);
    }
  }

  void _showAddressDialog({Map<String, dynamic>? existingAddress}) {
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

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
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
                        Text(
                          isEditing ? 'Edit Address' : 'Add New Address',
                          style: const TextStyle(
                            fontFamily: 'Microgramma',
                            color: Color(0xFF074139),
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
                        fontFamily: 'Microgramma',
                        fontSize: 12,
                        color: Color(0xFF555555),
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
                            selectedColor: const Color(0xFF00392F),
                            labelStyle: TextStyle(
                              fontFamily: 'Microgramma',
                              fontSize: 12,
                              color: isSelected ? Colors.white : const Color(0xFF00392F),
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                            backgroundColor: Colors.white,
                            side: BorderSide(
                              color: isSelected ? const Color(0xFF00392F) : Colors.grey.shade300,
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
                        labelStyle: const TextStyle(fontFamily: 'Inter', fontSize: 13),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      style: const TextStyle(fontFamily: 'Inter', fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: landmarkController,
                      decoration: InputDecoration(
                        labelText: 'Landmark (Optional)',
                        labelStyle: const TextStyle(fontFamily: 'Inter', fontSize: 13),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      style: const TextStyle(fontFamily: 'Inter', fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: fullAddressController,
                      decoration: InputDecoration(
                        labelText: 'Complete Address (Road, Area, City, Pin)',
                        labelStyle: const TextStyle(fontFamily: 'Inter', fontSize: 13),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      maxLines: 2,
                      style: const TextStyle(fontFamily: 'Inter', fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: zipController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: InputDecoration(
                        counterText: '',
                        labelText: 'PIN Code (6 digits)',
                        labelStyle: const TextStyle(fontFamily: 'Inter', fontSize: 13),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      style: const TextStyle(fontFamily: 'Inter', fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: nameController,
                            decoration: InputDecoration(
                              labelText: 'Receiver Name',
                              labelStyle: const TextStyle(fontFamily: 'Inter', fontSize: 13),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                            style: const TextStyle(fontFamily: 'Inter', fontSize: 14),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: contactController,
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(
                              labelText: 'Contact Number',
                              labelStyle: const TextStyle(fontFamily: 'Inter', fontSize: 13),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                            style: const TextStyle(fontFamily: 'Inter', fontSize: 14),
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
                          backgroundColor: const Color(0xFF074139),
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
                          final zipText = zipController.text.trim().isNotEmpty
                              ? zipController.text.trim()
                              : '110001';
                          final rawPhone = contactController.text
                              .replaceAll(RegExp(r'\D'), '');
                          final phone10 = rawPhone.length >= 10
                              ? rawPhone.substring(rawPhone.length - 10)
                              : '9876543210';
                          final fullName = nameController.text.trim().isNotEmpty
                              ? nameController.text.trim()
                              : selectedType;
                          final nameParts = fullName.split(RegExp(r'\s+'));
                          final fName = nameParts.first;
                          final lName = nameParts.length > 1
                              ? nameParts.sublist(1).join(' ')
                              : '-';
                          final emailVal = userState.email.trim().isNotEmpty
                              ? userState.email.trim()
                              : 'customer@obpark.in';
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
                            fontFamily: 'Microgramma',
                            color: Colors.white,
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
              fontFamily: 'Microgramma',
              fontSize: 16,
              color: Color(0xFF00392F),
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Are you sure you want to remove this address?',
            style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: Color(0xFF555555)),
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 16, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        title: const Text(
          'Saved Addresses',
          style: TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: Color(0xFF074139),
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
                    style: TextStyle(fontFamily: 'Inter', fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () => _showAddressDialog(),
                    icon: const Icon(Icons.add, color: Color(0xFF074139), size: 18),
                    label: const Text(
                      'Add an Address',
                      style: TextStyle(
                        fontFamily: 'Microgramma',
                        color: Color(0xFF074139),
                        fontSize: 12,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF074139)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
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

                return Card(
                  elevation: 1.5,
                  margin: const EdgeInsets.only(bottom: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: isDefault ? const Color(0xFF00392F) : Colors.grey.shade200,
                      width: isDefault ? 1.5 : 1,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isDefault ? const Color(0xFF00392F) : const Color(0xFFF0F4F3),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                icon,
                                size: 18,
                                color: isDefault ? Colors.white : const Color(0xFF00392F),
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
                                          fontFamily: 'Microgramma',
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF00392F),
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
                                            color: const Color(0xFF00392F),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: const Text(
                                            'DEFAULT',
                                            style: TextStyle(
                                              fontFamily: 'Microgramma',
                                              fontSize: 8,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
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
                                      fontFamily: 'Inter',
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
                                        fontFamily: 'Inter',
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
                        const Divider(height: 20, color: Color(0xFFEEEEEE)),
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
                                  color: Color(0xFF00392F),
                                ),
                                label: const Text(
                                  'Set as Default',
                                  style: TextStyle(
                                    fontFamily: 'Microgramma',
                                    fontSize: 11,
                                    color: Color(0xFF00392F),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              )
                            else
                              const Text(
                                'Active Delivery Address',
                                style: TextStyle(
                                  fontFamily: 'Microgramma',
                                  fontSize: 11,
                                  color: Color(0xFF00392F),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    color: Color(0xFF074139),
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
                                    color: Colors.redAccent,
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
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF074139),
        onPressed: () => _showAddressDialog(),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Add Address',
          style: TextStyle(fontFamily: 'Microgramma', color: Colors.white, fontSize: 12),
        ),
      ),
    );
  }
}
