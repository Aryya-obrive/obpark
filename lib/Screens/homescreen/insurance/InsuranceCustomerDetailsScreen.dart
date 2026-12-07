// lib/Screens/homescreen/insurance/InsuranceCustomerDetailsScreen.dart
import 'package:flutter/material.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'InsuranceUploadDocumentsScreen.dart';

class InsuranceCustomerDetailsScreen extends StatefulWidget {
  const InsuranceCustomerDetailsScreen({super.key});

  @override
  State<InsuranceCustomerDetailsScreen> createState() => _InsuranceCustomerDetailsScreenState();
}

class _InsuranceCustomerDetailsScreenState extends State<InsuranceCustomerDetailsScreen> {
  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  bool _agreed = true;

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    super.dispose();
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
                const SizedBox(height: 12),
                _buildStepIndicator(current: 5, total: 6),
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
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Enter your details',
                            style: TextStyle(
                              fontFamily: 'Microgramma',
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF00392F),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Policy will be issued in this name',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              color: Color(0xFF777777),
                            ),
                          ),
                          const SizedBox(height: 32),
                          _buildTextField('Full Name', _nameController, hintText: 'e.g. YOUR NAME'),
                          const SizedBox(height: 20),
                          _buildTextField('Mobile Number', _mobileController, isPhone: true, hintText: 'e.g. 9876543210'),
                          const SizedBox(height: 20),
                          _buildTextField('Email Address', _emailController, isEmail: true, hintText: 'e.g. name@example.com'),
                          const SizedBox(height: 32),
                          _buildAgreementCheckbox(),
                        ],
                      ),
                    ),
                  ),
                ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomButton(context),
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
            'Customer Details',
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

  Widget _buildStepIndicator({required int current, required int total}) {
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

  Widget _buildTextField(String label, TextEditingController controller, {bool isPhone = false, bool isEmail = false, String? hintText}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF777777),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: isPhone ? TextInputType.phone : (isEmail ? TextInputType.emailAddress : TextInputType.name),
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF333333),
          ),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: Color(0xFFCCCCCC),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFEEEEEE)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFEEEEEE)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF00392F)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAgreementCheckbox() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => setState(() => _agreed = !_agreed),
          child: Container(
            margin: const EdgeInsets.only(top: 2, right: 12),
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: _agreed ? const Color(0xFF00392F) : Colors.white,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: _agreed ? const Color(0xFF00392F) : const Color(0xFFCCCCCC),
              ),
            ),
            child: _agreed
                ? const Icon(Icons.check, size: 14, color: Colors.white)
                : null,
          ),
        ),
        const Expanded(
          child: Text(
            'I agree to receive calls, SMS and WhatsApp updates related to my policy.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              color: Color(0xFF777777),
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomButton(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16.0).copyWith(bottom: 48.0),
      child: Container(
        decoration: BoxDecoration(
          gradient: _agreed
              ? const LinearGradient(
                  colors: [Color(0xFF1A817F), Color(0xFF59D0B5)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                )
              : null,
          color: _agreed ? null : const Color(0xFFCCCCCC),
          borderRadius: BorderRadius.circular(12),
        ),
        child: ElevatedButton(
          onPressed: _agreed
              ? () {
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const InsuranceUploadDocumentsScreen(),
                  ));
                }
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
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
