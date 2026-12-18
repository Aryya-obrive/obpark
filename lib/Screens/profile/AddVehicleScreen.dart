import 'package:flutter/material.dart';
import 'package:ob_park/widgets/liquid_glass_bottom_sheet.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/customer_garage_service.dart';
import '../../providers/vehicle_provider.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class AddVehicleScreen extends ConsumerStatefulWidget {
  const AddVehicleScreen({super.key});

  @override
  ConsumerState<AddVehicleScreen> createState() => _AddVehicleScreenState();
}

class _AddVehicleScreenState extends ConsumerState<AddVehicleScreen> {
  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _carController = TextEditingController();
  final TextEditingController _plateController = TextEditingController();
  final CustomerGarageService _garageService = CustomerGarageService();
  bool _saving = false;
  bool _loadingGarage = true;
  List<CustomerVehicleDto> _savedVehicles = [];

  @override
  void initState() {
    super.initState();
    _loadSavedVehicles();
  }

  Future<void> _loadSavedVehicles() async {
    try {
      final list = await _garageService.getVehicles();
      if (!mounted) return;
      setState(() {
        _savedVehicles = list;
        _loadingGarage = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingGarage = false);
    }
  }

  static const Map<String, List<String>> _brandCarModels = {
    'Maruti Suzuki': ['Swift', 'Baleno', 'Brezza', 'Fronx', 'Grand Vitara'],
    'Tata Motors': ['Punch', 'Nexon', 'Altroz', 'Harrier', 'Safari'],
    'Mahindra': ['Thar', 'Scorpio-N', 'XUV700', 'XUV 3XO', 'Bolero'],
    'Hyundai': ['Creta', 'Venue', 'i20', 'Verna', 'Alcazar'],
    'Kia': ['Seltos', 'Sonet', 'Carens', 'Carnival', 'EV6'],
    'Toyota': ['Innova Crysta', 'Innova HyCross', 'Fortuner', 'Glanza', 'Urban Cruiser Hyryder'],
    'Honda': ['City', 'Amaze', 'Elevate', 'City e:HEV', 'WR-V'],
    'Renault': ['Kwid', 'Triber', 'Kiger', 'Duster', 'Arkana'],
    'Nissan': ['Magnite', 'X-Trail', 'Kicks', 'Terrano', 'Sunny'],
    'Volkswagen': ['Virtus', 'Taigun', 'Tiguan', 'Polo', 'Vento'],
    'Skoda': ['Slavia', 'Kushaq', 'Kodiaq', 'Superb', 'Octavia'],
    'MG Motor': ['Hector', 'Astor', 'Gloster', 'Comet EV', 'ZS EV'],
  };

  Future<void> _showEditVehicleDialog(CustomerVehicleDto v) async {
    final makerCtrl = TextEditingController(text: v.maker);
    final modelCtrl = TextEditingController(text: v.model);
    final plateCtrl = TextEditingController(text: v.registrationNumber);
    bool savingEdit = false;

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Edit Vehicle',
            style: TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: makerCtrl,
                decoration: const InputDecoration(labelText: 'Brand / Maker'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: modelCtrl,
                decoration: const InputDecoration(labelText: 'Model'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: plateCtrl,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(labelText: 'Number Plate'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: savingEdit ? null : () => Navigator.pop(dialogCtx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandPrimary,
                foregroundColor: AppColors.brandContrast,
              ),
              onPressed: savingEdit
                  ? null
                  : () async {
                      setDialogState(() => savingEdit = true);
                      try {
                        await _garageService.updateVehicle(
                          vehicleId: v.id,
                          maker: makerCtrl.text,
                          model: modelCtrl.text,
                          registrationNumber: plateCtrl.text,
                        );
                        if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                        await _loadSavedVehicles();
                      } catch (e) {
                        if (!ctx.mounted) return;
                        setDialogState(() => savingEdit = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(e.toString())),
                        );
                      }
                    },
              child: Text(savingEdit ? 'Saving...' : 'Save'),
            ),
          ],
        ),
      ),
    );
    makerCtrl.dispose();
    modelCtrl.dispose();
    plateCtrl.dispose();
  }

  @override
  void dispose() {
    _brandController.dispose();
    _carController.dispose();
    _plateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // App Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const CustomBackButton(),
                  const Text(
                    'Add Vehicle',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: const Icon(Icons.search, size: 18, color: AppColors.brandContrast),
                  ),
                ],
              ),
            ),
            
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInputField('Select Brand', _brandController, hint: 'e.g. Toyota'),
                    const SizedBox(height: 24),
                    _buildInputField('Select Car', _carController, hint: 'e.g. Fortuner'),
                    const SizedBox(height: 24),
                    _buildInputField('Car Number Plate', _plateController, hint: 'e.g. KA58LK2368'),
                    const SizedBox(height: 28),
                    const Text(
                      'Saved Garage Vehicles',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_loadingGarage)
                      const Center(child: CircularProgressIndicator())
                    else if (_savedVehicles.isEmpty)
                      const Text(
                        'No vehicles saved in your garage yet.',
                        style: TextStyle(fontFamily: 'HelveticaNeue', fontSize: 13, color: Colors.grey),
                      )
                    else
                      ..._savedVehicles.map((v) => Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: v.isDefault ? AppColors.secondarySurface : AppColors.background,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: v.isDefault ? AppColors.brandPrimary : Colors.grey.shade200,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.directions_car, color: AppColors.brandContrast),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        v.displayName,
                                        style: const TextStyle(
                                          fontFamily: 'HelveticaNeue',
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        v.registrationNumber + (v.isDefault ? ' • DEFAULT' : ''),
                                        style: TextStyle(
                                          fontFamily: 'HelveticaNeue',
                                          fontSize: 12,
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (!v.isDefault)
                                  TextButton(
                                    onPressed: () async {
                                      try {
                                        await _garageService.setDefaultVehicle(v.id);
                                        await _loadSavedVehicles();
                                      } catch (e) {
                                        if (!mounted) return;
                                        ScaffoldMessenger.of(this.context).showSnackBar(
                                          SnackBar(content: Text(e.toString())),
                                        );
                                      }
                                    },
                                    child: const Text('Default', style: TextStyle(fontSize: 11, color: AppColors.textPrimary)),
                                  ),
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined, color: AppColors.brandContrast, size: 20),
                                  onPressed: () => _showEditVehicleDialog(v),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                                  onPressed: () async {
                                    try {
                                      await _garageService.deleteVehicle(v.id);
                                      await _loadSavedVehicles();
                                    } catch (e) {
                                      if (!mounted) return;
                                      ScaffoldMessenger.of(this.context).showSnackBar(
                                        SnackBar(content: Text(e.toString())),
                                      );
                                    }
                                  },
                                ),
                              ],
                            ),
                          )),
                  ],
                ),
              ),
            ),

            // Bottom Button
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: _saving
                        ? null
                        : const LinearGradient(
                            colors: [AppColors.brandPrimary, AppColors.brandPrimary],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                    color: _saving ? Colors.grey.shade400 : null,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: ElevatedButton(
                    onPressed: _saving ? null : _saveVehicle,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      disabledBackgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: _saving
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.brandContrast),
                          )
                        : const Text(
                            'Add Vehicle',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 16,
                              color: AppColors.brandContrast,
                              fontWeight: FontWeight.w500,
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

  Future<void> _saveVehicle() async {
    final plate = _plateController.text.trim();
    if (plate.isEmpty) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Please enter a car number plate',
            style: TextStyle(fontFamily: 'HelveticaNeue', fontSize: 13),
          ),
          backgroundColor: AppColors.darkBackground,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await _garageService.addVehicle(
        registrationNumber: plate,
        maker: _brandController.text,
        model: _carController.text,
        isDefault: _savedVehicles.isEmpty,
      );
      try {
        await ref.read(vehicleProvider.notifier).verifyFastag(plate);
      } catch (_) {}
      if (!mounted) return;
      _plateController.clear();
      await _loadSavedVehicles();
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white, size: 20),
              SizedBox(width: 10),
              Text(
                'Vehicle saved to garage!',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.brandPrimary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          duration: const Duration(seconds: 2),
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  void _showSelectionBottomSheet(String title, List<String> items, TextEditingController controller, {bool isBrand = false}) {
    showLiquidGlassBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.65,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.close, size: 20, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey.shade100),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final isSelected = controller.text == item;
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 2),
                      title: Text(
                        item,
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 14,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected ? AppColors.success : AppColors.textPrimary,
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(Icons.check_circle, color: AppColors.success, size: 20)
                          : null,
                      onTap: () {
                        setState(() {
                          controller.text = item;
                          if (isBrand) {
                            // Reset selected car if brand changed
                            _carController.clear();
                          }
                        });
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInputField(String label, TextEditingController controller, {String? hint}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 14,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            textCapitalization: label == 'Car Number Plate' ? TextCapitalization.characters : TextCapitalization.none,
            inputFormatters: label == 'Car Number Plate' ? [
              TextInputFormatter.withFunction((oldValue, newValue) {
                return newValue.copyWith(text: newValue.text.toUpperCase());
              }),
            ] : null,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 14,
              color: Colors.black87,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              filled: false,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              suffixIcon: label != 'Car Number Plate' ? const Icon(
                Icons.keyboard_arrow_down,
                size: 20,
                color: AppColors.brandContrast,
              ) : null,
            ),
            readOnly: label != 'Car Number Plate', // Make brand/car dropdown-like behavior
            onTap: () {
              if (label == 'Select Brand') {
                _showSelectionBottomSheet(
                  'Select Brand',
                  _brandCarModels.keys.toList(),
                  controller,
                  isBrand: true,
                );
              } else if (label == 'Select Car') {
                final selectedBrand = _brandController.text.trim();
                if (selectedBrand.isEmpty) {
                  ScaffoldMessenger.of(context).clearSnackBars();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.white, size: 20),
                          SizedBox(width: 10),
                          Text(
                            'Please select a brand first',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 13,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      backgroundColor: AppColors.brandPrimary,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                } else {
                  final models = _brandCarModels[selectedBrand] ?? [];
                  _showSelectionBottomSheet('Select Model ($selectedBrand)', models, controller);
                }
              }
            },
          ),
        ),
      ],
    );
  }
}
