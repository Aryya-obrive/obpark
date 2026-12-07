// lib/Screens/homescreen/insurance/InsuranceUploadDocumentsScreen.dart
import 'package:flutter/material.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'InsurancePaymentScreen.dart'; // Next step

class InsuranceUploadDocumentsScreen extends StatefulWidget {
  const InsuranceUploadDocumentsScreen({super.key});

  @override
  State<InsuranceUploadDocumentsScreen> createState() => _InsuranceUploadDocumentsScreenState();
}

class _InsuranceUploadDocumentsScreenState extends State<InsuranceUploadDocumentsScreen> {
  bool isPanUploaded = false;
  bool isDlUploaded = false;
  bool isRcUploaded = false;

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
                _buildStepIndicator(current: 6, total: 6),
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
                            'Upload required documents',
                            style: TextStyle(
                              fontFamily: 'Microgramma',
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF00392F),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Keep documents handy for faster verification',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              color: Color(0xFF777777),
                            ),
                          ),
                          const SizedBox(height: 32),
                          _buildDocumentCard(
                            title: 'PAN Card',
                            subtitle: 'Upload clear copy of PAN card',
                            icon: Icons.badge_outlined,
                            isUploaded: isPanUploaded,
                            onUpload: () => setState(() => isPanUploaded = true),
                          ),
                          const SizedBox(height: 16),
                          _buildDocumentCard(
                            title: 'Driving License',
                            subtitle: 'Upload valid driving license',
                            icon: Icons.branding_watermark_outlined,
                            isUploaded: isDlUploaded,
                            onUpload: () => setState(() => isDlUploaded = true),
                          ),
                          const SizedBox(height: 16),
                          _buildDocumentCard(
                            title: 'Vehicle RC',
                            subtitle: 'Upload vehicle registration certificate',
                            icon: Icons.directions_car_filled_outlined,
                            isUploaded: isRcUploaded,
                            onUpload: () => setState(() => isRcUploaded = true),
                          ),
                          const SizedBox(height: 32),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.lock, size: 14, color: Color(0xFF00392F)),
                              SizedBox(width: 8),
                              Text(
                                'Your documents are safe with us',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF00392F),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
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
            'Upload Documents',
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

  Widget _buildDocumentCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isUploaded,
    required VoidCallback onUpload,
  }) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: isUploaded ? const Color(0xFFF0FDF4) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUploaded ? const Color(0xFF00392F).withValues(alpha: 0.5) : const Color(0xFFEEEEEE),
          width: isUploaded ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.01),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isUploaded ? Colors.white : const Color(0xFFFAFAFA),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: isUploaded ? const Color(0xFF00392F) : const Color(0xFF333333), size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF333333),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: Color(0xFF777777),
                  ),
                ),
              ],
            ),
          ),
          isUploaded
              ? const Icon(Icons.check_circle, color: Color(0xFF16A34A), size: 28)
              : OutlinedButton(
                  onPressed: onUpload,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF00392F)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    minimumSize: Size.zero,
                  ),
                  child: const Text(
                    'Upload',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00392F),
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildBottomButton(BuildContext context) {
    bool canContinue = isPanUploaded && isDlUploaded;
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16.0).copyWith(bottom: 48.0),
      child: Container(
        decoration: BoxDecoration(
          gradient: canContinue
              ? const LinearGradient(
                  colors: [Color(0xFF1A817F), Color(0xFF59D0B5)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                )
              : null,
          color: canContinue ? null : const Color(0xFFCCCCCC),
          borderRadius: BorderRadius.circular(12),
        ),
        child: ElevatedButton(
          onPressed: canContinue
              ? () {
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const InsurancePaymentScreen(
                      planName: 'Smart Secure',
                      planAmount: 6782,
                      addonsAmount: 2150,
                    ),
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
