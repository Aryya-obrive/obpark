import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/providers/vehicle_provider.dart';
import 'package:ob_park/widgets/obpark_loader.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'ChallanHistoryScreen.dart';
import 'ChallanInfo.dart';
import 'ChallanPaymentScreen.dart';
import 'widgets/ChallanCard.dart';

class ChallanDetailScreen extends ConsumerStatefulWidget {
  final String vehicleNumber;
  final String chassisNumber;
  final String engineNumber;

  const ChallanDetailScreen({
    super.key,
    required this.vehicleNumber,
    this.chassisNumber = '',
    this.engineNumber = '',
  });

  @override
  ConsumerState<ChallanDetailScreen> createState() =>
      _ChallanDetailScreenState();
}

class _ChallanDetailScreenState extends ConsumerState<ChallanDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _fetch();
    });
  }

  void _fetch() {
    if (widget.chassisNumber.isNotEmpty && widget.engineNumber.isNotEmpty) {
      ref.read(vehicleProvider.notifier).fetchChallans(
            rcNumber: widget.vehicleNumber,
            chassisNumber: widget.chassisNumber,
            engineNumber: widget.engineNumber,
          );
    } else {
      ref.read(vehicleProvider.notifier).fetchChallansAdvanced(widget.vehicleNumber);
    }
  }

  List<ChallanInfo> _allChallans(VehicleState vs) {
    if (vs.advancedChallans.isNotEmpty) {
      return vs.advancedChallans.map(ChallanInfo.advanced).toList();
    }
    return vs.challans.map(ChallanInfo.basic).toList();
  }

  @override
  Widget build(BuildContext context) {
    final vs = ref.watch(vehicleProvider);
    final challans = _allChallans(vs);
    final unpaid = challans.where((c) => !c.isPaid).toList();
    final hasUnpaid = unpaid.isNotEmpty;
    final totalPending = unpaid.fold<num>(0, (sum, c) => sum + c.amount);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            UtilityAppBar(
              title: 'E-Challan Details',
              badgeLabel: widget.vehicleNumber.toUpperCase(),
              trailingWidget: Pressable(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChallanHistoryScreen(
                        vehicleNumber: widget.vehicleNumber,
                      ),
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
              child: vs.isLoading
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ObparkLoader(size: 36),
                          SizedBox(height: 12),
                          Text(
                            'Fetching live E-Challan records...',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    )
                  : vs.error != null
                      ? Padding(
                          padding: const EdgeInsets.all(16),
                          child: Center(
                            child: UtilityEmptyStateCard(
                              icon: Icons.error_outline_rounded,
                              title: 'Could Not Load Challans',
                              message: vs.error!,
                              actionLabel: 'Retry',
                              onAction: _fetch,
                            ),
                          ),
                        )
                      : !vs.hasChallans || challans.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.all(16),
                              child: Center(
                                child: UtilityEmptyStateCard(
                                  icon: Icons.verified_rounded,
                                  title: 'No Pending Challans Found',
                                  message:
                                      'Great! No active traffic challans were returned for ${widget.vehicleNumber.toUpperCase()}.',
                                  actionLabel: 'Refresh Records',
                                  onAction: _fetch,
                                ),
                              ),
                            )
                          : _buildContent(challans, unpaid, hasUnpaid, totalPending),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(
    List<ChallanInfo> challans,
    List<ChallanInfo> unpaid,
    bool hasUnpaid,
    num totalPending,
  ) {
    final main = hasUnpaid ? unpaid.first : challans.first;
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: AppColors.neumorphicDecoration(borderRadius: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration:
                            AppColors.flatIconBadgeDecoration(borderRadius: 10),
                        child: Icon(
                          hasUnpaid
                              ? Icons.warning_amber_rounded
                              : Icons.check_circle_rounded,
                          color:
                              hasUnpaid ? AppColors.error : AppColors.success,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              hasUnpaid
                                  ? '${unpaid.length} Unpaid Challan(s)'
                                  : 'All Challans Settled',
                              style: const TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              hasUnpaid
                                  ? 'Total Pending: ₹${formatAmount(totalPending)}'
                                  : 'No outstanding dues for ${widget.vehicleNumber.toUpperCase()}',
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
                const SizedBox(height: 18),
                const Text(
                  'All Records',
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                ...challans.map((c) => ChallanCard(challan: c)),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            children: [
              if (hasUnpaid) ...[
                UtilityPrimaryButton(
                  label: 'Pay ₹${formatAmount(main.amount)} Now',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChallanPaymentScreen(
                          challanAmount: main.amount.toInt(),
                          vehicleNumber: widget.vehicleNumber,
                          challanNo: main.challanNumber,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
              ],
              Pressable(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChallanHistoryScreen(
                        vehicleNumber: widget.vehicleNumber,
                      ),
                    ),
                  );
                },
                child: Container(
                  width: double.infinity,
                  height: 48,
                  decoration: AppColors.neumorphicDecoration(borderRadius: 10),
                  alignment: Alignment.center,
                  child: const Text(
                    'View Challan History',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
