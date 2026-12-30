import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'InsuranceAddOnsScreen.dart';

class InsurancePolicyTypeScreen extends StatefulWidget {
  final String carNumber;

  const InsurancePolicyTypeScreen({
    super.key,
    this.carNumber = '',
  });

  @override
  State<InsurancePolicyTypeScreen> createState() =>
      _InsurancePolicyTypeScreenState();
}

class _InsurancePolicyTypeScreenState extends State<InsurancePolicyTypeScreen> {
  int _selectedIndex = 0;
  final GlobalKey _compareKey = GlobalKey();

  static const List<({String title, String tag, String desc, IconData icon})>
      _policyTypes = [
    (
      title: 'Comprehensive Policy',
      tag: 'Recommended',
      desc:
          'Covers own vehicle damage, theft, natural calamities, and mandatory third-party liability.',
      icon: Icons.shield_outlined,
    ),
    (
      title: 'Third Party Policy',
      tag: 'Mandatory by Law',
      desc:
          'Covers legal liability for injury or property damage caused to a third party.',
      icon: Icons.gavel_rounded,
    ),
    (
      title: 'Standalone Own Damage',
      tag: 'Add-on Cover',
      desc:
          'Covers damage or theft of your own vehicle when you already hold an active Third Party policy.',
      icon: Icons.directions_car_filled_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const UtilityAppBar(
              title: 'Choose Policy Type',
              badgeLabel: 'STEP 2 OF 6 • COVERAGE TYPE',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Select Coverage',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Pressable(
                          onTap: () => showAnchoredSupportMenu(
                            context: context,
                            anchorKey: _compareKey,
                            title: 'Policy Coverage Guide',
                            body:
                                'Choose the policy scope that matches your vehicle’s existing coverage.',
                            points: const [
                              'Comprehensive: Full protection for own vehicle + third-party.',
                              'Third Party: Legal minimum liability coverage.',
                              'Own Damage: Protects your car if you already hold Third Party cover.',
                            ],
                          ),
                          child: Container(
                            key: _compareKey,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.secondarySurface,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Compare Cover',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.brandContrast,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ...List.generate(_policyTypes.length, (i) {
                      final p = _policyTypes[i];
                      final selected = _selectedIndex == i;
                      return Pressable(
                        onTap: () => setState(() => _selectedIndex = i),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: selected
                              ? AppColors.frostedDecoration(
                                  selected: true, borderRadius: 12)
                              : AppColors.neumorphicDecoration(
                                  borderRadius: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: AppColors.flatIconBadgeDecoration(
                                    borderRadius: 10),
                                child: Icon(p.icon,
                                    color: AppColors.brandContrast, size: 22),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            p.title,
                                            style: const TextStyle(
                                              fontFamily: 'HelveticaNeue',
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: AppColors.secondarySurface,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            p.tag,
                                            style: const TextStyle(
                                              fontFamily: 'HelveticaNeue',
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.brandContrast,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      p.desc,
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 12,
                                        height: 1.4,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                selected
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                color: selected
                                    ? AppColors.brandContrast
                                    : AppColors.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: UtilityPrimaryButton(
                label: 'Continue to Add-Ons',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => InsuranceAddOnsScreen(
                        carNumber: widget.carNumber,
                        policyType: _policyTypes[_selectedIndex].title,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
