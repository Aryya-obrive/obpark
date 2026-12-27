import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/providers/vehicle_provider.dart';
import 'package:ob_park/widgets/obpark_loader.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'ChallanInfo.dart';
import 'widgets/ChallanCard.dart';

class ChallanHistoryScreen extends ConsumerStatefulWidget {
  final String vehicleNumber;

  const ChallanHistoryScreen({super.key, required this.vehicleNumber});

  @override
  ConsumerState<ChallanHistoryScreen> createState() =>
      _ChallanHistoryScreenState();
}

class _ChallanHistoryScreenState extends ConsumerState<ChallanHistoryScreen> {
  String _selectedTab = 'All';
  final GlobalKey _filterKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _fetch();
    });
  }

  void _fetch() {
    ref
        .read(vehicleProvider.notifier)
        .fetchChallansAdvanced(widget.vehicleNumber);
  }

  @override
  Widget build(BuildContext context) {
    final vs = ref.watch(vehicleProvider);
    final challans = vs.advancedChallans.isNotEmpty
        ? vs.advancedChallans.map(ChallanInfo.advanced).toList()
        : vs.challans.map(ChallanInfo.basic).toList();
    final filtered = challans.where((c) {
      if (_selectedTab == 'Paid') return c.isPaid;
      if (_selectedTab == 'Unpaid') return !c.isPaid;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            UtilityAppBar(
              title: 'Challan History',
              badgeLabel: 'E-CHALLAN • LIVE RECORDS',
              trailingWidget: Pressable(
                onTap: () async {
                  final chosen = await showAnchoredOptionMenu<String>(
                    context: context,
                    anchorKey: _filterKey,
                    title: 'Filter Records',
                    selectedValue: _selectedTab,
                    options: const [
                      (
                        value: 'All',
                        label: 'All Challans',
                        subtitle: null,
                        icon: Icons.list_alt_rounded
                      ),
                      (
                        value: 'Unpaid',
                        label: 'Unpaid Only',
                        subtitle: null,
                        icon: Icons.warning_amber_rounded
                      ),
                      (
                        value: 'Paid',
                        label: 'Paid Only',
                        subtitle: null,
                        icon: Icons.check_circle_outline_rounded
                      ),
                    ],
                  );
                  if (chosen != null) setState(() => _selectedTab = chosen);
                },
                child: Container(
                  key: _filterKey,
                  width: 40,
                  height: 40,
                  decoration: AppColors.neumorphicDecoration(isCircle: true),
                  child: const Icon(
                    Icons.filter_list_rounded,
                    size: 19,
                    color: AppColors.brandContrast,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: Row(
                children: ['All', 'Unpaid', 'Paid'].map((tab) {
                  final selected = _selectedTab == tab;
                  return Expanded(
                    child: Pressable(
                      onTap: () => setState(() => _selectedTab = tab),
                      child: Container(
                        margin: EdgeInsets.only(right: tab == 'Paid' ? 0 : 8),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        alignment: Alignment.center,
                        decoration: selected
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
              child: vs.isLoading
                  ? const Center(child: ObparkLoader(size: 36))
                  : filtered.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(16),
                          child: Center(
                            child: UtilityEmptyStateCard(
                              icon: Icons.receipt_long_outlined,
                              title: 'No $_selectedTab Challans',
                              message:
                                  'No challan records match "$_selectedTab" for ${widget.vehicleNumber.toUpperCase()}.',
                              actionLabel: 'Refresh',
                              onAction: _fetch,
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filtered.length,
                          itemBuilder: (_, index) =>
                              ChallanCard(challan: filtered[index]),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
