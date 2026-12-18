import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'ChallanInfo.dart';
import 'ChallanPaymentScreen.dart';
import 'ChallanHistoryScreen.dart';
import 'widgets/ChallanCard.dart';
import '../../../providers/vehicle_provider.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/core/theme/app_colors.dart';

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
  ConsumerState<ChallanDetailScreen> createState() => _ChallanDetailScreenState();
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

  @override
  Widget build(BuildContext context) {
    final vs = ref.watch(vehicleProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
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
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: vs.isLoading
                      ? const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(color: AppColors.brandContrast),
                              SizedBox(height: 12),
                              Text(
                                'Fetching live E-Challan records...',
                                style: TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 12,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        )
                      : vs.error != null
                          ? _buildError(vs.error!)
                          : !vs.hasChallans
                              ? _buildEmpty()
                              : _buildContent(vs),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomBackButton(),
              const Text(
                'E-challan',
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
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.star, color: AppColors.brandContrast, size: 12),
            SizedBox(width: 8),
            Text(
              'CAR INSURANCE  •  DONE RIGHT',
              style: TextStyle(
                fontFamily: 'HelveticaNeue',
                color: AppColors.brandContrast,
                fontSize: 10,
                letterSpacing: 1.2,
              ),
            ),
            SizedBox(width: 8),
            Icon(Icons.star, color: AppColors.brandContrast, size: 12),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildContent(VehicleState vs) {
    final challans = vs.advancedChallans.isNotEmpty
        ? vs.advancedChallans.map(ChallanInfo.advanced).toList()
        : vs.challans.map(ChallanInfo.basic).toList();
    final unpaid = challans.where((c) => !c.isPaid).toList();
    final main = unpaid.isNotEmpty ? unpaid.first : challans.first;
    final totalPending = unpaid.fold<num>(0, (sum, c) => sum + c.amount);
    final hasUnpaid = unpaid.isNotEmpty;

    return SingleChildScrollView(
      child: Column(
        children: [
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
            child: Column(
              children: [
                const Text(
                  'Challan Details',
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                if (hasUnpaid)
                  _buildUnpaidBox(totalPending, unpaid.length)
                else
                  _buildAllPaidBox(),
                const SizedBox(height: 24),
                _buildVehicleCard(),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: _infoCell(Icons.receipt_long, 'Challan No.', main.challanNumber),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _infoCell(Icons.calendar_month, 'Challan Date', formatDate(main.date)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _infoCell(Icons.account_balance, 'RTO', main.rto ?? '-'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _infoCell(
                        Icons.account_balance_wallet_outlined,
                        'Amount',
                        '₹${formatAmount(main.amount)}',
                        highlight: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _fullSection(
                  Icons.location_on_outlined,
                  'Offence Location',
                  main.place ?? main.state,
                ),
                const SizedBox(height: 12),
                _fullSection(Icons.speed, 'Offence', main.offenseDetails),
                const SizedBox(height: 24),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'All Challans',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ...challans.map(_buildChallanCard),
                const SizedBox(height: 24),
                if (hasUnpaid)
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
                              builder: (context) => ChallanPaymentScreen(
                                challanAmount: main.amount.toInt(),
                                vehicleNumber: widget.vehicleNumber,
                                challanNo: main.challanNumber,
                              ),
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
                          'Pay Now',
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
                if (hasUnpaid) const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChallanHistoryScreen(vehicleNumber: widget.vehicleNumber),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: AppColors.brandPrimary, width: 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'View Challan History',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        color: AppColors.textPrimary,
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
    );
  }

  Widget _buildUnpaidBox(num totalPending, int count) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5F5),
        border: Border.all(color: Colors.red.shade100),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 20),
              const SizedBox(width: 8),
              Text(
                '$count Unpaid Challan${count > 1 ? 's' : ''} Found',
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Pending Amount',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  color: Colors.black87,
                  fontSize: 14,
                ),
              ),
              Text(
                '₹${formatAmount(totalPending)}',
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAllPaidBox() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        border: Border.all(color: Colors.green.shade100),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        children: [
          Icon(Icons.check_circle, color: Colors.green, size: 20),
          SizedBox(width: 8),
          Text(
            'All challans paid',
            style: TextStyle(
              fontFamily: 'HelveticaNeue',
              color: Colors.green,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleCard() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: const BoxDecoration(
            color: AppColors.secondarySurface,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.directions_car, color: AppColors.brandContrast, size: 28),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Maruti Suzuki Dzire',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Petrol  •  ${widget.vehicleNumber}',
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: Colors.green.shade800,
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: const Text(
                        'IND',
                        style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      widget.vehicleNumber,
                      style: const TextStyle(
                        fontFamily: 'HelveticaNeue',
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChallanCard(ChallanInfo c) {
    return ChallanCard(challan: c);
  }

  Widget _buildError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontFamily: 'HelveticaNeue', color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.brandPrimary, AppColors.brandPrimary],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ElevatedButton(
                onPressed: _fetch,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                ),
                child: const Text('Retry', style: TextStyle(color: AppColors.brandContrast)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off, color: Colors.grey, size: 48),
          SizedBox(height: 12),
          Text(
            'No challans found for this vehicle',
            style: TextStyle(fontFamily: 'HelveticaNeue', color: Colors.grey, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _infoCell(IconData icon, String label, String value, {bool highlight = false}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: highlight ? AppColors.secondarySurface : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.brandContrast, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    color: Colors.grey,
                    fontSize: 9,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value.isEmpty ? '—' : value,
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    color: Colors.black87,
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Full-width section for long text (location, offence) — never truncated.
  Widget _fullSection(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(color: AppColors.secondarySurface, shape: BoxShape.circle),
          child: Icon(icon, color: AppColors.brandContrast, size: 16),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  color: Colors.grey,
                  fontSize: 9,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value.isEmpty ? '—' : value,
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  color: Colors.black87,
                  fontSize: 12.5,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
