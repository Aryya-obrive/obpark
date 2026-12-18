import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../../data/models/store_models.dart';
import '../../providers/cart_provider.dart';
import '../../providers/store_provider.dart';
import '../../providers/user_provider.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class CartAddAddressScreen extends ConsumerStatefulWidget {
  final String? initialAddress;
  final String? initialCityState;
  final double? initialLatitude;
  final double? initialLongitude;

  const CartAddAddressScreen({
    super.key,
    this.initialAddress,
    this.initialCityState,
    this.initialLatitude,
    this.initialLongitude,
  });

  @override
  ConsumerState<CartAddAddressScreen> createState() => _CartAddAddressScreenState();
}

class _CartAddAddressScreenState extends ConsumerState<CartAddAddressScreen> {
  final _houseNoController = TextEditingController();
  final _landmarkController = TextEditingController();
  final _nameController = TextEditingController();
  final _contactController = TextEditingController();
  
  late final TextEditingController _addressController;
  late final TextEditingController _cityStateController;
  bool _isEditingAddress = false;
  
  String _saveAs = 'Home'; // Default
  GoogleMapController? _mapController;
  Position? _currentPosition;
  bool _isLoading = true;
  final Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _addressController = TextEditingController(text: widget.initialAddress ?? '760 Market Street, San Francisco, CA 94107');
    _cityStateController = TextEditingController(text: widget.initialCityState ?? 'San Francisco, CA 94107');
    final user = ref.read(userProvider);
    if (user.name.isNotEmpty) {
      _nameController.text = user.name;
    }
    if (user.phoneNumber.isNotEmpty) {
      _contactController.text = user.phoneNumber;
    }
    _determinePosition();
  }

  Future<void> _determinePosition() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
        Position position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
        );
        setState(() {
          _currentPosition = position;
          _isLoading = false;
          _markers.clear();
          _markers.add(
            Marker(
              markerId: const MarkerId('selected_address'),
              position: LatLng(position.latitude, position.longitude),
            ),
          );
        });
        _mapController?.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: LatLng(position.latitude, position.longitude),
              zoom: 15.0,
            ),
          ),
        );
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _houseNoController.dispose();
    _landmarkController.dispose();
    _nameController.dispose();
    _contactController.dispose();
    _addressController.dispose();
    _cityStateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Add Address',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
          ),
        ),
        leading: const CustomBackButton(),
      ),
      body: Stack(
        children: [
          // Background Google Map
          Positioned.fill(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.brandContrast))
                : GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: _currentPosition != null
                          ? LatLng(_currentPosition!.latitude, _currentPosition!.longitude)
                          : (widget.initialLatitude != null && widget.initialLongitude != null
                              ? LatLng(widget.initialLatitude!, widget.initialLongitude!)
                              : const LatLng(19.1154, 72.8727)),
                      zoom: 14.0,
                    ),
                    myLocationEnabled: true,
                    myLocationButtonEnabled: false,
                    zoomControlsEnabled: false,
                    markers: _markers,
                    onMapCreated: (GoogleMapController controller) {
                      _mapController = controller;
                    },
                  ),
          ),
          
          Column(
            children: [
              // Safe area padding for the app bar
              Builder(
                builder: (context) => SizedBox(
                  height: kToolbarHeight + MediaQuery.of(context).padding.top + 20,
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: SingleChildScrollView(
                    child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Enter complete address',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 14,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: AppColors.brandPrimary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close, size: 12, color: AppColors.brandContrast),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.location_on, color: AppColors.brandContrast, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (!_isEditingAddress) ...[
                                Text(
                                  _addressController.text,
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 12,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                if (_cityStateController.text.isNotEmpty)
                                  Text(
                                    _cityStateController.text,
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 10,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                              ] else ...[
                                TextField(
                                  controller: _addressController,
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 12,
                                    color: AppColors.textPrimary,
                                  ),
                                  decoration: const InputDecoration(
                                    isDense: true,
                                    contentPadding: EdgeInsets.symmetric(vertical: 4),
                                    hintText: 'Enter complete address',
                                    hintStyle: TextStyle(fontSize: 12, color: Colors.grey),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                TextField(
                                  controller: _cityStateController,
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 10,
                                    color: AppColors.textSecondary,
                                  ),
                                  decoration: const InputDecoration(
                                    isDense: true,
                                    contentPadding: EdgeInsets.symmetric(vertical: 4),
                                    hintText: 'City, State, Zip',
                                    hintStyle: TextStyle(fontSize: 10, color: Colors.grey),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: Icon(
                            _isEditingAddress ? Icons.check : Icons.edit_outlined,
                            color: AppColors.brandPrimary,
                            size: 18,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () {
                            setState(() {
                              _isEditingAddress = !_isEditingAddress;
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _buildTextFieldLabel('House no. / floor / Building', true),
                    _buildTextField(_houseNoController, 'Enter house no.'),
                    const SizedBox(height: 16),
                    _buildTextFieldLabel('Landmark (Optional)', false),
                    _buildTextField(_landmarkController, 'Eg. near apollo hospital'),
                    const SizedBox(height: 16),
                    _buildTextFieldLabel('Name', true),
                    _buildTextField(_nameController, 'Eg. near apollo hospital'),
                    const SizedBox(height: 16),
                    _buildTextFieldLabel('Contact', true),
                    _buildTextField(_contactController, '9898989898', keyboardType: TextInputType.phone),
                    const SizedBox(height: 24),
                    const Text(
                      'Save Address as',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 12,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildSaveAsButton('Home'),
                        const SizedBox(width: 12),
                        _buildSaveAsButton('Office'),
                        const SizedBox(width: 12),
                        _buildSaveAsButton('Other'),
                      ],
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.brandPrimary, AppColors.brandPrimary],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: ElevatedButton(
                          onPressed: () async {
                            final nameParts = _nameController.text.trim().split(' ');
                            final firstName = nameParts.isNotEmpty ? nameParts.first : 'Customer';
                            final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : 'User';

                            final fullAddr = '${_houseNoController.text.trim()} ${_addressController.text.trim()}'.trim();
                            final cityState = _cityStateController.text.trim();
                            final city = cityState.contains(',') ? cityState.split(',').first.trim() : (cityState.isNotEmpty ? cityState : 'City');
                            final state = cityState.contains(',') ? cityState.split(',').last.trim() : 'State';

                            final dto = CreateBillingDetailsDto(
                              firstName: firstName,
                              lastName: lastName,
                              phoneNumber: _contactController.text.trim().isNotEmpty ? _contactController.text.trim() : '+919876543210',
                              email: 'customer@obpark.com',
                              addressLine1: fullAddr,
                              addressLine2: _landmarkController.text.trim().isNotEmpty ? _landmarkController.text.trim() : null,
                              city: city,
                              state: state,
                              zipCode: '110001',
                              country: 'India',
                              isDefault: true,
                              updates: false,
                            );

                            ref.read(billingAddressesProvider.notifier).addAddress(dto);

                            // Save address to Cart Provider
                            final addressData = {
                              'houseNo': _houseNoController.text,
                              'landmark': _landmarkController.text,
                              'name': _nameController.text,
                              'contact': _contactController.text,
                              'type': _saveAs,
                              'fullAddress': '$fullAddr, $cityState'.trim(),
                              'city': city,
                              'label': _saveAs,
                              'latitude': _currentPosition?.latitude ?? widget.initialLatitude,
                              'longitude': _currentPosition?.longitude ?? widget.initialLongitude,
                            };
                            
                            ref.read(cartProvider.notifier).setAddress(addressData);
                            
                            // Pop back to CartScreen (pop twice: MapScreen, AddAddressScreen)
                            Navigator.pop(context);
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          child: const Text(
                            'Save Address',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.brandContrast,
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
          ),
        ),
      ],
    ),
  ],
),
);
  }

  Widget _buildTextFieldLabel(String text, bool isRequired) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Text(
            text,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          if (isRequired)
            const Text(
              ' *',
              style: TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 12,
                color: Colors.red,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, {TextInputType keyboardType = TextInputType.text}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: const TextStyle(
          fontFamily: 'HelveticaNeue',
          fontSize: 12,
          color: AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: hint,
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
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildSaveAsButton(String type) {
    final isSelected = _saveAs == type;
    return GestureDetector(
      onTap: () {
        setState(() {
          _saveAs = type;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.brandPrimary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppColors.brandPrimary : AppColors.border),
        ),
        child: Text(
          type,
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 10,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? AppColors.brandContrast : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
