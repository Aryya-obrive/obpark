import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/providers/vehicle_provider.dart';
import 'package:ob_park/widgets/obpark_loader.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import '../challan/ChallanDetailScreen.dart';
import '../challan/ChallanInfo.dart';
import 'PlanSelectionScreen.dart';
import 'PolicyHistoryScreen.dart';

class VehicleDetailsScreen extends ConsumerStatefulWidget {
  final String carNumber;
  final String chassisNumber;
  final String engineNumber;

  const VehicleDetailsScreen({
    super.key,
    required this.carNumber,
    this.chassisNumber = '',
    this.engineNumber = '',
  });

  @override
  ConsumerState<VehicleDetailsScreen> createState() =>
      _VehicleDetailsScreenState();
}

class _VehicleDetailsScreenState extends ConsumerState<VehicleDetailsScreen> {
  final GlobalKey _specsKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.carNumber.isEmpty) return;
      ref.read(vehicleProvider.notifier).reset();
      _fetchChallans();
      _fetchRcDetails();
    });
  }

  void _fetchRcDetails() {
    ref.read(vehicleProvider.notifier).fetchRcDetails(widget.carNumber);
  }

  void _fetchChallans() {
    if (widget.chassisNumber.isNotEmpty && widget.engineNumber.isNotEmpty) {
      ref.read(vehicleProvider.notifier).fetchChallans(
            rcNumber: widget.carNumber,
            chassisNumber: widget.chassisNumber,
            engineNumber: widget.engineNumber,
          );
    } else {
      ref.read(vehicleProvider.notifier).fetchChallansAdvanced(widget.carNumber);
    }
  }

  String _or(String? v, String fallback) =>
      (v == null || v.trim().isEmpty) ? fallback : v.trim();

  String _ownerNumberText(String n) {
    final i = int.tryParse(n);
    if (i == null || n.isEmpty) return '—';
    final suffix = i == 1 ? 'st' : i == 2 ? 'nd' : i == 3 ? 'rd' : 'th';
    return '$i$suffix Owner';
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(vehicleProvider);
    final dto = state.rcDetails;
    final challanList = state.advancedChallans.isNotEmpty
        ? state.advancedChallans.map(ChallanInfo.advanced).toList()
        : state.challans.map(ChallanInfo.basic).toList();
    final unpaidChallans = challanList.where((c) => !c.isPaid).toList();
    final pendingTotal = unpaidChallans.fold<num>(0, (s, c) => s + c.amount);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            UtilityAppBar(
              title: 'Vehicle Details',
              badgeLabel: widget.carNumber.isEmpty
                  ? null
                  : widget.carNumber.toUpperCase(),
            ),
            Expanded(
              child: state.isRcLoading && dto == null
                  ? const Center(child: ObparkLoader(size: 36))
                  : dto == null
                      ? Padding(
                          padding: const EdgeInsets.all(16),
                          child: Center(
                            child: UtilityEmptyStateCard(
                              icon: Icons.directions_car_outlined,
                              title: 'Couldn’t Load Vehicle Details',
                              message: state.error ??
                                  'Unable to load RC data for ${widget.carNumber}.',
                              actionLabel: 'Retry',
                              onAction: _fetchRcDetails,
                            ),
                          ),
                        )
                      : SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(18),
                                decoration: AppColors.neumorphicDecoration(
                                    borderRadius: 12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 52,
                                          height: 52,
                                          decoration:
                                              AppColors.flatIconBadgeDecoration(
                                                  borderRadius: 10),
                                          child: const Icon(
                                            Icons.directions_car_rounded,
                                            color: AppColors.brandContrast,
                                            size: 28,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                _or(dto.vehicleDisplayName, '—'),
                                                style: const TextStyle(
                                                  fontFamily: 'HelveticaNeue',
                                                  fontSize: 16.5,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),
                                              const SizedBox(height: 3),
                                              Text(
                                                '${_or(dto.fuelType, '—')} • ${_or(dto.cubicCapacity, '—')} CC',
                                                style: const TextStyle(
                                                  fontFamily: 'HelveticaNeue',
                                                  fontSize: 12.5,
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 9, vertical: 5),
                                          decoration: BoxDecoration(
                                            color: (dto.isInsured
                                                    ? AppColors.success
                                                    : AppColors.warning)
                                                .withValues(alpha: 0.14),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            dto.insuranceStatus.toUpperCase(),
                                            style: TextStyle(
                                              fontFamily: 'HelveticaNeue',
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w800,
                                              color: dto.isInsured
                                                  ? AppColors.success
                                                  : AppColors.warning,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Divider(
                                        color: AppColors.frostedDivider,
                                        height: 24),
                                    _gridRow(
                                      'Owner Name',
                                      _or(dto.ownerName, '—'),
                                      'Ownership',
                                      _ownerNumberText(_or(dto.ownerNumber, '')),
                                    ),
                                    const SizedBox(height: 12),
                                    _gridRow(
                                      'Reg. Date',
                                      _or(formatDate(dto.registrationDate), '—'),
                                      'RTO',
                                      _or(dto.registeredAt, '—'),
                                    ),
                                    const SizedBox(height: 12),
                                    _gridRow(
                                      'Insurer',
                                      _or(dto.insuranceCompany, '—'),
                                      'Policy Valid Till',
                                      _or(formatDate(dto.insuranceValidTill),
                                          '—'),
                                    ),
                                    const SizedBox(height: 12),
                                    _gridRow(
                                      'PUCC Valid Till',
                                      _or(formatDate(dto.puccValidTill), '—'),
                                      'Fitness Valid Till',
                                      _or(formatDate(dto.fitnessValidTill),
                                          '—'),
                                    ),
                                    const SizedBox(height: 14),
                                    Pressable(
                                      onTap: () => showAnchoredSupportMenu(
                                        context: context,
                                        anchorKey: _specsKey,
                                        title: 'Full RC Specifications',
                                        body:
                                            'RC Status: ${_or(dto.rcStatus, '—')} • Norms: ${_or(dto.normsType, '—')}',
                                        points: [
                                          'Chassis No.: ${_or(dto.chassisNumber, '—')}',
                                          'Engine No.: ${_or(dto.engineNumber, '—')}',
                                          'Color: ${_or(dto.color, '—')}',
                                          'Seat Capacity: ${_or(dto.seatCapacity, '—')}',
                                          'Road Tax Valid Till: ${_or(dto.taxValidTill, '—')}',
                                        ],
                                      ),
                                      child: Container(
                                        key: _specsKey,
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: AppColors.secondarySurface,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.info_outline_rounded,
                                                size: 16,
                                                color: AppColors.brandContrast),
                                            SizedBox(width: 6),
                                            Text(
                                              'View Engine, Chassis & Tax Info',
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
                              const SizedBox(height: 16),
                              Pressable(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ChallanDetailScreen(
                                        vehicleNumber: widget.carNumber,
                                        chassisNumber: dto.chassisNumber,
                                        engineNumber: dto.engineNumber,
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: AppColors.neumorphicDecoration(
                                      borderRadius: 12),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 42,
                                        height: 42,
                                        decoration:
                                            AppColors.flatIconBadgeDecoration(
                                                borderRadius: 10),
                                        child: Icon(
                                          Icons.receipt_long_outlined,
                                          color: unpaidChallans.isNotEmpty
                                              ? AppColors.error
                                              : AppColors.success,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Pending Challans',
                                              style: TextStyle(
                                                fontFamily: 'HelveticaNeue',
                                                fontSize: 14,
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                            Text(
                                              state.isLoading
                                                  ? 'Checking live challans...'
                                                  : unpaidChallans.isEmpty
                                                      ? 'No pending challans'
                                                      : '${unpaidChallans.length} unpaid • ₹${formatAmount(pendingTotal)}',
                                              style: const TextStyle(
                                                fontFamily: 'HelveticaNeue',
                                                fontSize: 12,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Icon(
                                        Icons.chevron_right_rounded,
                                        color: AppColors.brandContrast,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: Pressable(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => PolicyHistoryScreen(
                                              carNumber: widget.carNumber,
                                            ),
                                          ),
                                        );
                                      },
                                      child: Container(
                                        height: 48,
                                        decoration:
                                            AppColors.neumorphicDecoration(
                                                borderRadius: 10),
                                        alignment: Alignment.center,
                                        child: const Text(
                                          'Policy History',
                                          style: TextStyle(
                                            fontFamily: 'HelveticaNeue',
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: UtilityPrimaryButton(
                                      label: 'Explore Plans',
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => PlanSelectionScreen(
                                              carNumber: widget.carNumber,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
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

  Widget _gridRow(String l1, String v1, String l2, String v2) {
    return Row(
      children: [
        Expanded(child: _tile(l1, v1)),
        const SizedBox(width: 10),
        Expanded(child: _tile(l2, v2)),
      ],
    );
  }

  Widget _tile(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: AppColors.tactileTileDecoration(borderRadius: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
