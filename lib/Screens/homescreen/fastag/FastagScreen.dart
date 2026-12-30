import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/data/models/fastag_dto.dart';
import 'package:ob_park/data/services/customer_garage_service.dart';
import 'package:ob_park/providers/vehicle_provider.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import 'FastagPaymentGatewayScreen.dart';

class FastagScreen extends ConsumerStatefulWidget {
  const FastagScreen({super.key});

  @override
  ConsumerState<FastagScreen> createState() => _FastagScreenState();
}

class _FastagScreenState extends ConsumerState<FastagScreen> {
  static const List<String> _cities = [
    'Delhi',
    'Mumbai',
    'Bengaluru',
    'Chennai',
    'Kolkata',
    'Hyderabad',
  ];
  static const List<String> _vehicleTypes = [
    'Car / Jeep / Van',
    'LCV',
    'Bus / Truck',
    'Multi-Axle',
  ];

  String? _origin;
  String? _destination;
  String? _vehicleType;
  bool _isRecharging = false;

  final TextEditingController _vehicleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final GlobalKey _transactionsKey = GlobalKey();
  final GlobalKey _originKey = GlobalKey();
  final GlobalKey _destinationKey = GlobalKey();
  final GlobalKey _vehicleTypeKey = GlobalKey();

  List<CustomerVehicleDto>? _savedVehicles;

  @override
  void initState() {
    super.initState();
    _loadSavedVehicles();
  }

  Future<void> _loadSavedVehicles() async {
    try {
      final list = await CustomerGarageService().getVehicles();
      if (!mounted) return;
      setState(() => _savedVehicles = list);
      if (_vehicleController.text.isEmpty && list.isNotEmpty) {
        final def = list.firstWhere((v) => v.isDefault, orElse: () => list.first);
        _vehicleController.text = def.registrationNumber;
      }
    } catch (_) {
      if (mounted) setState(() => _savedVehicles = const []);
    }
  }

