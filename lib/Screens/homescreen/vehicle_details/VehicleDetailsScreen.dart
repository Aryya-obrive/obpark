import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'PolicyHistoryScreen.dart';
import 'PlanSelectionScreen.dart';
import '../challan/ChallanDetailScreen.dart';
import '../challan/ChallanInfo.dart';
import '../../../data/models/rc_details_dto.dart';
import '../../../providers/vehicle_provider.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';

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
  ConsumerState<VehicleDetailsScreen> createState() => _VehicleDetailsScreenState();
}

class _VehicleDetailsScreenState extends ConsumerState<VehicleDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.carNumber.isEmpty) return;
      // Always start blank: never show a previous car's cached data.
      ref.read(vehicleProvider.notifier).reset();
      _fetchChallans();
      _fetchRcDetails();
    });
  }

  void _fetchRcDetails() {
    ref.read(vehicleProvider.notifier).fetchRcDetails(widget.carNumber);
  }

  void _fetchChallans() {
    final w = widget;
    if (w.chassisNumber.isNotEmpty && w.engineNumber.isNotEmpty) {
      ref.read(vehicleProvider.notifier).fetchChallans(
        rcNumber: w.carNumber,
        chassisNumber: w.chassisNumber,
        engineNumber: w.engineNumber,
      );
    } else {
      ref.read(vehicleProvider.notifier).fetchChallansAdvanced(w.carNumber);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: Stack(
        children: [
          // Dark Green Curved Background
          Container(
            height: 320,
            decoration: const BoxDecoration(
              color: Color(0xFF00392F),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildAppBar(context),
                  const SizedBox(height: 16),
                  _buildHeaderSubtitle(),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: _buildDetailsCard(context),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: _buildPendingChallansCard(),
                  ),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1A817F), Color(0xFF59D0B5)],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PlanSelectionScreen(
                                  carNumber: widget.carNumber,
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'Continue',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const PolicyHistoryScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFF00392F), width: 1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'View Previous Insurance',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF00392F),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CustomBackButton(),
          const Text(
            'Vehicle details',
            style: TextStyle(
              fontFamily: 'Microgramma',
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.headset_mic_outlined, size: 18, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderSubtitle() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.star, color: Colors.white, size: 12),
        SizedBox(width: 8),
        Text(
          'CAR INSURANCE  •  DONE RIGHT',
          style: TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 10,
            color: Colors.white,
            letterSpacing: 1.5,
          ),
        ),
        SizedBox(width: 8),
        Icon(Icons.star, color: Colors.white, size: 12),
      ],
    );
  }

  String _or(String? v, String fallback) =>
      (v == null || v.isEmpty) ? fallback : v;

  String _ownerNumberText(String n) {
    final i = int.tryParse(n);
    if (i == null || n.isEmpty) return '—';
    final suffix = i == 1 ? 'st' : i == 2 ? 'nd' : i == 3 ? 'rd' : 'th';
    return '$i$suffix owner';
  }

  Widget _buildDetailsCard(BuildContext context) {
    final state = ref.watch(vehicleProvider);
    final dto = state.rcDetails;
    final insured = dto?.isInsured ?? false;

    return Container(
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
              height: 220,
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            )
          : dto == null
              ? SizedBox(
                  height: 220,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "Couldn't load vehicle details",
                          style: TextStyle(fontSize: 13, color: Colors.black54),
                        ),
                        TextButton(
                          onPressed: _fetchRcDetails,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
              children: [
                const SizedBox(height: 24),
                const Text(
                  'Vehicle Details',
                  style: TextStyle(
                    fontFamily: 'Microgramma',
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF00392F),
                  ),
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: const BoxDecoration(
                          color: Color(0xFFE4F8EE),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Icon(Icons.directions_car, color: Color(0xFF00392F), size: 30),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _or(dto.vehicleDisplayName, '—'),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Microgramma',
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_or(dto.fuelType, '—')}  •  ${_or(dto.cubicCapacity, '—')} CC',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black54,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    'IND',
                                    style: TextStyle(
                                      fontFamily: 'Microgramma',
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF00392F),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(width: 1, height: 12, color: Colors.grey.shade300),
                                  const SizedBox(width: 8),
                                  Text(
                                    widget.carNumber.isEmpty ? '—' : widget.carNumber,
                                    style: const TextStyle(
                                      fontFamily: 'Microgramma',
                                      fontSize: 12,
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
                ),
                const SizedBox(height: 24),
                const Divider(color: Color(0xFFF0F0F0), height: 1),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Registration',
                        style: TextStyle(
                          fontFamily: 'Microgramma',
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF00392F),
                        ),
                      ),
                      const SizedBox(height: 12),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final tileWidth = (constraints.maxWidth - 12) / 2;
                          return Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              _buildInfoTile(Icons.person_outline, 'Owner Name',
                                  _or(dto.ownerName, '—'), tileWidth),
                              _buildInfoTile(Icons.confirmation_number_outlined, 'Owner Number',
                                  _ownerNumberText(_or(dto.ownerNumber, '')), tileWidth),
                              _buildInfoTile(Icons.calendar_today_outlined, 'Registration Date',
                                  _or(formatDate(dto.registrationDate), '—'), tileWidth),
                              _buildInfoTile(Icons.location_on_outlined, 'RTO',
                                  _or(dto.registeredAt, '—'), tileWidth),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Vehicle Specs',
                        style: TextStyle(
                          fontFamily: 'Microgramma',
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF00392F),
                        ),
                      ),
                      const SizedBox(height: 12),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final tileWidth = (constraints.maxWidth - 12) / 2;
                          return Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              _buildInfoTile(Icons.directions_car_outlined, 'Vehicle Class',
                                  _or(dto.vehicleCategoryDescription, '—'), tileWidth),
                              _buildInfoTile(Icons.local_gas_station_outlined, 'Fuel Type',
                                  _or(dto.fuelType, '—'), tileWidth),
                              _buildInfoTile(Icons.settings_outlined, 'Engine Number',
                                  _or(dto.engineNumber, _or(widget.engineNumber, '—')), tileWidth,
                                  maxLines: null),
                              _buildInfoTile(Icons.link_outlined, 'Chassis Number',
                                  _or(dto.chassisNumber, _or(widget.chassisNumber, '—')), tileWidth,
                                  maxLines: null),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Insurance',
                        style: TextStyle(
                          fontFamily: 'Microgramma',
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF00392F),
                        ),
                      ),
                      const SizedBox(height: 12),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final tileWidth = (constraints.maxWidth - 12) / 2;
                          return Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              _buildInfoTile(
                                Icons.security_outlined,
                                'Status',
                                _or(dto.insuranceStatus, '—'),
                                tileWidth,
                                valueColor: insured ? const Color(0xFF00A95D) : Colors.red.shade400,
                                tileColor: insured ? const Color(0xFFE4F8EE) : const Color(0xFFFFF3E0),
                              ),
                              if (dto.insuranceValidTill.isNotEmpty)
                                _buildInfoTile(Icons.event_outlined, 'Valid Till',
                                    formatDate(dto.insuranceValidTill), tileWidth),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _buildAlertBox(insured, dto),
                const SizedBox(height: 24),
              ],
            ),
    );
  }

  Widget _buildPendingChallansCard() {
    final state = ref.watch(vehicleProvider);
    final pendingAmount = state.challans.where((c) => !c.isPaid).fold<num>(0, (s, c) => s + c.amount) +
        state.advancedChallans.where((c) => !c.isPaid).fold<num>(0, (s, c) => s + c.amount);
    final pendingCount = state.challans.where((c) => !c.isPaid).length +
        state.advancedChallans.where((c) => !c.isPaid).length;

    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pending Challans',
            style: TextStyle(
              fontFamily: 'Microgramma',
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00392F),
            ),
          ),
          const SizedBox(height: 16),
          if (state.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else if (state.error != null) ...[
            Text(
              state.error!,
              style: const TextStyle(fontSize: 13, color: Colors.redAccent),
            ),
            const SizedBox(height: 8),
            TextButton(onPressed: _fetchChallans, child: const Text('Retry')),
          ] else if (state.hasChallans) ...[
            Text(
              '₹$pendingAmount',
              style: const TextStyle(
                fontFamily: 'Microgramma',
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Color(0xFF00392F),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$pendingCount pending challan${pendingCount == 1 ? '' : 's'}',
              style: const TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChallanDetailScreen(
                        vehicleNumber: widget.carNumber,
                        chassisNumber: widget.chassisNumber,
                        engineNumber: widget.engineNumber,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00392F),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'View Challans',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ] else
            const Text(
              'No pending challans',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF00A95D),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value, double width,
      {Color? valueColor, Color? tileColor, int? maxLines = 3}) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tileColor ?? const Color(0xFFF5F8F7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF00392F)),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: Colors.black45),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: maxLines,
            overflow: maxLines == null ? null : TextOverflow.ellipsis,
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

  Widget _buildAlertBox(bool insured, RcDetailsDto? dto) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: insured ? const Color(0xFFE4F8EE) : const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            insured ? Icons.verified_user : Icons.security,
            color: insured ? const Color(0xFF00A95D) : const Color(0xFFE65100),
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  insured ? 'Your vehicle is insured.' : 'Your vehicle is not insured.',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF00392F),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  insured
                      ? 'Policy valid till ${formatDate(dto?.insuranceValidTill ?? '')}.'
                      : 'Get insurance now and stay protected.',
                  style: TextStyle(
                    fontSize: 12,
                    color: insured ? Colors.teal.shade800 : Colors.orange.shade800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
