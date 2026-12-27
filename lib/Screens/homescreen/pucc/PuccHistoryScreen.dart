import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/providers/pucc_provider.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';

class PuccHistoryScreen extends ConsumerWidget {
  const PuccHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyList = ref.watch(puccHistoryProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const UtilityAppBar(
              title: 'PUC History',
              badgeLabel: 'CHECKED CERTIFICATES',
            ),
            Expanded(
              child: historyList.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                        child: UtilityEmptyStateCard(
                          icon: Icons.eco_outlined,
                          title: 'No PUC Records Yet',
                          message:
                              'Checked and booked PUCC certificates for your vehicles will appear here.',
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: historyList.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, index) {
                        final record = historyList[index];
                        final isPass = record.status.toUpperCase() == 'PASS';
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration:
                              AppColors.neumorphicDecoration(borderRadius: 12),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: (isPass
                                          ? AppColors.success
                                          : AppColors.error)
                                      .withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  record.status,
                                  style: TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: isPass
                                        ? AppColors.success
                                        : AppColors.error,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      record.certificateNo,
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      'Valid till: ${record.validTill}',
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
