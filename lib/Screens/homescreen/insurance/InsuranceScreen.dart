import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/data/services/customer_garage_service.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'InsuranceVehicleDetailsScreen.dart';

class InsuranceScreen extends StatefulWidget {
  const InsuranceScreen({super.key});

  @override
  State<InsuranceScreen> createState() => _InsuranceScreenState();
}

class _InsuranceScreenState extends State<InsuranceScreen> {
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
      if (mounted) {
        setState(() => _savedVehicles = list);
      }
    } catch (_) {
      if (mounted) setState(() => _savedVehicles = const []);
    }
  }

  @override
  void dispose() {
    _carNumberController.dispose();
    super.dispose();
  }

  void _submit() {
    final carNumber = _carNumberController.text.trim().toUpperCase();
    if (carNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your vehicle number.')),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => InsuranceVehicleDetailsScreen(carNumber: carNumber),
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
              title: 'Insurance',
              badgeLabel: 'CAR INSURANCE • LIVE RC CHECK',
              supportTitle: 'Car Insurance Help',
              supportBody:
                  'Check your vehicle’s live RC insurance status, insurer name, policy number, and expiry date.',
              supportPoints: [
                'Tap the vehicle icon inside the plate box to pick a saved garage vehicle.',
                'Policy status & expiry come directly from live transport RC records.',
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    UtilityPlateEntryCard(
                      kicker: 'Check & renew insurance with',
                      ctaLabel: 'Check Insurance Status',
                      controller: _carNumberController,
                      savedVehicles: _savedVehicles,
                      onSubmit: _submit,
                    ),
                    const SizedBox(height: 26),
                    const Text(
                      'Exclusive OBPARK Benefits',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _benefitCard(
                            Icons.verified_user_outlined,
                            'Live RC Sync',
                            'Real insurer & expiry status',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _benefitCard(
                            Icons.flash_on_rounded,
                            'Zero Hassle',
                            'Instant digital verification',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _benefitCard(
                            Icons.support_agent_rounded,
                            '24x7 Support',
                            'Roadside & claims guidance',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 26),
                    const Text(
                      'How It Works',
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
                          _StepRow(
                            step: '1',
                            title: 'Verify Vehicle RC',
                            subtitle:
                                'Fetch current policy number and expiry automatically',
                          ),
                          Divider(color: AppColors.frostedDivider, height: 22),
                          _StepRow(
                            step: '2',
                            title: 'Choose Coverage',
                            subtitle:
                                'Pick Comprehensive, Third Party, or Own Damage cover',
                          ),
                          Divider(color: AppColors.frostedDivider, height: 22),
                          _StepRow(
                            step: '3',
                            title: 'Instant Digital Policy',
                            subtitle:
                                'Upload KYC/RC documents cleanly from Camera or Gallery',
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

  Widget _benefitCard(IconData icon, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: AppColors.tactileTileDecoration(borderRadius: 10),
      child: Column(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: AppColors.flatIconBadgeDecoration(borderRadius: 10),
            child: Icon(icon, size: 19, color: AppColors.brandContrast),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 10.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final String step;
  final String title;
  final String subtitle;

  const _StepRow({
    required this.step,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: AppColors.flatIconBadgeDecoration(borderRadius: 8),
          alignment: Alignment.center,
          child: Text(
            step,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: AppColors.brandContrast,
            ),
          ),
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
