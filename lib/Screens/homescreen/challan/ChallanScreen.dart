import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'ChallanDetailScreen.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';

class ChallanScreen extends StatefulWidget {
  const ChallanScreen({super.key});

  @override
  State<ChallanScreen> createState() => _ChallanScreenState();
}

class _ChallanScreenState extends State<ChallanScreen> {
  final TextEditingController _vehicleNoController = TextEditingController();

  @override
  void dispose() {
    _vehicleNoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      body: Stack(
        children: [
          // Dark Green Header Background
          Container(
            height: 250,
            decoration: const BoxDecoration(
              color: Color(0xFF00392F),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // App Bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CustomBackButton(),
                        const Text(
                          'E-challan',
                          style: TextStyle(
                            fontFamily: 'Microgramma',
                            color: Colors.white,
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
                  // Subtitle
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.star, color: Colors.white, size: 12),
                      const SizedBox(width: 8),
                      const Text(
                        'CAR INSURANCE  •  DONE RIGHT',
                        style: TextStyle(
                          fontFamily: 'Microgramma',
                          color: Colors.white70,
                          fontSize: 10,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.star, color: Colors.white, size: 12),
                    ],
                  ),
                  const SizedBox(height: 30),
                  
                  // Main Card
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
                          'Pay your e-challan with',
                          style: TextStyle(
                            fontFamily: 'Microgramma',
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'OBPARK',
                          style: TextStyle(
                            fontFamily: 'Microgramma',
                            color: Color(0xFF00392F),
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 30),

                        // Vehicle Number Input
                        Container(
                          height: 55,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300, width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 70,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF00392F),
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(10),
                                    bottomLeft: Radius.circular(10),
                                  ),
                                ),
                                child: const Center(
                                  child: Text(
                                    'IND',
                                    style: TextStyle(
                                      fontFamily: 'Microgramma',
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: TextField(
                                  controller: _vehicleNoController,
                                  textCapitalization: TextCapitalization.characters,
                                  inputFormatters: [
                                    TextInputFormatter.withFunction((oldValue, newValue) {
                                      return newValue.copyWith(text: newValue.text.toUpperCase());
                                    }),
                                  ],
                                  style: const TextStyle(
                                    fontFamily: 'Microgramma',
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 2,
                                  ),
                                  decoration: const InputDecoration(
                                    hintText: 'HP21011234',
                                    hintStyle: TextStyle(color: Colors.grey),
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.symmetric(horizontal: 16),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Check Challan Button
                        SizedBox(
                          width: double.infinity,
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
                                if (_vehicleNoController.text.isNotEmpty) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ChallanDetailScreen(
                                        vehicleNumber: _vehicleNoController.text,
                                      ),
                                    ),
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Please enter a vehicle number')),
                                  );
                                }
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
                                'Check Challan',
                                style: TextStyle(
                                  fontFamily: 'Microgramma',
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Instant status container
                        Transform.translate(
                          offset: const Offset(0, -5),
                          child: Container(
                            width: 220,
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE0F7FA), // Light cyan color
                              borderRadius: const BorderRadius.only(
                                bottomLeft: Radius.circular(12),
                                bottomRight: Radius.circular(12),
                              ),
                            ),
                            child: const Center(
                              child: Text(
                                'Instant status and payment',
                                style: TextStyle(
                                  fontFamily: 'Microgramma',
                                  color: Colors.teal,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 30),

                        // Exclusive OBPARK Benefits Divider
                        _buildDividerText('Exclusive OBPARK Benefits'),
                        const SizedBox(height: 20),

                        // Benefits Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildBenefitCard(),
                            _buildBenefitCard(),
                            _buildBenefitCard(),
                          ],
                        ),

                        const SizedBox(height: 30),

                        // Pay your challan in 90 second Divider
                        _buildDividerText('Pay your challan in 90 second'),
                        const SizedBox(height: 20),

                        // Steps Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildStep(Icons.feed_outlined, 'Enter\nVehicle No.', isActive: true),
                            const Padding(
                              padding: EdgeInsets.only(top: 15),
                              child: Icon(Icons.chevron_right, color: Colors.grey, size: 20),
                            ),
                            _buildStep(Icons.contactless_outlined, 'Check\nChallan'),
                            const Padding(
                              padding: EdgeInsets.only(top: 15),
                              child: Icon(Icons.chevron_right, color: Colors.grey, size: 20),
                            ),
                            _buildStep(Icons.receipt_long_outlined, 'Review &\nPay'),
                            const Padding(
                              padding: EdgeInsets.only(top: 15),
                              child: Icon(Icons.chevron_right, color: Colors.grey, size: 20),
                            ),
                            _buildStep(Icons.verified, 'Receipt\nGenerated', isGreen: true),
                          ],
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDividerText(String text) {
    return Row(
      children: [
        const Expanded(child: Divider(color: Colors.grey, thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: 'Microgramma',
              color: Color(0xFF00392F),
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        const Expanded(child: Divider(color: Colors.grey, thickness: 1)),
      ],
    );
  }

  Widget _buildBenefitCard() {
    return Container(
      width: 90,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F6F3),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.percent, color: Color(0xFF00392F), size: 18),
          ),
          const SizedBox(height: 10),
          const Text(
            '12000+',
            style: TextStyle(
              fontFamily: 'Microgramma',
              color: Color(0xFF00392F),
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const Text(
            'challans paid',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Microgramma',
              color: Colors.grey,
              fontSize: 10,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep(IconData icon, String label, {bool isActive = false, bool isGreen = false}) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isActive ? const Color(0xFFE8F6F3) : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: isGreen ? Colors.green : (isActive ? const Color(0xFF00392F) : Colors.grey),
              size: 24,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Microgramma',
              color: Colors.black87,
              fontSize: 9,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
