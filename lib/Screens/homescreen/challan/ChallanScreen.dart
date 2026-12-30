import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/data/services/customer_garage_service.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'ChallanDetailScreen.dart';

class ChallanScreen extends StatefulWidget {
  const ChallanScreen({super.key});

  @override
  State<ChallanScreen> createState() => _ChallanScreenState();
}

class _ChallanScreenState extends State<ChallanScreen> {
  final TextEditingController _vehicleNoController = TextEditingController();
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
    _vehicleNoController.dispose();
    super.dispose();
  }

  void _checkChallan() {
    final plate = _vehicleNoController.text.trim().toUpperCase();
    if (plate.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your vehicle number.')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChallanDetailScreen(vehicleNumber: plate),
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
              title: 'E-Challan',
              badgeLabel: 'E-CHALLAN • LIVE LOOKUP',
              supportTitle: 'E-Challan Help',
              supportBody:
                  'Check live pending and settled traffic challans across state & VAHAN portals.',
              supportPoints: [
                'Tap the vehicle icon in the plate field to select a saved garage vehicle.',
                'Tap any challan card for full offence details and court status.',
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    UtilityPlateEntryCard(
                      kicker: 'Check pending e-challans with',
                      ctaLabel: 'Check E-Challan',
                      controller: _vehicleNoController,
                      savedVehicles: _savedVehicles,
                      onSubmit: _checkChallan,
                    ),
                    const SizedBox(height: 26),
                    const Text(
                      'Why Check with OBPARK',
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
                          _ChallanFeature(
                            icon: Icons.flash_on_rounded,
                            title: 'Instant Portal Lookup',
                            subtitle:
                                'Fetches live paid and unpaid challans by registration number.',
                          ),
                          Divider(
                              color: AppColors.frostedDivider, height: 22),
                          _ChallanFeature(
                            icon: Icons.gavel_rounded,
                            title: 'Court & RTO Clarity',
                            subtitle:
                                'See offence summary, RTO jurisdiction, and court flags cleanly.',
                          ),
                          Divider(
                              color: AppColors.frostedDivider, height: 22),
                          _ChallanFeature(
                            icon: Icons.receipt_long_outlined,
                            title: 'Organised History',
                            subtitle:
                                'Filter all records by Paid or Unpaid status at any time.',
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

class _ChallanFeature extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _ChallanFeature({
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
