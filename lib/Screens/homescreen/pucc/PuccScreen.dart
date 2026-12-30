import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/data/services/customer_garage_service.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'PuccDetailScreen.dart';

class PuccScreen extends StatefulWidget {
  const PuccScreen({super.key});

  @override
  State<PuccScreen> createState() => _PuccScreenState();
}

class _PuccScreenState extends State<PuccScreen> {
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

  void _checkStatus() {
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
        builder: (_) => PuccDetailScreen(vehicleNumber: plate),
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
              title: 'PUC Certificate',
              badgeLabel: 'PUC MADE EASY • LIVE RC CHECK',
              supportTitle: 'PUC Verification Help',
              supportBody:
                  'Check live emission certificate validity, PUC number, and vehicle fuel norms directly from VAHAN records.',
              supportPoints: [
                'Tap the vehicle icon in the plate bar to select a saved garage vehicle.',
                'Keep a valid PUCC at all times to avoid traffic penalties.',
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    UtilityPlateEntryCard(
                      kicker: 'Check your PUC with',
                      ctaLabel: 'Check PUC Status',
                      controller: _vehicleNoController,
                      savedVehicles: _savedVehicles,
                      onSubmit: _checkStatus,
                    ),
                    const SizedBox(height: 26),
                    const Text(
                      'Why Check PUC with OBPARK',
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
                          _PuccPoint(
                            icon: Icons.eco_outlined,
                            title: 'Live Emission Status',
                            subtitle:
                                'Instant check against official PUCC validity dates.',
                          ),
                          Divider(
                              color: AppColors.frostedDivider, height: 22),
                          _PuccPoint(
                            icon: Icons.notifications_active_outlined,
                            title: 'Avoid Heavy Fines',
                            subtitle:
                                'Spot expired certificates early before driving.',
                          ),
                          Divider(
                              color: AppColors.frostedDivider, height: 22),
                          _PuccPoint(
                            icon: Icons.document_scanner_outlined,
                            title: 'Digital Document Ready',
                            subtitle:
                                'View certificate numbers and emission norms in one place.',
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

class _PuccPoint extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _PuccPoint({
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
