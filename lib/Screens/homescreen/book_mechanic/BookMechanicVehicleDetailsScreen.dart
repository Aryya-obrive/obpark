import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ob_park/widgets/vehicle_picker_menu.dart';
import 'package:ob_park/data/services/customer_garage_service.dart';
import 'BookMechanicChooseLocationScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/widgets/plate_scanner_sheet.dart';
import 'package:ob_park/widgets/pressable.dart';

class BookMechanicVehicleDetailsScreen extends StatefulWidget {
  final String serviceTitle;
  final String? initialLocationAddress;
  final double? initialLat;
  final double? initialLng;

  const BookMechanicVehicleDetailsScreen({
    super.key,
    this.serviceTitle = 'Mechanic Service',
    this.initialLocationAddress,
    this.initialLat,
    this.initialLng,
  });

  @override
  State<BookMechanicVehicleDetailsScreen> createState() =>
      _BookMechanicVehicleDetailsScreenState();
}

class _BookMechanicVehicleDetailsScreenState
    extends State<BookMechanicVehicleDetailsScreen> {
  static const Color primaryDark = AppColors.textPrimary;

  final GlobalKey _regBarKey = GlobalKey();
  final CustomerGarageService _garageService = CustomerGarageService();
  List<CustomerVehicleDto> _garageVehicles = [];
  CustomerVehicleDto? _selectedVehicle;
  bool _isLoadingVehicles = true;

  bool _isVehicleListExpanded = false;
  bool _isAddVehicleExpanded = false;
  bool _isSavingInlineVehicle = false;

  final TextEditingController _registrationController = TextEditingController();
  final TextEditingController _kmDrivenController = TextEditingController();

  final TextEditingController _inlineMakerController = TextEditingController();
  final TextEditingController _inlineModelController = TextEditingController();
  final TextEditingController _inlineFuelController = TextEditingController();
  final TextEditingController _inlineRegController = TextEditingController();
  final GlobalKey _inlineBrandKey = GlobalKey();
  final GlobalKey _inlineModelKey = GlobalKey();
  final GlobalKey _inlineFuelKey = GlobalKey();
  final GlobalKey _inlinePlateKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadSavedVehicles();
  }

  Future<void> _loadSavedVehicles() async {
    try {
      final list = await _garageService.getVehicles();
      if (!mounted) return;
      CustomerVehicleDto? initial;
      if (list.isNotEmpty) {
        initial = list.firstWhere(
          (v) => v.isDefault,
          orElse: () => list.first,
        );
      }
      setState(() {
        _garageVehicles = list;
        _selectedVehicle = initial;
        if (initial != null && _registrationController.text.trim().isEmpty) {
          _registrationController.text = initial.registrationNumber;
        }
        _isLoadingVehicles = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingVehicles = false);
    }
  }

  @override
  void dispose() {
    _registrationController.dispose();
    _kmDrivenController.dispose();
    super.dispose();
  }

  void _selectVehicle(CustomerVehicleDto vehicle) {
    setState(() {
      _selectedVehicle = vehicle;
      _registrationController.text = vehicle.registrationNumber;
    });
  }

  String _vehicleSubtitle(CustomerVehicleDto v) {
    final parts = <String>[
      v.registrationNumber,
      if (v.fuelType != null && v.fuelType!.trim().isNotEmpty) v.fuelType!.trim(),
    ];
    return parts.join(' • ');
  }

  Widget _buildInlineVehicleField({
    required String label,
    required TextEditingController controller,
    required String hint,
    GlobalKey? fieldKey,
    bool isDropdown = true,
    VoidCallback? onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          key: fieldKey,
          decoration: AppColors.neumorphicDecoration(borderRadius: 12),
          child: TextField(
            controller: controller,
            readOnly: isDropdown,
            textCapitalization: isDropdown
                ? TextCapitalization.words
                : TextCapitalization.characters,
            inputFormatters: isDropdown
                ? null
                : [
                    FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
                  ],
            onTap: onTap,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              suffixIcon: isDropdown
                  ? const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.brandContrast,
                      size: 20,
                    )
                  : IconButton(
                      onPressed: () async {
                        final scanned = await scanVehiclePlate(
                          context,
                          anchorKey: fieldKey,
                        );
                        if (scanned != null && scanned.isNotEmpty && mounted) {
                          setState(() {
                            controller.text = scanned;
                          });
                        }
                      },
                      icon: const Icon(
                        Icons.qr_code_scanner_rounded,
                        color: AppColors.brandContrast,
                        size: 20,
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _saveInlineVehicle() async {
    final reg = _inlineRegController.text.trim().toUpperCase();
    if (reg.isEmpty) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(content: Text('Please enter car number plate')),
        );
      return;
    }
    setState(() => _isSavingInlineVehicle = true);
    try {
      final added = await _garageService.addVehicle(
        registrationNumber: reg,
        maker: _inlineMakerController.text.trim().isNotEmpty
            ? _inlineMakerController.text.trim()
            : null,
        model: _inlineModelController.text.trim().isNotEmpty
            ? _inlineModelController.text.trim()
            : null,
        fuelType: _inlineFuelController.text.trim().isNotEmpty
            ? _inlineFuelController.text.trim()
            : null,
      );
      if (!mounted) return;
      _inlineMakerController.clear();
      _inlineModelController.clear();
      _inlineFuelController.clear();
      _inlineRegController.clear();
      setState(() {
        _garageVehicles = [added, ..._garageVehicles];
        _selectVehicle(added);
        _isSavingInlineVehicle = false;
        _isAddVehicleExpanded = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isSavingInlineVehicle = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const CustomBackButton(),
        centerTitle: true,
        title: const Text(
          'Enter Vehicle Details',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 8.0),
              child: Text(
                'Tell us about your car',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                            // Registration Number Title
                            const Text(
                              'Registration Number',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 14.5,
                                fontWeight: FontWeight.bold,
                                color: primaryDark,
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Registration Input Container
                            Container(
                              key: _regBarKey,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE9EEEC),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  width: 1.0,
                                ),
                              ),
                              child: TextField(
                                controller: _registrationController,
                                textCapitalization: TextCapitalization.characters,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.2,
                                  color: Colors.black87,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'e.g. KA 05 AB 1234',
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  disabledBorder: InputBorder.none,
                                  filled: false,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 16,
                                  ),
                                  suffixIcon: IconButton(
                                    tooltip: 'Scan Number Plate',
                                    onPressed: () async {
                                      final scanned = await scanVehiclePlate(
                                        context,
                                        anchorKey: _regBarKey,
                                      );
                                      if (scanned != null &&
                                          scanned.isNotEmpty &&
                                          mounted) {
                                        setState(() {
                                          _registrationController.text =
                                              scanned;
                                        });
                                      }
                                    },
                                    icon: const Icon(
                                      Icons.qr_code_scanner_rounded,
                                      color: primaryDark,
                                      size: 26,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            // OR Divider
                            Row(
                              children: [
                                Expanded(
                                  child: Divider(
                                    color: Colors.grey.shade300,
                                    thickness: 1,
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 12.0),
                                  child: Text(
                                    'or',
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Divider(
                                    color: Colors.grey.shade300,
                                    thickness: 1,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 20),

                            // Select Vehicle From Garage Title
                            const Text(
                              'Select Vehicle From Garage',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 14.5,
                                fontWeight: FontWeight.bold,
                                color: primaryDark,
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Selected Vehicle Card (Inline Downward-Expanding Neumorphic Card)
                            Container(
                              decoration:
                                  AppColors.neumorphicDecoration(borderRadius: 12),
                              padding: const EdgeInsets.all(16),
                              child: AnimatedSize(
                                duration: const Duration(milliseconds: 260),
                                curve: Curves.easeOutCubic,
                                alignment: Alignment.topCenter,
                                child: Column(
                                  children: [
                                    GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () {
                                        setState(() {
                                          if (_garageVehicles.isEmpty) {
                                            _isAddVehicleExpanded =
                                                !_isAddVehicleExpanded;
                                            _isVehicleListExpanded = false;
                                          } else {
                                            _isVehicleListExpanded =
                                                !_isVehicleListExpanded;
                                            _isAddVehicleExpanded = false;
                                          }
                                        });
                                      },
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: _isLoadingVehicles
                                                ? const Text(
                                                    'Loading your saved vehicles...',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      color: Colors.grey,
                                                    ),
                                                  )
                                                : (_selectedVehicle != null
                                                    ? Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            _selectedVehicle!
                                                                .displayName,
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style:
                                                                const TextStyle(
                                                              fontSize: 15.5,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              color: Colors
                                                                  .black87,
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                              height: 4),
                                                          Text(
                                                            _vehicleSubtitle(
                                                                _selectedVehicle!),
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style:
                                                                const TextStyle(
                                                              fontSize: 13,
                                                              color:
                                                                  Colors.grey,
                                                            ),
                                                          ),
                                                        ],
                                                      )
                                                    : const Text(
                                                        'No saved vehicles yet â€” tap Add New Vehicle',
                                                        style: TextStyle(
                                                          fontSize: 13.5,
                                                          color: Colors.grey,
                                                        ),
                                                      )),
                                          ),
                                          AnimatedRotation(
                                            turns: _isVehicleListExpanded
                                                ? 0.5
                                                : 0.0,
                                            duration: const Duration(
                                                milliseconds: 220),
                                            child: const Icon(
                                              Icons
                                                  .keyboard_arrow_down_rounded,
                                              color: primaryDark,
                                              size: 28,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (_isVehicleListExpanded &&
                                        _garageVehicles.isNotEmpty) ...[
                                      const SizedBox(height: 12),
                                      for (final vehicle in _garageVehicles)
                                        GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              _selectVehicle(vehicle);
                                              _isVehicleListExpanded = false;
                                            });
                                          },
                                          child: Container(
                                            margin:
                                                const EdgeInsets.only(bottom: 8),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 10,
                                            ),
                                            decoration: BoxDecoration(
                                              color: _selectedVehicle?.id ==
                                                      vehicle.id
                                                  ? AppColors.brandPrimary
                                                      .withValues(alpha: 0.22)
                                                  : AppColors.formCard,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border: Border.all(
                                                color: _selectedVehicle?.id ==
                                                        vehicle.id
                                                    ? AppColors.brandContrast
                                                    : AppColors.border,
                                              ),
                                            ),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        vehicle.displayName,
                                                        style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontSize: 13.5,
                                                          color: primaryDark,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 2),
                                                      Text(
                                                        _vehicleSubtitle(
                                                            vehicle),
                                                        style: const TextStyle(
                                                          fontSize: 11.5,
                                                          color: AppColors
                                                              .textSecondary,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                if (_selectedVehicle?.id ==
                                                    vehicle.id)
                                                  const Icon(
                                                    Icons.check_circle_rounded,
                                                    color: primaryDark,
                                                    size: 18,
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ),
                                    ],
                                    const SizedBox(height: 12),
                                    Divider(color: Colors.grey.shade200),
                                    InkWell(
                                      onTap: () {
                                        setState(() {
                                          _isAddVehicleExpanded =
                                              !_isAddVehicleExpanded;
                                          _isVehicleListExpanded = false;
                                        });
                                      },
                                      child: const Padding(
                                        padding: EdgeInsets.only(top: 8.0),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.add,
                                              color: primaryDark,
                                              size: 20,
                                            ),
                                            SizedBox(width: 6),
                                            Text(
                                              'Add New Vehicle',
                                              style: TextStyle(
                                                color: primaryDark,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    if (_isAddVehicleExpanded) ...[
                                      const SizedBox(height: 16),
                                      _buildInlineVehicleField(
                                        label: 'Select Brand',
                                        controller: _inlineMakerController,
                                        hint: 'e.g. Toyota',
                                        fieldKey: _inlineBrandKey,
                                        onTap: () => showVehicleOptionPicker(
                                          context: context,
                                          anchorKey: _inlineBrandKey,
                                          title: 'Select Brand',
                                          items: kObparkBrandCarModels.keys
                                              .toList(),
                                          currentValue:
                                              _inlineMakerController.text,
                                          onSelected: (brand) {
                                            setState(() {
                                              if (_inlineMakerController.text !=
                                                  brand) {
                                                _inlineMakerController.text =
                                                    brand;
                                                _inlineModelController.clear();
                                              }
                                            });
                                          },
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      _buildInlineVehicleField(
                                        label: 'Select Car',
                                        controller: _inlineModelController,
                                        hint: 'e.g. Fortuner',
                                        fieldKey: _inlineModelKey,
                                        onTap: () {
                                          final selectedBrand =
                                              _inlineMakerController.text
                                                  .trim();
                                          if (selectedBrand.isEmpty) {
                                            ScaffoldMessenger.of(context)
                                              ..clearSnackBars()
                                              ..showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                      'Please select a brand first'),
                                                ),
                                              );
                                            return;
                                          }
                                          final models =
                                              kObparkBrandCarModels[
                                                      selectedBrand] ??
                                                  [];
                                          showVehicleOptionPicker(
                                            context: context,
                                            anchorKey: _inlineModelKey,
                                            title:
                                                'Select Model ($selectedBrand)',
                                            items: models,
                                            currentValue:
                                                _inlineModelController.text,
                                            onSelected: (model) {
                                              setState(() {
                                                _inlineModelController.text =
                                                    model;
                                              });
                                            },
                                          );
                                        },
                                      ),
                                      const SizedBox(height: 12),
                                      _buildInlineVehicleField(
                                        label: 'Fuel Type',
                                        controller: _inlineFuelController,
                                        hint: 'e.g. Petrol, Diesel, EV',
                                        fieldKey: _inlineFuelKey,
                                        onTap: () => showVehicleOptionPicker(
                                          context: context,
                                          anchorKey: _inlineFuelKey,
                                          title: 'Select Fuel Type',
                                          items: kObparkFuelTypes,
                                          currentValue:
                                              _inlineFuelController.text,
                                          showSearch: false,
                                          maxHeight: 280,
                                          onSelected: (fuel) {
                                            setState(() {
                                              _inlineFuelController.text = fuel;
                                            });
                                          },
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      _buildInlineVehicleField(
                                        label: 'Car Number Plate',
                                        controller: _inlineRegController,
                                        hint: 'e.g. KA03EV1122',
                                        fieldKey: _inlinePlateKey,
                                        isDropdown: false,
                                      ),
                                      const SizedBox(height: 16),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Pressable(
                                              onTap: _isSavingInlineVehicle
                                                  ? null
                                                  : () => setState(() =>
                                                      _isAddVehicleExpanded =
                                                          false),
                                              child: Container(
                                                height: 44,
                                                decoration: BoxDecoration(
                                                  color: AppColors.formCard,
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  border: Border.all(
                                                    color: AppColors.border,
                                                  ),
                                                ),
                                                alignment: Alignment.center,
                                                child: const Text(
                                                  'Cancel',
                                                  style: TextStyle(
                                                    fontFamily: 'HelveticaNeue',
                                                    fontSize: 13.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors.textPrimary,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            flex: 2,
                                            child: Pressable(
                                              onTap: _isSavingInlineVehicle
                                                  ? null
                                                  : _saveInlineVehicle,
                                              child: Container(
                                                height: 44,
                                                decoration: AppColors
                                                    .skeuomorphicCtaDecoration(
                                                  borderRadius: 10,
                                                ),
                                                alignment: Alignment.center,
                                                child: Text(
                                                  _isSavingInlineVehicle
                                                      ? 'Saving...'
                                                      : 'Save Vehicle',
                                                  style: const TextStyle(
                                                    fontFamily: 'HelveticaNeue',
                                                    fontSize: 13.5,
                                                    fontWeight: FontWeight.w800,
                                                    color:
                                                        AppColors.brandContrast,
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

                            const SizedBox(height: 24),

                            // KM Driven Title
                            const Row(
                              children: [
                                Text(
                                  'KM Driven ',
                                  style: TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.bold,
                                    color: primaryDark,
                                  ),
                                ),
                                Text(
                                  '(Optional)',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),

                            // KM Driven Input Container
                            Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFE9EEEC),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  width: 1.0,
                                ),
                              ),
                              child: TextField(
                                controller: _kmDrivenController,
                                keyboardType: TextInputType.number,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                                decoration: const InputDecoration(
                                  hintText: 'e.g. 45,000',
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  disabledBorder: InputBorder.none,
                                  filled: false,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 16,
                                  ),
                                  suffixIcon: Padding(
                                    padding: EdgeInsets.only(right: 16, top: 16),
                                    child: Text(
                                      'km',
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),

                    // Continue Button pinned at bottom
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Pressable(
                        onTap: () {
                          final reg = _registrationController.text.trim().isNotEmpty
                              ? _registrationController.text.trim()
                              : (_selectedVehicle?.registrationNumber ?? '');
                          if (reg.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please enter or select a vehicle registration number.'),
                              ),
                            );
                            return;
                          }
                          final km = _kmDrivenController.text.trim();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BookMechanicChooseLocationScreen(
                                serviceTitle: widget.serviceTitle,
                                registrationNumber: reg,
                                vehicleName: _selectedVehicle?.displayName ?? 'My Vehicle',
                                kmDriven: km.isNotEmpty ? '$km km' : '',
                                initialAddress: widget.initialLocationAddress,
                                initialLat: widget.initialLat,
                                initialLng: widget.initialLng,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          height: 54,
                          decoration: AppColors.skeuomorphicCtaDecoration(
                            borderRadius: 10,
                          ),
                          child: const Center(
                            child: Text(
                              'Continue',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.brandContrast,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
    );
  }
}
