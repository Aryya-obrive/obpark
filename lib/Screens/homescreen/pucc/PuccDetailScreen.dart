import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'PuccBookingScreen.dart';
import 'PuccHistoryScreen.dart';
import '../challan/ChallanInfo.dart';
import '../../../data/models/rc_details_dto.dart';
import '../../../providers/vehicle_provider.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class PuccDetailScreen extends ConsumerStatefulWidget {
  final String vehicleNumber;
  const PuccDetailScreen({super.key, required this.vehicleNumber});

  @override
  ConsumerState<PuccDetailScreen> createState() => _PuccDetailScreenState();
}

class _PuccDetailScreenState extends ConsumerState<PuccDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.vehicleNumber.isEmpty) return;
      ref.read(vehicleProvider.notifier).reset();
      ref.read(vehicleProvider.notifier).fetchRcDetails(widget.vehicleNumber);
    });
  }

  String _or(String? v, String fallback) =>
      (v == null || v.isEmpty) ? fallback : v;

  String _plate() =>
      widget.vehicleNumber.isEmpty ? '—' : widget.vehicleNumber;

  /// Emission status derived from the PUC validity date.
  (String status, Color color) _emissionStatus(DateTime? till) {
    if (till == null) return ('Not Available', Colors.orange.shade800);
    return till.isBefore(DateTime.now())
        ? ('Expired', Colors.red.shade600)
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
      body: Stack(
        children: [
          // Dark Green Header Background
          Container(
            height: 250,
            decoration: const BoxDecoration(
              color: AppColors.brandPrimary,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // App Bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CustomBackButton(),
                        const Text(
                          'PUC Certificate',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            color: AppColors.brandContrast,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        CircleAvatar(
                          backgroundColor: Colors.white,
                          radius: 20,
                          child: const Icon(Icons.headset_mic_outlined, color: Colors.black, size: 20),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Subtitle
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.star, color: AppColors.brandContrast, size: 12),
                      const SizedBox(width: 8),
                      const Text(
                        'PUC MADE EASY  •  DONE RIGHT',
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          color: AppColors.brandContrast,
                          fontSize: 10,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.star, color: AppColors.brandContrast, size: 12),
                    ],
                  ),
                  const SizedBox(height: 30),
                  // Main Card
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: state.isRcLoading && dto == null
                        ? const SizedBox(
                            height: 300,
                            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                          )
                        : dto == null
                            ? SizedBox(
                                height: 300,
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Text(
                                        "Couldn't load PUC details",
                                        style: TextStyle(fontSize: 13, color: Colors.black54),
                                      ),
                                      TextButton(
                                        onPressed: () => ref
                                            .read(vehicleProvider.notifier)
                                            .fetchRcDetails(widget.vehicleNumber),
                                        child: const Text('Retry'),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : _buildDetailsCard(context, dto, emission, emissionColor, till),
                  ),
                  const SizedBox(height: 20),
                  // Buttons below card
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppColors.brandPrimary, AppColors.brandPrimary],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => PuccBookingScreen(vehicleNumber: widget.vehicleNumber),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'Book PUC Test',
                                style: TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  color: AppColors.brandContrast,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const PuccHistoryScreen(),
                                ),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              side: const BorderSide(color: Colors.grey, width: 1),
                            ),
                            child: const Text(
                              'View PUC History',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                color: Colors.grey,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsCard(BuildContext context, RcDetailsDto dto,
      String emission, Color emissionColor, DateTime? till) {
    final valid = till != null && !till.isBefore(DateTime.now());

    return Column(
      children: [
        const Text(
          'Vehicle Details',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 20),
        // Vehicle Info
        Row(
          children: [
            CircleAvatar(
              radius: 35,
              backgroundColor: AppColors.secondarySurface,
              child: const Icon(Icons.directions_car, size: 40, color: AppColors.brandContrast),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _or(dto.vehicleDisplayName, '—'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${_or(dto.fuelType, '—')}  •  ${_or(dto.cubicCapacity, '—')} CC',
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // License Plate
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.secondarySurface,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'IND',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _plate(),
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        // Info tiles: Fuel Type, PUC Number, PUC Expiry Date, Emission Status
        LayoutBuilder(
          builder: (context, constraints) {
            final tileWidth = (constraints.maxWidth - 12) / 2;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _buildInfoTile(
                  Icons.local_gas_station_outlined,
                  'Fuel Type',
                  _or(dto.fuelType, '—'),
                  tileWidth,
                ),
                _buildInfoTile(
                  Icons.qr_code_2,
                  'PUC Number',
                  _or(dto.puccNumber, '—'),
                  tileWidth,
                ),
                _buildInfoTile(
                  Icons.event_outlined,
                  'PUC Expiry Date',
                  till == null ? '—' : formatDate(dto.puccValidTill),
                  tileWidth,
                ),
                _buildInfoTile(
                  Icons.verified_user_outlined,
                  'Emission Status',
                  emission,
                  tileWidth,
                  valueColor: emissionColor,
                  tileColor: emission == 'PASS'
                      ? AppColors.secondarySurface
                      : emission == 'Expired'
                          ? const Color(0xFFFFF3E0)
                          : AppColors.background,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        // Status Banner (derived from expiry date)
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: valid ? AppColors.secondarySurface : const Color(0xFFFFF3E0),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                valid ? Icons.verified_user : Icons.security,
                color: valid ? AppColors.success : AppColors.warning,
                size: 30,
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Text(
                  valid
                      ? 'Your PUC certificate is valid until ${formatDate(dto.puccValidTill)} '
                          '(${till.difference(DateTime.now()).inDays + 1} days remaining).'
                      : till == null
                          ? 'No PUC record found for this vehicle.'
                          : 'Your PUC certificate expired on ${formatDate(dto.puccValidTill)}. '
                              'Renew it now to stay emission-compliant.',
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    color: AppColors.textPrimary,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value, double width,
      {Color? valueColor, Color? tileColor}) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tileColor ?? AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.brandContrast),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: Colors.black45),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: valueColor ?? Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
