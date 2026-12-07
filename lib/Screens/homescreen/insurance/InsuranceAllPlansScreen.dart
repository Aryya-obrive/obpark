// lib/Screens/homescreen/insurance/InsuranceAllPlansScreen.dart
import 'package:flutter/material.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
// To go back to compare
import 'InsurancePlanDetailsScreen.dart';
import 'InsuranceCompareSelectedScreen.dart';

class PlanModel {
  final String providerName;
  final String planName;
  final String rating;
  final String reviews;
  final String price;
  final int priceValue;
  final Color logoColor;
  final bool isPopular;
  final bool isHighCoverage;
  bool isSelected;

  PlanModel({
    required this.providerName,
    required this.planName,
    required this.rating,
    required this.reviews,
    required this.price,
    required this.priceValue,
    required this.logoColor,
    this.isPopular = false,
    this.isHighCoverage = false,
    this.isSelected = false,
  });
}

class InsuranceAllPlansScreen extends StatefulWidget {
  const InsuranceAllPlansScreen({super.key});

  @override
  State<InsuranceAllPlansScreen> createState() => _InsuranceAllPlansScreenState();
}

class _InsuranceAllPlansScreenState extends State<InsuranceAllPlansScreen> {
  String _selectedFilter = 'All';
  final List<String> _filters = ['All', 'Popular', 'Low Price', 'High Coverage'];

  final List<PlanModel> _plans = [
    PlanModel(
      providerName: 'OBPARK',
      planName: 'Smart Secure',
      rating: '4.8',
      reviews: '533',
      price: '6,782',
      priceValue: 6782,
      logoColor: const Color(0xFF00392F),
      isPopular: true,
      isHighCoverage: true,
    ),
    PlanModel(
      providerName: 'Bajaj Allianz',
      planName: 'Smart Protect',
      rating: '4.6',
      reviews: '412',
      price: '7,238',
      priceValue: 7238,
      logoColor: Colors.blue,
      isSelected: true,
      isPopular: true,
      isHighCoverage: true,
    ),
    PlanModel(
      providerName: 'HDFC ERGO',
      planName: 'Secure',
      rating: '4.5',
      reviews: '396',
      price: '7,890',
      priceValue: 7890,
      logoColor: Colors.red,
      isPopular: false,
      isHighCoverage: true,
    ),
    PlanModel(
      providerName: 'ICICI Lombard',
      planName: 'Elevate',
      rating: '4.4',
      reviews: '298',
      price: '6,925',
      priceValue: 6925,
      logoColor: Colors.orange,
      isPopular: false,
      isHighCoverage: false,
    ),
  ];

  int get _selectedCount => _plans.where((p) => p.isSelected).length;

  List<PlanModel> get _filteredPlans {
    List<PlanModel> list = List.from(_plans);
    if (_selectedFilter == 'Low Price') {
      list = list.where((p) => p.priceValue < 7500).toList();
      list.sort((a, b) => a.priceValue.compareTo(b.priceValue));
    } else if (_selectedFilter == 'Popular') {
      list = list.where((p) => p.isPopular).toList();
    } else if (_selectedFilter == 'High Coverage') {
      list = list.where((p) => p.isHighCoverage).toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: Stack(
        children: [
          // Dark green curved background
          Container(
            height: 220,
            decoration: const BoxDecoration(
              color: Color(0xFF00392F),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(context),
                const SizedBox(height: 16),
                _buildFilterRow(),
                const SizedBox(height: 16),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: _buildPlansList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomButton(),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const CustomBackButton(),
          const Text(
            'All Plans',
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
            child: const Icon(Icons.headset_mic_outlined, size: 20, color: Color(0xFF00392F)),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: [
          ..._filters.map((filter) => _buildFilterChip(filter)),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _selectedFilter == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = label),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00392F) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF00392F) : const Color(0xFFEEEEEE),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF555555),
          ),
        ),
      ),
    );
  }

  Widget _buildPlansList() {
    final plans = _filteredPlans;
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFFFAFAFA),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: plans.length,
        itemBuilder: (context, index) {
          final plan = plans[index];
          return _buildPlanCard(plan);
        },
      ),
    );
  }

  Widget _buildPlanCard(PlanModel plan) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Logo
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: plan.logoColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  plan.providerName.substring(0, 1),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
                ),
              ),
              const SizedBox(width: 12),
              // Name & Rating
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan.providerName,
                      style: const TextStyle(
                        fontFamily: 'Microgramma',
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF333333),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      plan.planName,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: Color(0xFF777777),
                      ),
                    ),
                  ],
                ),
              ),
              // Price & Rating
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        '${plan.rating} (${plan.reviews})',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 10,
                          color: Color(0xFF999999),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '₹ ${plan.price}',
                    style: const TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF00392F),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Color(0xFFEEEEEE), height: 1),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Checkbox
              GestureDetector(
                onTap: () {
                  setState(() {
                    plan.isSelected = !plan.isSelected;
                  });
                },
                child: Row(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: plan.isSelected ? const Color(0xFF00392F) : Colors.white,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: plan.isSelected ? const Color(0xFF00392F) : const Color(0xFFCCCCCC),
                        ),
                      ),
                      child: plan.isSelected
                          ? const Icon(Icons.check, size: 14, color: Colors.white)
                          : null,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Add to Compare',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: Color(0xFF555555),
                      ),
                    ),
                  ],
                ),
              ),
              // View Details Button
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => InsurancePlanDetailsScreen(plan: plan),
                  ));
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFF00392F)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'View Details',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF00392F),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton() {
    final bool isEnabled = _selectedCount >= 2;
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16.0).copyWith(bottom: 48.0),
      child: ElevatedButton(
        onPressed: isEnabled ? () {
          final selectedPlans = _plans.where((p) => p.isSelected).toList();
          Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => InsuranceCompareSelectedScreen(selectedPlans: selectedPlans),
          ));
        } : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: isEnabled ? const Color(0xFF00392F) : const Color(0xFFCCCCCC),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          minimumSize: const Size(double.infinity, 56),
          elevation: 0,
        ),
        child: Text(
          'Compare ($_selectedCount)',
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
