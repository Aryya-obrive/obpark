import 'package:flutter/material.dart';
import 'package:ob_park/widgets/liquid_glass_bottom_sheet.dart';
import 'package:ob_park/data/services/customer_garage_service.dart';
import 'BookMechanicChooseLocationScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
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

  final GlobalKey _garageSelectorKey = GlobalKey();
  final CustomerGarageService _garageService = CustomerGarageService();
  List<CustomerVehicleDto> _garageVehicles = [];
  CustomerVehicleDto? _selectedVehicle;
  bool _isLoadingVehicles = true;

  final TextEditingController _registrationController = TextEditingController();
  final TextEditingController _kmDrivenController = TextEditingController();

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

  void _showAddVehicleDialog() {
    final makerController = TextEditingController();
    final modelController = TextEditingController();
    final fuelController = TextEditingController();
    final regController = TextEditingController();
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text(
              'Add New Vehicle',
              style: TextStyle(
                fontFamily: 'HelveticaNeue',
                color: primaryDark,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: makerController,
                    decoration: const InputDecoration(
                      labelText: 'Make (e.g. Honda, Tata)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: modelController,
                    decoration: const InputDecoration(
                      labelText: 'Model (e.g. City, Nexon)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: fuelController,
                    decoration: const InputDecoration(
                      labelText: 'Fuel Type (e.g. Petrol, Diesel, EV)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: regController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Registration (e.g. KA03EV1122)',
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSaving ? null : () => Navigator.pop(dialogCtx),
                child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandPrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: isSaving
                    ? null
                    : () async {
                        final reg = regController.text.trim().toUpperCase();
                        if (reg.isEmpty) return;
                        setDialogState(() => isSaving = true);
                        try {
                          final added = await _garageService.addVehicle(
                            registrationNumber: reg,
                            maker: makerController.text.trim().isNotEmpty
                                ? makerController.text.trim()
                                : null,
                            model: modelController.text.trim().isNotEmpty
                                ? modelController.text.trim()
                                : null,
                            fuelType: fuelController.text.trim().isNotEmpty
                                ? fuelController.text.trim()
                                : null,
                          );
                          if (!mounted) return;
                          setState(() {
                            _garageVehicles = [added, ..._garageVehicles];
                            _selectVehicle(added);
                          });
                          Navigator.pop(dialogCtx);
                        } catch (e) {
                          setDialogState(() => isSaving = false);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(e.toString())),
                            );
                          }
                        }
                      },
                child: Text(
                  isSaving ? 'Saving...' : 'Save Vehicle',
                  style: const TextStyle(color: AppColors.brandContrast),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showGarageSelectorSheet() {
    if (_garageVehicles.isEmpty) {
      _showAddVehicleDialog();
      return;
    }
    showAnchoredGlassMenu(
      context: context,
      anchorKey: _garageSelectorKey,
      minWidth: 280,
      maxHeight: 320,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Select Vehicle',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: primaryDark,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.close, size: 18, color: primaryDark),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _garageVehicles.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1, color: AppColors.frostedDivider),
                  itemBuilder: (context, index) {
                    final vehicle = _garageVehicles[index];
                    final isSelected = _selectedVehicle?.id == vehicle.id;
                    return InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        _selectVehicle(vehicle);
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.brandPrimary.withValues(alpha: 0.22)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    vehicle.displayName,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13.5,
                                      color: primaryDark,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _vehicleSubtitle(vehicle),
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              const Icon(
                                Icons.check_circle,
                                color: primaryDark,
                                size: 18,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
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
                                decoration: const InputDecoration(
                                  hintText: 'e.g. KA 05 AB 1234',
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  disabledBorder: InputBorder.none,
                                  filled: false,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 16,
                                  ),
                                  suffixIcon: Icon(
                                    Icons.qr_code_scanner_rounded,
                                    color: primaryDark,
                                    size: 26,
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

                            // Selected Vehicle Card (Dynamic Dropdown)
                            GestureDetector(
                              onTap: _showGarageSelectorSheet,
                              child: Container(
                                key: _garageSelectorKey,
                                decoration: AppColors.neumorphicDecoration(borderRadius: 12),
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          _selectedVehicle!.displayName,
                                                          maxLines: 1,
                                                          overflow: TextOverflow.ellipsis,
                                                          style: const TextStyle(
                                                            fontSize: 15.5,
                                                            fontWeight: FontWeight.bold,
                                                            color: Colors.black87,
                                                          ),
                                                        ),
                                                        const SizedBox(height: 4),
                                                        Text(
                                                          _vehicleSubtitle(_selectedVehicle!),
                                                          maxLines: 1,
                                                          overflow: TextOverflow.ellipsis,
                                                          style: const TextStyle(
                                                            fontSize: 13,
                                                            color: Colors.grey,
                                                          ),
                                                        ),
                                                      ],
                                                    )
                                                  : const Text(
                                                      'No saved vehicles yet — tap Add New Vehicle',
                                                      style: TextStyle(
                                                        fontSize: 13.5,
                                                        color: Colors.grey,
                                                      ),
                                                    )),
                                        ),
                                        const Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          color: primaryDark,
                                          size: 28,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Divider(color: Colors.grey.shade200),
                                    InkWell(
                                      onTap: _showAddVehicleDialog,
                                      child: const Padding(
                                        padding: EdgeInsets.only(top: 8.0),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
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
