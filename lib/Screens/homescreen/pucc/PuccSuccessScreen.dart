import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/providers/pucc_provider.dart';
import 'package:ob_park/providers/vehicle_provider.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'PuccHistoryScreen.dart';

class PuccSuccessScreen extends ConsumerStatefulWidget {
  final String vehicleNumber;

  const PuccSuccessScreen({super.key, required this.vehicleNumber});

  @override
  ConsumerState<PuccSuccessScreen> createState() => _PuccSuccessScreenState();
}

class _PuccSuccessScreenState extends ConsumerState<PuccSuccessScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final rc = ref.read(vehicleProvider).rcDetails;
      final certNo = rc?.puccNumber.trim() ?? '';
      if (certNo.isNotEmpty) {
        final validTillDt = DateTime.tryParse(rc?.puccValidTill ?? '');
        final isPuccValid =
            validTillDt != null && !validTillDt.isBefore(DateTime.now());
        ref.read(puccHistoryProvider.notifier).addRecord(
              PuccRecord(
                certificateNo: certNo,
                dateOfGeneration: rc?.registrationDate ?? '—',
                validTill: rc?.puccValidTill ?? '—',
                status: isPuccValid ? 'PASS' : 'EXPIRED',
              ),
            );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final rc = ref.watch(vehicleProvider).rcDetails;
    final certNo =
        (rc?.puccNumber.trim().isNotEmpty == true) ? rc!.puccNumber : 'Pending';
    final validTill =
        (rc?.puccValidTill.trim().isNotEmpty == true) ? rc!.puccValidTill : '—';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const UtilityAppBar(title: 'PUC Booking'),
              const Spacer(),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: AppColors.neumorphicDecoration(borderRadius: 14),
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: AppColors.flatIconBadgeDecoration(isCircle: true),
                      child: const Icon(
                        Icons.verified_rounded,
                        color: AppColors.success,
                        size: 44,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'PUC Appointment Confirmed',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _row('Vehicle No.', widget.vehicleNumber.toUpperCase()),
                    _row('Certificate No.', certNo),
                    _row('Valid Till', validTill),
                  ],
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: Pressable(
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PuccHistoryScreen(),
                          ),
                        );
                      },
                      child: Container(
                        height: 52,
                        decoration:
                            AppColors.neumorphicDecoration(borderRadius: 10),
                        alignment: Alignment.center,
                        child: const Text(
                          'PUC History',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 14,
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
                      label: 'Home',
                      onPressed: () => Navigator.of(context)
                          .popUntil((route) => route.isFirst),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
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
