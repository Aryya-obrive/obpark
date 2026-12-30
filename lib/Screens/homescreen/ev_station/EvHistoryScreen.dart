import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/providers/ev_provider.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';

class EvHistoryScreen extends ConsumerStatefulWidget {
  const EvHistoryScreen({super.key});

  @override
  ConsumerState<EvHistoryScreen> createState() => _EvHistoryScreenState();
}

class _EvHistoryScreenState extends ConsumerState<EvHistoryScreen> {
  String _selectedTab = 'All';

  @override
  Widget build(BuildContext context) {
    final sessions = ref.watch(evHistoryProvider);
    final filtered = sessions.where((s) {
      if (_selectedTab == 'All') return true;
      return s.status.toLowerCase() == _selectedTab.toLowerCase();
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const UtilityAppBar(
              title: 'EV Charging History',
              badgeLabel: 'SESSION LOG',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: Row(
                children: ['All', 'Completed', 'Upcoming'].map((tab) {
                  final active = _selectedTab == tab;
                  return Expanded(
                    child: Pressable(
                      onTap: () => setState(() => _selectedTab = tab),
                      child: Container(
                        margin:
                            EdgeInsets.only(right: tab == 'Upcoming' ? 0 : 8),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        alignment: Alignment.center,
                        decoration: active
                            ? AppColors.frostedDecoration(
                                selected: true, borderRadius: 10)
                            : AppColors.tactileTileDecoration(borderRadius: 10),
                        child: Text(
                          tab,
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: UtilityEmptyStateCard(
                          icon: Icons.ev_station_outlined,
                          title: 'No $_selectedTab Sessions',
                          message:
                              'Your EV charging reservations and completed energy sessions will appear here.',
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, index) {
                        final item = filtered[index];
                        final cardKey = GlobalKey();
                        return Pressable(
                          onTap: () => showAnchoredSupportMenu(
                            context: context,
                            anchorKey: cardKey,
                            title: item.stationName,
                            body: 'Session ID: ${item.sessionId}',
                            points: [
                              'Date: ${item.dateTime}',
                              'Duration: ${item.durationText}',
                              'Energy: ${item.energyKwh.toStringAsFixed(3)} kWh',
                              if (item.vehicleLabel != null)
                                'Vehicle: ${item.vehicleLabel}',
                              if (item.cost > 0)
                                'Total: ₹${item.cost.toStringAsFixed(2)}',
                            ],
                          ),
                          child: Container(
                            key: cardKey,
                            padding: const EdgeInsets.all(16),
                            decoration:
                                AppColors.neumorphicDecoration(borderRadius: 12),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: AppColors.flatIconBadgeDecoration(
                                      borderRadius: 10),
                                  child: const Icon(
                                    Icons.ev_station_rounded,
                                    color: AppColors.brandContrast,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.stationName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily: 'HelveticaNeue',
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        item.dateTime,
                                        style: const TextStyle(
                                          fontFamily: 'HelveticaNeue',
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      item.cost > 0
                                          ? '₹${item.cost.toStringAsFixed(2)}'
                                          : '${item.energyKwh.toStringAsFixed(2)} kWh',
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.brandContrast,
                                      ),
                                    ),
                                    Text(
                                      item.status,
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.success,
                                      ),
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
          ],
        ),
      ),
    );
  }
}
