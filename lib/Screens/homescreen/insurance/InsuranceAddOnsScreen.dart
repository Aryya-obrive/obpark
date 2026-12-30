import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'InsuranceQuotesScreen.dart';

class AddOnItem {
  final String title;
  final String description;
  final int? price;
  bool isSelected;

  AddOnItem({
    required this.title,
    required this.description,
    this.price,
    this.isSelected = false,
  });
}

class InsuranceAddOnsScreen extends StatefulWidget {
  final String carNumber;
  final String policyType;
  final List<AddOnItem>? availableAddOns;

  const InsuranceAddOnsScreen({
    super.key,
    this.carNumber = '',
    this.policyType = 'Comprehensive Policy',
    this.availableAddOns,
  });

  @override
  State<InsuranceAddOnsScreen> createState() => _InsuranceAddOnsScreenState();
}

class _InsuranceAddOnsScreenState extends State<InsuranceAddOnsScreen> {
  late final List<AddOnItem> _addOns;

  @override
  void initState() {
    super.initState();
    _addOns = widget.availableAddOns ??
        [
          AddOnItem(
            title: 'Zero Depreciation',
            description:
                'Full claim settlement on replaced parts without depreciation.',
          ),
          AddOnItem(
            title: 'Roadside Assistance',
            description: '24x7 breakdown, towing, and emergency support.',
          ),
          AddOnItem(
            title: 'Engine Protection',
            description:
                'Covers water ingression and hydrostatic lock engine repairs.',
          ),
          AddOnItem(
            title: 'Return to Invoice',
            description:
                'Covers full invoice value in total loss or theft events.',
          ),
        ];
  }

  int get _selectedCount => _addOns.where((a) => a.isSelected).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const UtilityAppBar(
              title: 'Select Add-Ons',
              badgeLabel: 'STEP 3 OF 6 • OPTIONAL RIDERS',
              supportTitle: 'Coverage Add-Ons',
              supportBody:
                  'Select any riders you want included when requesting insurer quotes.',
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                itemCount: _addOns.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, index) {
                  final item = _addOns[index];
                  return Pressable(
                    onTap: () =>
                        setState(() => item.isSelected = !item.isSelected),
                    child: Container(
                      padding: const EdgeInsets.all(15),
                      decoration: item.isSelected
                          ? AppColors.frostedDecoration(
                              selected: true, borderRadius: 12)
                          : AppColors.neumorphicDecoration(borderRadius: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: AppColors.flatIconBadgeDecoration(
                                borderRadius: 10),
                            child: const Icon(
                              Icons.add_moderator_outlined,
                              color: AppColors.brandContrast,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  item.description,
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                item.price != null ? '₹${item.price}' : 'Per quote',
                                style: const TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.brandContrast,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Icon(
                                item.isSelected
                                    ? Icons.check_box_rounded
                                    : Icons.check_box_outline_blank_rounded,
                                color: item.isSelected
                                    ? AppColors.brandContrast
                                    : AppColors.textSecondary,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: UtilityPrimaryButton(
                label: _selectedCount == 0
                    ? 'Skip / Continue to Quotes'
                    : 'View Quotes ($_selectedCount add-ons)',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => InsuranceQuotesScreen(
                        carNumber: widget.carNumber,
                        policyType: widget.policyType,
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
