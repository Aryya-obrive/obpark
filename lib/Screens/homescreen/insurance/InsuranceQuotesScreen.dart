// lib/Screens/homescreen/insurance/InsuranceQuotesScreen.dart
import 'package:flutter/material.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'InsuranceAllPlansScreen.dart';
import 'InsuranceCustomerDetailsScreen.dart';

class InsuranceQuotesScreen extends StatefulWidget {
  const InsuranceQuotesScreen({super.key});

  @override
  State<InsuranceQuotesScreen> createState() => _InsuranceQuotesScreenState();
}

class _InsuranceQuotesScreenState extends State<InsuranceQuotesScreen> {
  bool _isOneYear = true; // Toggle state
  String _selectedPlan = 'OBPARK'; // Selection state

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: Stack(
        children: [
          // Dark green curved background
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
            child: Column(
              children: [
                _buildAppBar(context),
                const SizedBox(height: 12),
                _buildStepIndicator(current: 4),
                const SizedBox(height: 16),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: _buildMainContent(),
                  ),
                ),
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
          const Text(
            'Compare Plans',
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

  Widget _buildStepIndicator({required int current}) {
    const total = 6;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40.0),
      child: Row(
        children: [
          Expanded(
            child: Stack(
              children: [
                Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: current / total,
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCFFBF0),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '$current/$total',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Compare & choose the best plan',
                  style: TextStyle(
                    fontFamily: 'Microgramma',
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF00392F),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Select the plan that suits you',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    color: Color(0xFF555555),
                  ),
                ),
                const SizedBox(height: 20),
                _buildToggleSwitch(),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 24),
              child: _buildComparisonTable(),
            ),
          ),
          _buildBottomButton(),
        ],
      ),
    );
  }

  Widget _buildToggleSwitch() {
    return Row(
      children: [
        const Text(
          'Show Prices for',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF555555),
          ),
        ),
        const SizedBox(width: 16),
        Container(
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFEEEEEE)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () => setState(() => _isOneYear = true),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _isOneYear ? const Color(0xFF00392F) : Colors.transparent,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(
                    '1 Year',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: _isOneYear ? Colors.white : const Color(0xFF555555),
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _isOneYear = false),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: !_isOneYear ? const Color(0xFF00392F) : Colors.transparent,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(
                    '3 Years',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: !_isOneYear ? Colors.white : const Color(0xFF555555),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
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
              const SizedBox(height: 162), // Match provider card height + top margin
              _buildLabelCell('IDV'),
              _buildLabelCell('Own Damage'),
              _buildLabelCell('Third Party\nLiability'),
              _buildLabelCell('Zero Depreciation'),
              _buildLabelCell('Roadside\nAssistance'),
              _buildLabelCell('NCB Protection'),
              _buildLabelCell('Claim Settlement\nRatio'),
            ],
          ),
        ),
        // Scrollable Providers
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildProviderColumn(
                  providerName: 'OBPARK',
                  planName: 'Smart Secure',
                  price: '₹ 6,782',
                  isHighlighted: _selectedPlan == 'OBPARK',
                  badge: 'Popular',
                  values: ['₹ 9,20,000', 'check', '₹ 1 Cr', '--', 'check', 'Yes', '98%'],
                  onTap: () => setState(() => _selectedPlan = 'OBPARK'),
                ),
                _buildProviderColumn(
                  providerName: 'Bajaj Allianz',
                  planName: 'Smart Protect',
                  price: '₹ 7,238',
                  isHighlighted: _selectedPlan == 'Bajaj Allianz',
                  badge: null,
                  values: ['₹ 9,20,000', 'check', '₹ 1 Cr', 'check', 'check', 'Yes', '96%'],
                  onTap: () => setState(() => _selectedPlan = 'Bajaj Allianz'),
                ),
                _buildProviderColumn(
                  providerName: 'HDFC ERGO',
                  planName: 'Secure',
                  price: '₹ 7,890',
                  isHighlighted: _selectedPlan == 'HDFC ERGO',
                  badge: null,
                  values: ['₹ 9,20,000', 'check', '₹ 1 Cr', '--', '--', 'No', '94%'],
                  onTap: () => setState(() => _selectedPlan = 'HDFC ERGO'),
                ),
                const SizedBox(width: 16), // End padding
              ],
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
    required String providerName,
    required String planName,
    required String price,
    required bool isHighlighted,
    required String? badge,
    required List<String> values,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 130,
        margin: const EdgeInsets.only(left: 8, top: 12),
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
            height: 170,
            padding: const EdgeInsets.all(12),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      providerName,
                      style: TextStyle(
                        fontFamily: 'Microgramma',
                        fontSize: providerName == 'OBPARK' ? 16 : 14,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF00392F),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      planName,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        color: Color(0xFF777777),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      price,
                      style: const TextStyle(
                        fontFamily: 'Microgramma',
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF00392F),
                      ),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () {},
                      child: const Text(
                        'View Details',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF00392F),
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
                if (badge != null)
                  Positioned(
                    top: -20,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFCFFBF0),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          badge,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF00392F),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Value Cells
          ...values.map((val) => _buildValueCell(val, isHighlighted)),
        ],
      ),
    ));
  }

  Widget _buildValueCell(String value, bool isHighlighted) {
    Widget content;
    if (value == 'check') {
      content = const Icon(Icons.check_circle_outline, color: Color(0xFF00392F), size: 18);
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
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: isHighlighted ? const Color(0xFF00392F).withValues(alpha: 0.2) : const Color(0xFFEEEEEE),
          ),
        ),
      ),
      child: content,
    );
  }

  Widget _buildBottomButton() {
    return Container(
      padding: const EdgeInsets.all(16.0).copyWith(bottom: 48.0),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const InsuranceAllPlansScreen(),
                ));
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF00392F)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text(
                'View All Plans',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00392F),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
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
                  elevation: 0,
                ),
                child: Text(
                  'Select $_selectedPlan',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
