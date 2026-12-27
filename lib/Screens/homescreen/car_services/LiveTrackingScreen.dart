import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import '../../bookings/MyBookingsScreen.dart';

class LiveTrackingScreen extends StatelessWidget {
  final String shopTitle;
  final List<Map<String, dynamic>> selectedServices;

  const LiveTrackingScreen({
    super.key,
    required this.shopTitle,
    required this.selectedServices,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            UtilityAppBar(
              title: 'Live Tracking',
              onBack: () => Navigator.popUntil(context, (route) => route.isFirst),
              trailingWidget: Pressable(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MyBookingsScreen(),
                    ),
                  );
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: AppColors.neumorphicDecoration(isCircle: true),
                  child: const Icon(
                    Icons.history_rounded,
                    size: 19,
                    color: AppColors.brandContrast,
                  ),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration:
                          AppColors.neumorphicDecoration(borderRadius: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: AppColors.claymorphicDecoration(
                                borderRadius: 10),
                            child: const Icon(
                              Icons.build_circle_outlined,
                              color: AppColors.brandContrast,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  shopTitle,
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${selectedServices.length} service(s) queued • Awaiting workshop updates',
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 12.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration:
                          AppColors.neumorphicDecoration(borderRadius: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Selected Services',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (selectedServices.isEmpty)
                            const Text(
                              'No services attached to this booking.',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            )
                          else
                            ...selectedServices.map(
                              (s) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      s['title']?.toString() ?? 'Service',
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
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
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: UtilityPrimaryButton(
                label: 'Back to Home',
                onPressed: () =>
                    Navigator.popUntil(context, (route) => route.isFirst),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