  @override
  void dispose() {
    _vehicleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _onCheckFastag() {
    final vehicleNo = _vehicleController.text.trim().toUpperCase();
    if (vehicleNo.isEmpty) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(content: Text('Please enter a vehicle registration number')),
        );
      return;
    }
    _vehicleController.text = vehicleNo;
    ref.read(vehicleProvider.notifier).fetchFastag(vehicleNo);
  }

  void _scrollToTransactions() {
    final ctx = _transactionsKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 350),
        alignment: 0.2,
      );
    }
  }

  Future<void> _onAddMoney() async {
    final enteredAmount = double.tryParse(_amountController.text.trim()) ?? 0.0;
    if (enteredAmount <= 0) return;
    final success = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => FastagPaymentGatewayScreen(
          amount: enteredAmount,
          vehicleNo: _vehicleController.text.trim().isNotEmpty
              ? _vehicleController.text.trim()
              : 'NEW FASTAG',
        ),
      ),
    );
    if (success == true && mounted) {
      setState(() {
        _isRecharging = false;
        _amountController.clear();
      });
      if (_vehicleController.text.trim().isNotEmpty) {
        await ref
            .read(vehicleProvider.notifier)
            .fetchFastag(_vehicleController.text.trim());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(vehicleProvider);
    final fastag = state.fastag;
    final balance = state.fastagBalance;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const UtilityAppBar(
              title: 'FASTag',
              badgeLabel: 'FASTAG • LIVE TOLL & WALLET',
              supportTitle: 'FASTag Assistance',
              supportBody:
                  'Check live FASTag balance, issuer bank status, and recent NHAI toll plaza transactions.',
              supportPoints: [
                'Tap the vehicle icon in the plate field to select a saved garage vehicle.',
                'Tap Recharge to top up your FASTag wallet.',
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    UtilityPlateEntryCard(
                      kicker: 'Check FASTag balance & tolls with',
                      ctaLabel: 'Check FASTag',
                      controller: _vehicleController,
                      savedVehicles: _savedVehicles,
                      onSubmit: _onCheckFastag,
                    ),
                    if (state.isLoading) ...[
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: const LinearProgressIndicator(
                          color: AppColors.brandContrast,
                          backgroundColor: Color(0xFFE0E7E4),
                          minHeight: 3,
                        ),
                      ),
                    ],
                    if (state.error != null) ...[
                      const SizedBox(height: 14),
                      _buildError(state.error!),
                    ],
                    if (fastag != null) ...[
                      const SizedBox(height: 18),
                      _buildFastagDetailsCard(fastag, balance),
                    ],
                    const SizedBox(height: 18),
                    if (_isRecharging)
                      _buildRechargeCard()
                    else ...[
                      _buildWalletCard(balance),
                      if (fastag != null) ...[
                        const SizedBox(height: 18),
                        _buildTransactionsCard(fastag),
                      ],
                      const SizedBox(height: 18),
                      _buildTollCalculatorCard(),
                      const SizedBox(height: 18),
                      _buildIssueNewFastagCard(),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(String error) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFDECEC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF5C6C6)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              error,
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 12.5,
                color: AppColors.error,
              ),
            ),
          ),
          TextButton(
            onPressed: _onCheckFastag,
            child: const Text(
              'Retry',
              style: TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFastagDetailsCard(
    FastagV2ResponseDto fastag,
    FastagBalanceResponseDto? balance,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppColors.neumorphicDecoration(borderRadius: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'FASTag Details',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              _buildStatusPill(fastag.status),
            ],
          ),
          const Divider(height: 22, color: AppColors.frostedDivider),
          _buildDetailRow('Issuer Bank', fastag.bankName),
          _buildDetailRow('Tag ID', fastag.tagId),
          _buildDetailRow('Vehicle Class', balance?.vehicleClassDesc ?? ''),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 106,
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
              value.isEmpty ? 'N/A' : value,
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

  Widget _buildStatusPill(String status) {
    final label = status.isEmpty ? 'Unknown' : status;
    final s = label.toLowerCase();
    final Color bg;
    final Color fg;
    if (s.contains('active')) {
      bg = AppColors.brandPrimary.withValues(alpha: 0.24);
      fg = AppColors.brandContrast;
    } else if (s.contains('inactive') ||
        s.contains('block') ||
        s.contains('closed') ||
        s.contains('suspend')) {
      bg = const Color(0xFFFDECEC);
      fg = AppColors.error;
    } else {
      bg = const Color(0xFFFFF4E5);
      fg = const Color(0xFFB76E00);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontFamily: 'HelveticaNeue',
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: fg,
        ),
      ),
    );
  }

  Widget _buildWalletCard(FastagBalanceResponseDto? balance) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppColors.neumorphicDecoration(borderRadius: 12),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: AppColors.flatIconBadgeDecoration(borderRadius: 10),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: AppColors.brandContrast,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Wallet Balance',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      balance != null
                          ? '₹${balance.balance.toStringAsFixed(2)}'
                          : 'Check vehicle to fetch balance',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: balance != null ? 18 : 12.5,
                        fontWeight: FontWeight.w800,
                        color: balance != null
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Pressable(
                onTap: () => setState(() => _isRecharging = true),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration:
                      AppColors.skeuomorphicCtaDecoration(borderRadius: 10),
                  child: const Text(
                    'Recharge',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.brandContrast,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 24, color: AppColors.frostedDivider),
          InkWell(
            onTap: _scrollToTransactions,
            borderRadius: BorderRadius.circular(8),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Text(
                    'Wallet & Toll Transactions',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Spacer(),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: AppColors.brandContrast,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsCard(FastagV2ResponseDto fastag) {
    return Container(
      key: _transactionsKey,
      padding: const EdgeInsets.all(16),
      decoration: AppColors.neumorphicDecoration(borderRadius: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent Toll Transactions',
            style: TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          if (fastag.transactions.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'No toll transactions found for this vehicle.',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                ),
              ),
            )
          else
            ...fastag.transactions.map(_buildTransactionItem),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(FastagTransactionDto txn) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: AppColors.flatIconBadgeDecoration(borderRadius: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            txn.tollPlazaName.isEmpty ? 'Toll Plaza' : txn.tollPlazaName,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            _formatDateTime(txn.transactionDateTime),
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 11.5,
              color: AppColors.textSecondary,
            ),
          ),
          if (txn.laneDirection.isNotEmpty || txn.vehicleType.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (txn.laneDirection.isNotEmpty) _buildChip(txn.laneDirection),
                if (txn.vehicleType.isNotEmpty) _buildChip(txn.vehicleType),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFDCE3E0)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'HelveticaNeue',
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  String _formatDateTime(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}, $hour:$minute $period';
  }

  Widget _buildRechargeCard() {
    final currentInput = double.tryParse(_amountController.text.trim()) ?? 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppColors.neumorphicDecoration(borderRadius: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: AppColors.flatIconBadgeDecoration(borderRadius: 10),
                child: const Icon(
                  Icons.account_balance_wallet_rounded,
                  color: AppColors.brandContrast,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Recharge FASTag Wallet',
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _isRecharging = false),
                icon: const Icon(
                  Icons.close_rounded,
                  size: 19,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '₹${currentInput > 0 ? currentInput.toStringAsFixed(0) : "0"}',
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [100, 200, 500, 1000, 2000].map((amt) {
              final selected = currentInput == amt.toDouble();
              return Pressable(
                onTap: () =>
                    setState(() => _amountController.text = amt.toString()),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.brandPrimary.withValues(alpha: 0.25)
                        : AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: selected
                          ? AppColors.brandPrimary
                          : const Color(0xFFDCE3E0),
                    ),
                  ),
                  child: Text(
                    '₹$amt',
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandContrast,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFDCE3E0)),
            ),
            child: TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              decoration: const InputDecoration(
                hintText: 'Enter custom amount',
                hintStyle: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 13.5,
                  color: AppColors.textSecondary,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(height: 16),
          UtilityPrimaryButton(
            label: 'Proceed to Pay',
            onPressed: currentInput > 0 ? _onAddMoney : null,
          ),
        ],
      ),
    );
  }

  Widget _buildTollCalculatorCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppColors.neumorphicDecoration(borderRadius: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Toll Fare Estimator',
            style: TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildSelectorBox(
                  key: _originKey,
                  label: 'Origin',
                  value: _origin,
                  onTap: () async {
                    final picked = await showAnchoredOptionMenu<String>(
                      context: context,
                      anchorKey: _originKey,
                      title: 'Select Origin City',
                      options: _cities
                          .map((c) => (value: c, label: c, subtitle: null, icon: null))
                          .toList(),
                      selectedValue: _origin,
                    );
                    if (picked != null && mounted) {
                      setState(() => _origin = picked);
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              Pressable(
                onTap: () {
                  setState(() {
                    final temp = _origin;
                    _origin = _destination;
                    _destination = temp;
                  });
                },
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: AppColors.flatIconBadgeDecoration(
                    isCircle: true,
                    color: AppColors.brandPrimary.withValues(alpha: 0.25),
                    borderColor: AppColors.brandPrimary,
                  ),
                  child: const Icon(
                    Icons.swap_horiz_rounded,
                    color: AppColors.brandContrast,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSelectorBox(
                  key: _destinationKey,
                  label: 'Destination',
                  value: _destination,
                  onTap: () async {
                    final picked = await showAnchoredOptionMenu<String>(
                      context: context,
                      anchorKey: _destinationKey,
                      title: 'Select Destination',
                      options: _cities
                          .map((c) => (value: c, label: c, subtitle: null, icon: null))
                          .toList(),
                      selectedValue: _destination,
                    );
                    if (picked != null && mounted) {
                      setState(() => _destination = picked);
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildSelectorBox(
            key: _vehicleTypeKey,
            label: 'Vehicle Class',
            value: _vehicleType,
            onTap: () async {
              final picked = await showAnchoredOptionMenu<String>(
                context: context,
                anchorKey: _vehicleTypeKey,
                title: 'Select Vehicle Class',
                options: _vehicleTypes
                    .map((c) => (value: c, label: c, subtitle: null, icon: null))
                    .toList(),
                selectedValue: _vehicleType,
              );
              if (picked != null && mounted) {
                setState(() => _vehicleType = picked);
              }
            },
          ),
          const SizedBox(height: 14),
          UtilityPrimaryButton(
            label: 'Estimate Highway Toll',
            onPressed: (_origin != null &&
                    _destination != null &&
                    _origin != _destination &&
                    _vehicleType != null)
                ? () {
                    ScaffoldMessenger.of(context)
                      ..clearSnackBars()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            'NHAI corridor toll lookup ($_origin → $_destination) depends on live plaza tariff sync.',
                          ),
                        ),
                      );
                  }
                : null,
          ),
          const SizedBox(height: 14),
          const Text(
            '• Toll fare applies to National Highways only and depends on selected corridor.',
            style: TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 11.5,
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectorBox({
    required GlobalKey key,
    required String label,
    required String? value,
    required VoidCallback onTap,
  }) {
    return Pressable(
      onTap: onTap,
      child: Container(
        key: key,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFDCE3E0)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                value ?? label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 12.5,
                  fontWeight: value != null ? FontWeight.w700 : FontWeight.w500,
                  color: value != null
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                ),
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: AppColors.brandContrast,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIssueNewFastagCard() {
    return Pressable(
      onTap: () {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            const SnackBar(
              content: Text('New FASTag issuance is launching soon in OBPARK.'),
            ),
          );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: AppColors.neumorphicDecoration(borderRadius: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              padding: const EdgeInsets.all(8),
              decoration: AppColors.flatIconBadgeDecoration(borderRadius: 10),
              child: Image.asset(
                'assets/images/listed_services_new/fastag.png',
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Issue New FASTag',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Order a new NHAI-compliant tag for your vehicle',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 11.5,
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
    );
  }
}
