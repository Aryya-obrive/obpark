import 'package:flutter/material.dart';
import 'PuccPaymentScreen.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class PuccDocumentScreen extends StatefulWidget {
  final String amount;
  final String vehicleNumber;

  const PuccDocumentScreen({super.key, required this.amount, required this.vehicleNumber});

  @override
  State<PuccDocumentScreen> createState() => _PuccDocumentScreenState();
}

class _PuccDocumentScreenState extends State<PuccDocumentScreen> {
  bool isRcUploaded = false;
  bool isInsuranceUploaded = false;
  bool isIdUploaded = false;

  void _handleUpload(int type) {
    // Simulate upload delay
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: AppColors.brandContrast)),
    );

    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      Navigator.pop(context); // close dialog
      setState(() {
        if (type == 1) isRcUploaded = true;
        if (type == 2) isInsuranceUploaded = true;
        if (type == 3) isIdUploaded = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Document uploaded successfully!'), backgroundColor: Colors.green),
      );
    });
  }

  void _submitAndProceed() {
    if (!isRcUploaded || !isInsuranceUploaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload all mandatory documents (RC & Insurance)'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PuccPaymentScreen(amount: widget.amount, vehicleNumber: widget.vehicleNumber),
      ),
    );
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
                          'Upload Documents',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 25),
                        
                        _buildDocumentCard(
                          title: 'Registration Certificate (RC)',
                          subtitle: 'Upload RC Copy',
                          isUploaded: isRcUploaded,
                          onTap: () => _handleUpload(1),
                        ),
                        const SizedBox(height: 15),
                        
                        _buildDocumentCard(
                          title: 'Insurance Certificate',
                          subtitle: 'Upload Insurance Copy',
                          isUploaded: isInsuranceUploaded,
                          onTap: () => _handleUpload(2),
                        ),
                        const SizedBox(height: 15),
                        
                        _buildDocumentCard(
                          title: 'Identity Proof (Optional)',
                          subtitle: 'Upload Aadhaar / DL / Voter ID',
                          isUploaded: isIdUploaded,
                          onTap: () => _handleUpload(3),
                        ),
                        const SizedBox(height: 30),
                        
                        // Safety Banner
                        Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: AppColors.secondarySurface,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.verified_user, color: Colors.green, size: 30),
                              const SizedBox(width: 15),
                              const Expanded(
                                child: Text(
                                  'Your information is\nsafe and secure',
                                  style: TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    color: AppColors.textPrimary,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Submit Button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: SizedBox(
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
                          onPressed: _submitAndProceed,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Submit & Proceed',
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

  Widget _buildDocumentCard({
    required String title,
    required String subtitle,
    required bool isUploaded,
    required VoidCallback onTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: isUploaded ? null : onTap,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isUploaded ? Colors.grey.shade200 : AppColors.secondarySurface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                isUploaded ? Icons.check : Icons.upload_file,
                color: isUploaded ? Colors.green : AppColors.brandPrimary,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
