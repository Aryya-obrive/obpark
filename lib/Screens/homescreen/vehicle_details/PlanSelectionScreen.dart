import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'UploadDocumentsScreen.dart';

class PlanSelectionScreen extends StatefulWidget {
  final String carNumber;
  final List<Map<String, dynamic>> plans;

  const PlanSelectionScreen({
    super.key,
    required this.carNumber,
    this.plans = const [],
  });

  @override
  State<PlanSelectionScreen> createState() => _PlanSelectionScreenState();
}

class _PlanSelectionScreenState extends State<PlanSelectionScreen> {
  int _selectedPlanIndex = 0;

  @override
  Widget build(BuildContext context) {
    final plans = widget.plans;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            UtilityAppBar(
              title: 'Select Coverage Plan',
              badgeLabel: widget.carNumber.isEmpty
                  ? null
                  : widget.carNumber.toUpperCase(),
            ),
            Expanded(
              child: plans.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: UtilityEmptyStateCard(
                          icon: Icons.shield_outlined,
                          title: 'No Live Plans Available',
                          message:
                              'Live policy quotes for ${widget.carNumber.isNotEmpty ? widget.carNumber.toUpperCase() : 'your vehicle'} will appear here once insurer quote feeds are connected.',
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      itemCount: plans.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, index) {
                        final p = plans[index];
                        final selected = _selectedPlanIndex == index;
                        final detailKey = GlobalKey();
                        final price =
                            (p['price'] as num?)?.toDouble() ?? 0.0;
                        return Pressable(
                          onTap: () =>
                              setState(() => _selectedPlanIndex = index),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: selected
                                ? AppColors.frostedDecoration(
                                    selected: true, borderRadius: 12)
                                : AppColors.neumorphicDecoration(
                                    borderRadius: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        p['title']?.toString() ?? 'Plan',
                                        style: const TextStyle(
                                          fontFamily: 'HelveticaNeue',
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '₹${price.toStringAsFixed(0)}${p['priceSuffix'] ?? ''}',
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.brandContrast,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Pressable(
                                  onTap: () => showAnchoredSupportMenu(
                                    context: context,
                                    anchorKey: detailKey,
                                    title: p['title']?.toString() ?? 'Plan Info',
                                    body: p['tag']?.toString() ??
                                        'Coverage details',
                                    points: ((p['features'] as List?) ?? [])
                                        .map((e) => e.toString())
                                        .toList(),
                                  ),
                                  child: Text(
                                    key: detailKey,
                                    'View features',
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.brandContrast,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            if (plans.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: UtilityPrimaryButton(
                  label: 'Continue with Selected Plan',
                  onPressed: () {
                    final selected = plans[_selectedPlanIndex];
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => UploadDocumentsScreen(
                          carNumber: widget.carNumber,
                          planName: selected['title']?.toString() ?? 'Plan',
                          planPrice:
                              (selected['price'] as num?)?.toDouble() ?? 0.0,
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
