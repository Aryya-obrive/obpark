// lib/Screens/homescreen/insurance/InsuranceAddOnsScreen.dart
import 'package:flutter/material.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'InsuranceQuotesScreen.dart'; // Next step

class AddOnItem {
  final String title;
  final String description;
  final int price;
  bool isSelected;

  AddOnItem({
    required this.title,
    required this.description,
    required this.price,
    this.isSelected = false,
  });
}

class InsuranceAddOnsScreen extends StatefulWidget {
  const InsuranceAddOnsScreen({super.key});

  @override
  State<InsuranceAddOnsScreen> createState() => _InsuranceAddOnsScreenState();
}

class _InsuranceAddOnsScreenState extends State<InsuranceAddOnsScreen> {
  final List<AddOnItem> _addOns = [
    AddOnItem(
      title: 'Zero Depreciation',
      description: 'Covers full claim amount without depreciation',
      price: 2150,
    ),
    AddOnItem(
      title: 'Roadside Assistance',
      description: '24x7 roadside help anywhere in India',
      price: 750,
    ),
    AddOnItem(
      title: 'Engine Protection',
      description: 'Covers engine damage due to water & oil leak',
      price: 1250,
    ),
    AddOnItem(
      title: 'Return to Invoice',
      description: 'Covers invoice value in total loss/theft',
      price: 1500,
    ),
  ];

  int get _totalPrice {
    return _addOns
        .where((item) => item.isSelected)
        .fold(0, (sum, item) => sum + item.price);
  }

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
                _buildStepIndicator(current: 3),
                const SizedBox(height: 16),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: _buildAddOnsCard(),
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
            'Add-Ons',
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

  Widget _buildAddOnsCard() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enhance your policy',
              style: TextStyle(
                fontFamily: 'Microgramma',
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: Color(0xFF00392F),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Select additional add-ons',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                color: Color(0xFF555555),
              ),
            ),
            const SizedBox(height: 24),
            
            ..._addOns.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: _buildAddOnOption(item, index),
              );
            }),
            
            const SizedBox(height: 16),
            _buildTotalPrice(),
          ],
        ),
      ),
    );
  }

  Widget _buildAddOnOption(AddOnItem item, int index) {
    return GestureDetector(
      onTap: () {
        setState(() {
          item.isSelected = !item.isSelected;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFFEEEEEE),
            width: 1.0,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Checkbox
            Container(
              width: 24,
              height: 24,
              margin: const EdgeInsets.only(top: 2, right: 12),
              decoration: BoxDecoration(
                color: item.isSelected ? const Color(0xFF00392F) : Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: item.isSelected ? const Color(0xFF00392F) : const Color(0xFF00392F),
                  width: 1.5,
                ),
              ),
              child: item.isSelected
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
            ),
            // Texts
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF00392F),
                          ),
                        ),
                      ),
                      Text(
                        '₹ ${item.price}',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF00392F),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.description,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      color: Color(0xFF777777),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalPrice() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFEEEEEE),
          width: 1.0,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Total Add-ons Price',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF555555),
            ),
          ),
          Text(
            '₹ ${_totalPrice.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: Color(0xFF00392F),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16.0).copyWith(bottom: 48.0),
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
              builder: (_) => const InsuranceQuotesScreen(),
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
          child: const Text(
            'Continue',
            style: TextStyle(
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
