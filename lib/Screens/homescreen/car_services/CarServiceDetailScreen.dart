import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'SelectServiceScreen.dart';

class CarServiceDetailScreen extends StatelessWidget {
  final String title;
  final String rating;
  final String openStatus;
  final String discount;
  final String address;
  final List<Map<String, dynamic>> services;
  final String about;

  const CarServiceDetailScreen({
    super.key,
    required this.title,
    this.rating = '',
    this.openStatus = '',
    this.discount = '',
    this.address = '',
    this.services = const [],
    this.about = '',
  });

  @override
  Widget build(BuildContext context) {
    final detailsKey = GlobalKey();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            UtilityAppBar(
              title: title,
              supportTitle: 'Workshop Standards',
              supportBody:
                  'Workshop details, pricing, and warranty terms shown here come directly from verified partner listings.',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration:
                          AppColors.neumorphicDecoration(borderRadius: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 54,
                                height: 54,
                                decoration: AppColors.claymorphicDecoration(
                                    borderRadius: 10),
                                child: const Icon(
                                  Icons.car_repair_rounded,
                                  size: 28,
                                  color: AppColors.brandContrast,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      title,
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 17,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      [
                                        if (rating.isNotEmpty) 'Rating $rating',
                                        if (openStatus.isNotEmpty) openStatus,
                                      ].join(' • ').isEmpty
                                          ? 'Verified Workshop'
                                          : [
                                              if (rating.isNotEmpty)
                                                'Rating $rating',
                                              if (openStatus.isNotEmpty)
                                                openStatus,
                                            ].join(' • '),
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 12.5,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (discount.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: AppColors.brandPrimary
                                        .withValues(alpha: 0.35),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    discount,
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.brandContrast,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          if (address.isNotEmpty) ...[
                            const Divider(
                                color: AppColors.frostedDivider, height: 24),
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  size: 18,
                                  color: AppColors.brandContrast,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    address,
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 13,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 14),
                          Pressable(
                            onTap: () => showAnchoredSupportMenu(
                              context: context,
                              anchorKey: detailsKey,
                              title: 'Workshop Info',
                              body: about.isNotEmpty
                                  ? about
                                  : 'Additional workshop timing, amenities, and warranty policies will appear once published by this partner.',
                            ),
                            child: Container(
                              key: detailsKey,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 9),
                              decoration: BoxDecoration(
                                color: AppColors.secondarySurface,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.info_outline_rounded,
                                    size: 16,
                                    color: AppColors.brandContrast,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'View Workshop Policy',
                                    style: TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.brandContrast,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Services Offered',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (services.isEmpty)
                      const UtilityEmptyStateCard(
                        icon: Icons.build_circle_outlined,
                        title: 'No Service Menu Published',
                        message:
                            'Service packages for this workshop are not yet available.',
                      )
                    else
                      ...services.map(
                        (s) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration:
                              AppColors.tactileTileDecoration(borderRadius: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  s['title']?.toString() ?? 'Service',
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              Text(
                                s['price']?.toString() ?? '—',
                                style: const TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.brandContrast,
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
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: UtilityPrimaryButton(
                label: 'Select Services',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SelectServiceScreen(
                        title: title,
                        services: services,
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
