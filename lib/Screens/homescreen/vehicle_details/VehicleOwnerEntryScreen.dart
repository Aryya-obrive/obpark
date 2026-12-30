import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/data/services/customer_garage_service.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'VehicleDetailsScreen.dart';

class VehicleOwnerEntryScreen extends StatefulWidget {
  const VehicleOwnerEntryScreen({super.key});

  @override
  State<VehicleOwnerEntryScreen> createState() =>
      _VehicleOwnerEntryScreenState();
}

class _VehicleOwnerEntryScreenState extends State<VehicleOwnerEntryScreen> {
  final TextEditingController _carNumberController = TextEditingController();
  List<CustomerVehicleDto>? _savedVehicles;

  @override
  void initState() {
    super.initState();
    _loadSavedVehicles();
  }

  Future<void> _loadSavedVehicles() async {
    try {
      final list = await CustomerGarageService().getVehicles();
      if (mounted) setState(() => _savedVehicles = list);
    } catch (_) {
      if (mounted) setState(() => _savedVehicles = const []);
    }
  }

  @override
  void dispose() {
    _carNumberController.dispose();
    super.dispose();
  }

  void _lookup() {
    final carNumber = _carNumberController.text.trim().toUpperCase();
    if (carNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your vehicle number.')),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VehicleDetailsScreen(carNumber: carNumber),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const UtilityAppBar(
              title: 'Vehicle Details',
              badgeLabel: 'VEHICLE DETAILS • LIVE RC LOOKUP',
              supportTitle: 'RC & Compliance Lookup',
              supportBody:
                  'Retrieve live RC registration, owner count, insurance validity, PUCC, fitness, and pending challan data.',
              supportPoints: [
                'Tap the car icon inside the plate box to choose a saved garage vehicle.',
                'All data is queried live from official transport records.',
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    UtilityPlateEntryCard(
                      kicker: 'Check full RC & owner history with',
                      ctaLabel: 'Search Vehicle Details',
                      controller: _carNumberController,
                      savedVehicles: _savedVehicles,
                      onSubmit: _lookup,
                    ),
                    const SizedBox(height: 26),
                    const Text(
                      'What You Get Instantly',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration:
                          AppColors.neumorphicDecoration(borderRadius: 12),
                      child: const Column(
                        children: [
                          _FeatureRow(
                            icon: Icons.badge_outlined,
                            title: 'Owner & RTO Profile',
                            subtitle:
                                'Owner name, ownership count, registration date & RTO.',
                          ),
                          Divider(
                              color: AppColors.frostedDivider, height: 22),
                          _FeatureRow(
                            icon: Icons.verified_user_outlined,
                            title: 'Insurance & PUCC Dates',
                            subtitle:
                                'Insurer, policy number, PUCC, fitness & road tax validity.',
                          ),
                          Divider(
                              color: AppColors.frostedDivider, height: 22),
                          _FeatureRow(
                            icon: Icons.receipt_long_outlined,
                            title: 'Live Pending Challans',
                            subtitle:
                                'Combined challan summary linked to the same vehicle.',
                          ),
                        ],
                      ),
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
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _FeatureRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: AppColors.flatIconBadgeDecoration(borderRadius: 10),
          child: Icon(icon, size: 20, color: AppColors.brandContrast),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
