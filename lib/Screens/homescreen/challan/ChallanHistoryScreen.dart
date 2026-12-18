import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'ChallanInfo.dart';
import 'widgets/ChallanCard.dart';
import '../../../providers/vehicle_provider.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class ChallanHistoryScreen extends ConsumerStatefulWidget {
  final String vehicleNumber;

  const ChallanHistoryScreen({super.key, required this.vehicleNumber});

  @override
  ConsumerState<ChallanHistoryScreen> createState() => _ChallanHistoryScreenState();
}

class _ChallanHistoryScreenState extends ConsumerState<ChallanHistoryScreen> {
  String _selectedTab = 'All';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _fetch();
    });
  }

  void _fetch() {
    ref.read(vehicleProvider.notifier).fetchChallansAdvanced(widget.vehicleNumber);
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
      backgroundColor: AppColors.brandPrimary,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.white,
                    radius: 20,
                    child: CustomBackButton(),
                  ),
                  const Text(
                    'E-challan',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      color: AppColors.brandContrast,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  CircleAvatar(
                    backgroundColor: Colors.white,
                    radius: 20,
                    child: IconButton(
                      icon: const Icon(Icons.headset_mic_outlined, color: Colors.black, size: 20),
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Row(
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
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(32),
                    topRight: Radius.circular(32),
                  ),
                ),
                child: vs.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : vs.error != null
                        ? _buildError(vs.error!)
                        : challans.isEmpty
                            ? _buildEmpty()
                            : Column(
                                children: [
                                  const SizedBox(height: 24),
                                  const Text(
                                    'Challan History',
                                    style: TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      color: AppColors.textPrimary,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  _buildTabs(),
                                  const SizedBox(height: 24),
                                  Expanded(
                                    child: filtered.isEmpty
                                        ? _buildEmpty()
                                        : ListView.builder(
                                            padding: const EdgeInsets.symmetric(horizontal: 24.0),
                                            itemCount: filtered.length,
                                            itemBuilder: (context, index) => _buildCard(filtered[index]),
                                          ),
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

  Widget _buildTabs() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: ['All', 'Paid', 'Unpaid'].map(_buildTabItem).toList(),
      ),
    );
  }

  Widget _buildTabItem(String title) {
    bool isSelected = _selectedTab == title;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTab = title;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.brandPrimary : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                fontFamily: 'HelveticaNeue',
                color: isSelected ? AppColors.brandContrast : AppColors.textPrimary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(ChallanInfo c) {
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
          Icon(Icons.receipt_long_outlined, color: Colors.grey, size: 48),
          SizedBox(height: 12),
          Text(
            'No challans found',
            style: TextStyle(fontFamily: 'HelveticaNeue', color: Colors.grey, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
