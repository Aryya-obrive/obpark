// lib/Screens/homescreen/insurance/InsuranceCompareSelectedScreen.dart
import 'package:flutter/material.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'InsuranceAllPlansScreen.dart'; // To access PlanModel
import 'InsuranceCustomerDetailsScreen.dart';

class InsuranceCompareSelectedScreen extends StatefulWidget {
  final List<PlanModel> selectedPlans;

  const InsuranceCompareSelectedScreen({super.key, required this.selectedPlans});

  @override
  State<InsuranceCompareSelectedScreen> createState() => _InsuranceCompareSelectedScreenState();
}

class _InsuranceCompareSelectedScreenState extends State<InsuranceCompareSelectedScreen> {
  late List<PlanModel> _currentPlans;
  String? _selectedPlan;

  @override
  void initState() {
    super.initState();
    _currentPlans = List.from(widget.selectedPlans);
    if (_currentPlans.isNotEmpty) {
      // Find OBPARK if it exists, otherwise default to first
      final obparkIndex = _currentPlans.indexWhere((p) => p.providerName == 'OBPARK');
      _selectedPlan = obparkIndex != -1 ? 'OBPARK' : _currentPlans.first.providerName;
    }
  }

  void _removePlan(PlanModel plan) {
    setState(() {
      _currentPlans.remove(plan);
      plan.isSelected = false; // Update the original model's state as well
      if (_selectedPlan == plan.providerName && _currentPlans.isNotEmpty) {
        _selectedPlan = _currentPlans.first.providerName;
      }
    });
    if (_currentPlans.length < 2) {
      // If less than 2 plans remain, pop back to the selection screen
      Navigator.of(context).pop();
    }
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
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: _buildComparisonTable(),
                      ),
                    ),
                  ),
                ),
                _buildBottomButton(),
              ],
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
          const CustomBackButton(),
          Text(
            'Compare (${_currentPlans.length} Plans)',
            style: const TextStyle(
              fontFamily: 'Microgramma',
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 40), // Placeholder to balance the back button
        ],
      ),
    );
  }

  Widget _buildComparisonTable() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Fixed Labels Column
        Container(
          width: 110,
          padding: const EdgeInsets.only(left: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 150), // Match provider card height
              _buildLabelCell('IDV'),
              _buildLabelCell('Own Damage'),
              _buildLabelCell('Third Party\nLiability'),
              _buildLabelCell('Zero Depreciation'),
              _buildLabelCell('Roadside\nAssistance'),
              _buildLabelCell('NCB Protection'),
              _buildLabelCell('Return to Invoice'),
              _buildLabelCell('Claim Settlement\nRatio'),
              const SizedBox(height: 50), // For remove button space
            ],
          ),
        ),
        // Scrollable Providers
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _currentPlans.map((plan) {
                // Mocking some values based on provider name for realism
                final bool isHdfc = plan.providerName == 'HDFC ERGO';
                return _buildProviderColumn(
                  plan: plan,
                  isHighlighted: _selectedPlan == plan.providerName,
                  onTap: () => setState(() => _selectedPlan = plan.providerName),
                  values: [
                    '₹ 9,20,000',
                    'check',
                    '₹ 1 Cr',
                    isHdfc ? 'No' : 'check',
                    isHdfc ? 'No' : 'check',
                    isHdfc ? 'No' : 'Yes',
                    'No',
                    isHdfc ? '94%' : (plan.providerName == 'OBPARK' ? '98%' : '96%'),
                  ],
                );
              }).toList()
                ..add(const SizedBox(width: 16)), // End padding
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLabelCell(String text) {
    return Container(
      height: 60,
      alignment: Alignment.centerLeft,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: Color(0xFF333333),
          height: 1.2,
        ),
      ),
    );
  }

  Widget _buildProviderColumn({
    required PlanModel plan,
    required bool isHighlighted,
    required List<String> values,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 120,
        margin: const EdgeInsets.only(left: 8),
        decoration: BoxDecoration(
        color: isHighlighted ? const Color(0xFFF0FDF4) : Colors.white,
        border: Border.all(
          color: isHighlighted ? const Color(0xFF00392F).withValues(alpha: 0.5) : const Color(0xFFEEEEEE),
          width: isHighlighted ? 1.5 : 1.0,
        ),
        borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
        children: [
          // Header Card
          Container(
            height: 150,
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  plan.providerName,
                  style: TextStyle(
                    fontFamily: 'Microgramma',
                    fontSize: plan.providerName == 'OBPARK' ? 14 : 12,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF00392F),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  plan.planName,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 10,
                    color: Color(0xFF777777),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  '₹ ${plan.price}',
                  style: const TextStyle(
                    fontFamily: 'Microgramma',
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF00392F),
                  ),
                ),
              ],
            ),
          ),
          // Value Cells
          ...values.map((val) => _buildValueCell(val, isHighlighted)),
          // Remove Button
          GestureDetector(
            onTap: () => _removePlan(plan),
            child: Container(
              height: 50,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
              ),
              child: const Text(
                'Remove',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00392F),
                ),
              ),
            ),
          ),
        ],
      ),
    ));
  }

  Widget _buildValueCell(String value, bool isHighlighted) {
    Widget content;
    if (value == 'check') {
      content = const Icon(Icons.check_circle_outline, color: Color(0xFF16A34A), size: 18);
    } else {
      content = Text(
        value,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Color(0xFF333333),
        ),
      );
    }

    return Container(
      height: 60,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Color(0xFFEEEEEE)),
        ),
      ),
      child: content,
    );
  }

  Widget _buildBottomButton() {
    String selectedPlanName = _selectedPlan ?? 'Select';

    return Container(
      padding: const EdgeInsets.all(16.0).copyWith(bottom: 48.0),
      color: Colors.white,
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1A817F), Color(0xFF59D0B5)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: ElevatedButton(
          onPressed: () {
            Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => const InsuranceCustomerDetailsScreen(),
            ));
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
            minimumSize: const Size(double.infinity, 56),
            elevation: 0,
          ),
          child: Text(
            'Select $selectedPlanName Plan',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
