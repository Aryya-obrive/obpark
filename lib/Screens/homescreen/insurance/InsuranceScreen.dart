import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';import 'InsuranceVehicleDetailsScreen.dart';

class InsuranceScreen extends StatefulWidget {
  const InsuranceScreen({super.key});

  @override
  State<InsuranceScreen> createState() => _InsuranceScreenState();
}

class _InsuranceScreenState extends State<InsuranceScreen> {
  final TextEditingController _carNumberController = TextEditingController();

  @override
  void dispose() {
    _carNumberController.dispose();
    super.dispose();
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
                    child: _buildInputCard(),
                  ),
                  const SizedBox(height: 32),
                  _buildSectionHeader('Exclusive OBPARK Benefits'),
                  const SizedBox(height: 16),
                  _buildBenefitsRow(),
                  const SizedBox(height: 32),
                  _buildSectionHeader('Renew your insurance in 90 second'),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: _buildStepperCard(),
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
            'Insurance',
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

  Widget _buildHeaderSubtitle() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.star, color: Colors.white, size: 12),
        SizedBox(width: 8),
        Text(
          'CAR INSURANCE • DONE RIGHT',
          style: TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 12,
            color: Colors.white,
            letterSpacing: 1.2,
          ),
        ),
        SizedBox(width: 8),
        Icon(Icons.star, color: Colors.white, size: 12),
      ],
    );
  }

  Widget _buildInputCard() {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            'Insure your car with',
            style: TextStyle(
              fontFamily: 'Microgramma',
              fontSize: 16,
              color: Color(0xFFAAAAAA),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'OBPARK',
            style: TextStyle(
              fontFamily: 'Microgramma',
              fontSize: 32,
              fontWeight: FontWeight.w900,
              color: Color(0xFF00392F),
            ),
          ),
          const SizedBox(height: 24),
          
          // License Plate Input
          Container(
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFEEEEEE)),
            ),
            child: Row(
              children: [
                Container(
                  width: 80,
                  decoration: const BoxDecoration(
                    color: Color(0xFF00392F),
                    borderRadius: BorderRadius.horizontal(left: Radius.circular(7)),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'IND',
                    style: TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: _carNumberController,
                    textCapitalization: TextCapitalization.characters,
                    inputFormatters: [
                      UpperCaseTextFormatter(),
                    ],
                    style: const TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF555555),
                      letterSpacing: 2.0,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'HP210I1234',
                      hintStyle: TextStyle(
                        fontFamily: 'Microgramma',
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFDDDDDD),
                        letterSpacing: 2.0,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          Container(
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
                final carNumber = _carNumberController.text.trim();
                if (carNumber.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter car number')),
                  );
                  return;
                }
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => InsuranceVehicleDetailsScreen(carNumber: carNumber),
                ));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
                minimumSize: const Size(double.infinity, 50),
                elevation: 0,
              ),
              child: const Text(
                'Check Quotes',
                style: TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          
          // Glowing text container below the button
          Transform.translate(
            offset: const Offset(0, -5), // Slide it up under the button slightly
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFCFFBF0),
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
              ),
              child: const Text(
                'Price starting from ₹100/-',
                style: TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF555555),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: [
          Expanded(child: Container(height: 1, color: const Color(0xFFCCCCCC))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              title,
              style: const TextStyle(
                fontFamily: 'Microgramma',
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: Color(0xFF00392F),
              ),
            ),
          ),
          Expanded(child: Container(height: 1, color: const Color(0xFFCCCCCC))),
        ],
      ),
    );
  }

  Widget _buildBenefitsRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: [
          _buildBenefitCard(),
          const SizedBox(width: 16),
          _buildBenefitCard(),
          const SizedBox(width: 16),
          _buildBenefitCard(),
        ],
      ),
    );
  }

  Widget _buildBenefitCard() {
    return Container(
      width: 110,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Color(0xFFE8FCEB),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.percent, color: Color(0xFF00392F), size: 20),
          ),
          const SizedBox(height: 16),
          const Text(
            '12000+\npolicies issued',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Microgramma',
              fontSize: 10,
              color: Color(0xFF555555),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepperCard() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildStepItem(Icons.article_outlined, 'Select\nPlan'),
          const Icon(Icons.chevron_right, color: Color(0xFFCCCCCC)),
          _buildStepItem(Icons.contactless_outlined, 'Complete\nPayment'),
          const Icon(Icons.chevron_right, color: Color(0xFFCCCCCC)),
          _buildStepItem(Icons.upload_file, 'Upload\nDocuments'),
          const Icon(Icons.chevron_right, color: Color(0xFFCCCCCC)),
          _buildStepItem(Icons.verified_user, 'Policy\nGenerated', isGreen: true),
        ],
      ),
    );
  }

  Widget _buildStepItem(IconData iconData, String title, {bool isGreen = false}) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isGreen ? const Color(0xFFD1F3E9) : const Color(0xFFF5F5F5),
            shape: BoxShape.circle,
          ),
          child: Icon(
            iconData,
            color: isGreen ? const Color(0xFF00392F) : const Color(0xFF00392F),
            size: 20,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 9,
            color: Color(0xFF555555),
          ),
        ),
      ],
    );
  }
}

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}
