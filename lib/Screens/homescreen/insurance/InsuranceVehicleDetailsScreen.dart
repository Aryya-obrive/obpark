import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/providers/vehicle_provider.dart';
import 'package:ob_park/widgets/obpark_loader.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'InsurancePolicyTypeScreen.dart';

class InsuranceVehicleDetailsScreen extends ConsumerStatefulWidget {
  final String carNumber;

  const InsuranceVehicleDetailsScreen({super.key, required this.carNumber});

  @override
  ConsumerState<InsuranceVehicleDetailsScreen> createState() =>
      _InsuranceVehicleDetailsScreenState();
}

class _InsuranceVehicleDetailsScreenState
    extends ConsumerState<InsuranceVehicleDetailsScreen> {
  final GlobalKey _snapshotKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.carNumber.trim().isEmpty) return;
      ref.read(vehicleProvider.notifier).reset();
      ref.read(vehicleProvider.notifier).fetchRcDetails(widget.carNumber);
    });
  }

  String _orDash(String? value) =>
      (value == null || value.trim().isEmpty) ? '—' : value.trim();

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(vehicleProvider);
    final dto = state.rcDetails;
    final isInsured = dto?.isInsured ?? false;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const UtilityAppBar(
              title: 'Vehicle Insurance Status',
              badgeLabel: 'STEP 1 OF 6 • LIVE RC DETAILS',
              supportTitle: 'Live Policy Lookup',
              supportBody:
                  'Vehicle details and active policy dates are retrieved live from VAHAN RC records.',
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
                              title: 'Could Not Load Vehicle Details',
                              message: state.error ??
                                  'Unable to fetch RC records for ${widget.carNumber}. Please check the registration number and try again.',
                              actionLabel: 'Retry',
                              onAction: () => ref
                                  .read(vehicleProvider.notifier)
                                  .fetchRcDetails(widget.carNumber),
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
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 5),
                                          decoration: BoxDecoration(
                                            color: AppColors.brandPrimary
                                                .withValues(alpha: 0.35),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            dto.rcNumber.isNotEmpty
                                                ? dto.rcNumber
                                                : widget.carNumber,
                                            style: const TextStyle(
                                              fontFamily: 'HelveticaNeue',
                                              fontSize: 13,
                                              fontWeight: FontWeight.w900,
                                              color: AppColors.brandContrast,
                                            ),
                                          ),
                                        ),
                                        const Spacer(),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 5),
                                          decoration: BoxDecoration(
                                            color: (isInsured
                                                    ? AppColors.success
                                                    : AppColors.error)
                                                .withValues(alpha: 0.12),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            isInsured
                                                ? 'ACTIVE POLICY'
                                                : 'EXPIRED / MISSING',
                                            style: TextStyle(
                                              fontFamily: 'HelveticaNeue',
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              color: isInsured
                                                  ? AppColors.success
                                                  : AppColors.error,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      dto.vehicleDisplayName,
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 18,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Owner: ${_orDash(dto.ownerName)}',
                                      style: const TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        fontSize: 12.5,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const Divider(
                                        color: AppColors.frostedDivider,
                                        height: 24),
                                    _infoRow('Make & Model',
                                        '${_orDash(dto.maker)} ${_orDash(dto.model)}'),
                                    _infoRow(
                                        'Fuel Type', _orDash(dto.fuelType)),
                                    _infoRow('Manufacturing Date',
                                        _orDash(dto.manufacturingDate)),
                                    _infoRow('Insurer',
                                        _orDash(dto.insuranceCompany)),
                                    _infoRow('Policy No.',
                                        _orDash(dto.insurancePolicyNumber)),
                                    _infoRow('Policy Valid Till',
                                        _orDash(dto.insuranceValidTill)),
                                    const SizedBox(height: 12),
                                    Pressable(
                                      onTap: () => showAnchoredSupportMenu(
                                        context: context,
                                        anchorKey: _snapshotKey,
                                        title: 'Live RC Policy Snapshot',
                                        body:
                                            'Registered at ${_orDash(dto.registeredAt)} • RC Status: ${_orDash(dto.rcStatus)}',
                                        points: [
                                          'Chassis No.: ${_orDash(dto.chassisNumber)}',
                                          'Engine No.: ${_orDash(dto.engineNumber)}',
                                          'PUCC Valid Till: ${_orDash(dto.puccValidTill)}',
                                        ],
                                      ),
                                      child: Container(
                                        key: _snapshotKey,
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
                                              'View RC & Compliance Snapshot',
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
                label: 'Continue to Policy Type',
                enabled: dto != null,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => InsurancePolicyTypeScreen(
                        carNumber: dto?.rcNumber.isNotEmpty == true
                            ? dto!.rcNumber
                            : widget.carNumber,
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

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
