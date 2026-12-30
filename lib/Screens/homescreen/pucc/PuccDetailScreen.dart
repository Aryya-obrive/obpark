import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/providers/vehicle_provider.dart';
import 'package:ob_park/widgets/obpark_loader.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import '../challan/ChallanInfo.dart';
import 'PuccBookingScreen.dart';
import 'PuccHistoryScreen.dart';

class PuccDetailScreen extends ConsumerStatefulWidget {
  final String vehicleNumber;
  const PuccDetailScreen({super.key, required this.vehicleNumber});

  @override
  ConsumerState<PuccDetailScreen> createState() => _PuccDetailScreenState();
}

class _PuccDetailScreenState extends ConsumerState<PuccDetailScreen> {
  final GlobalKey _normsKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.vehicleNumber.trim().isEmpty) return;
      ref.read(vehicleProvider.notifier).reset();
      ref.read(vehicleProvider.notifier).fetchRcDetails(widget.vehicleNumber);
    });
  }

  String _or(String? v, String fallback) =>
      (v == null || v.trim().isEmpty) ? fallback : v.trim();

  (String status, Color color) _emissionStatus(DateTime? till) {
    if (till == null) return ('Not Available', AppColors.warning);
    return till.isBefore(DateTime.now())
        ? ('Expired', AppColors.error)
        : ('PASS', AppColors.success);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(vehicleProvider);
    final dto = state.rcDetails;
    final till = DateTime.tryParse(dto?.puccValidTill ?? '');
    final (emission, emissionColor) = _emissionStatus(till);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            UtilityAppBar(
              title: 'PUC Status',
              badgeLabel: widget.vehicleNumber.isEmpty
                  ? null
                  : widget.vehicleNumber.toUpperCase(),
              trailingWidget: Pressable(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PuccHistoryScreen(),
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
              child: state.isRcLoading && dto == null
                  ? const Center(child: ObparkLoader(size: 36))
                  : dto == null
                      ? Padding(
                          padding: const EdgeInsets.all(16),
                          child: Center(
                            child: UtilityEmptyStateCard(
                              icon: Icons.eco_outlined,
                              title: 'Could Not Load PUC Details',
                              message: state.error ??
                                  'Unable to fetch RC/PUCC records for ${widget.vehicleNumber}.',
                              actionLabel: 'Retry',
                              onAction: () => ref
                                  .read(vehicleProvider.notifier)
                                  .fetchRcDetails(widget.vehicleNumber),
                            ),
                          ),
                        )
                      : SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                          child: Column(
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
                                          width: 48,
                                          height: 48,
                                          decoration:
                                              AppColors.flatIconBadgeDecoration(
                                                  borderRadius: 10),
                                          child: Icon(Icons.eco_rounded,
                                              color: emissionColor, size: 24),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                dto.vehicleDisplayName,
                                                style: const TextStyle(
                                                  fontFamily: 'HelveticaNeue',
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),
                                              Text(
                                                dto.rcNumber.isNotEmpty
                                                    ? dto.rcNumber
                                                    : widget.vehicleNumber,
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
                                              horizontal: 10, vertical: 5),
                                          decoration: BoxDecoration(
                                            color: emissionColor.withValues(
                                                alpha: 0.14),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            emission,
                                            style: TextStyle(
                                              fontFamily: 'HelveticaNeue',
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w800,
                                              color: emissionColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Divider(
                                        color: AppColors.frostedDivider,
                                        height: 24),
                                    _row('PUCC Number', _or(dto.puccNumber, '—')),
                                    _row(
                                      'Valid Till',
                                      dto.puccValidTill.isNotEmpty
                                          ? formatDate(dto.puccValidTill)
                                          : '—',
                                    ),
                                    _row('Fuel Type', _or(dto.fuelType, '—')),
                                    _row(
                                        'Emission Norms', _or(dto.normsType, '—')),
                                    _row('Owner', _or(dto.ownerName, '—')),
                                    const SizedBox(height: 12),
                                    Pressable(
                                      onTap: () => showAnchoredSupportMenu(
                                        context: context,
                                        anchorKey: _normsKey,
                                        title: 'PUCC Norms & Renewal',
                                        body:
                                            'A valid Pollution Under Control Certificate (PUCC) is mandatory under the Motor Vehicles Act.',
                                        points: [
                                          'Fuel Type: ${_or(dto.fuelType, '—')}',
                                          'Norms Standard: ${_or(dto.normsType, '—')}',
                                          'Registered RTO: ${_or(dto.registeredAt, '—')}',
                                        ],
                                      ),
                                      child: Container(
                                        key: _normsKey,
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
                                              'View Emission Norms Info',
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
                            ],
                          ),
                        ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: UtilityPrimaryButton(
                label: 'Renew / Book PUC Test',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PuccBookingScreen(
                        vehicleNumber: widget.vehicleNumber,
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

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 12.5,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
