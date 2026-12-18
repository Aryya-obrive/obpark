import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'PuccDetailScreen.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class PuccScreen extends StatefulWidget {
  const PuccScreen({super.key});

  @override
  State<PuccScreen> createState() => _PuccScreenState();
}

class _PuccScreenState extends State<PuccScreen> {
  final TextEditingController _vehicleNoController = TextEditingController();

  @override
  void dispose() {
    _vehicleNoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Dark Green Header Background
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
                          'PUC Certificate',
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
                  // Subtitle
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.star, color: AppColors.brandContrast, size: 12),
                      const SizedBox(width: 8),
                      const Text(
                        'PUC MADE EASY  •  DONE RIGHT',
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          color: AppColors.brandContrast,
                          fontSize: 10,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.star, color: AppColors.brandContrast, size: 12),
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
                          'Get your PUC with',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'OBPARK',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            color: AppColors.textPrimary,
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 25),
                        // Input Field
                        Container(
                          height: 55,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 70,
                                decoration: const BoxDecoration(
                                  color: AppColors.brandPrimary,
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(11),
                                    bottomLeft: Radius.circular(11),
                                  ),
                                ),
                                child: const Center(
                                  child: Text(
                                    'IND',
                                    style: TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      color: AppColors.brandContrast,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 15),
                                  child: TextField(
                                    controller: _vehicleNoController,
                                    textCapitalization: TextCapitalization.characters,
                                    inputFormatters: [
                                      TextInputFormatter.withFunction((oldValue, newValue) {
                                        return newValue.copyWith(text: newValue.text.toUpperCase());
                                      }),
                                    ],
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      disabledBorder: InputBorder.none,
                                      filled: false,
                                      hintText: 'HP2101234',
                                      hintStyle: TextStyle(
                                        fontFamily: 'HelveticaNeue',
                                        color: Colors.grey,
                                        fontSize: 16,
                                      ),
                                    ),
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 25),
                        // Check Button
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
                                    builder: (context) => PuccDetailScreen(
                                      vehicleNumber: _vehicleNoController.text.toUpperCase(),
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
                                'Check PUC Status',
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
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.secondarySurface,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Price starting from \$60/-',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              color: AppColors.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Exclusive Benefits
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        const Expanded(child: Divider(color: Colors.grey)),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            'Exclusive OBPARK Benefits',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const Expanded(child: Divider(color: Colors.grey)),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Benefits Cards
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildBenefitCard(),
                        _buildBenefitCard(),
                        _buildBenefitCard(),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // 90 Seconds
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        const Expanded(child: Divider(color: Colors.grey)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: RichText(
                            text: const TextSpan(
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                              children: [
                                TextSpan(text: 'Get your PUC in '),
                                TextSpan(
                                  text: '90 second',
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Expanded(child: Divider(color: Colors.grey)),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Process Steps
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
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
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildProcessStep(Icons.book, 'Enter\nVehicle No.'),
                        const Icon(Icons.chevron_right, color: Colors.grey),
                        _buildProcessStep(Icons.access_time, 'Book\nSlot'),
                        const Icon(Icons.chevron_right, color: Colors.grey),
                        _buildProcessStep(Icons.payment, 'Make\nPayment'),
                        const Icon(Icons.chevron_right, color: Colors.grey),
                        _buildProcessStep(Icons.verified, 'PUC\nGenerated'),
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

  Widget _buildBenefitCard() {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.secondarySurface,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.local_offer, color: AppColors.brandContrast, size: 20),
          ),
          const SizedBox(height: 10),
          const Text(
            '12000+',
            style: TextStyle(
              fontFamily: 'HelveticaNeue',
              color: Colors.black87,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'PUC completed',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'HelveticaNeue',
              color: Colors.grey,
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProcessStep(IconData icon, String text) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.secondarySurface,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.brandContrast, size: 20),
        ),
        const SizedBox(height: 8),
        Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'HelveticaNeue',
            color: Colors.black87,
            fontSize: 9,
          ),
        ),
      ],
    );
  }
}
