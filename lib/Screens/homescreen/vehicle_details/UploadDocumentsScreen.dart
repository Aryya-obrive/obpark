import 'package:flutter/material.dart';
import 'PaymentSummaryScreen.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class UploadDocumentsScreen extends StatefulWidget {
  final String carNumber;
  final String planName;
  final double planPrice;

  const UploadDocumentsScreen({
    super.key,
    required this.carNumber,
    required this.planName,
    required this.planPrice,
  });

  @override
  State<UploadDocumentsScreen> createState() => _UploadDocumentsScreenState();
}

class _UploadDocumentsScreenState extends State<UploadDocumentsScreen> {
  bool isRcUploaded = false;
  bool isDlUploaded = false;
  bool isIdUploaded = false;

  void _handleUpload(int type) {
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
        if (type == 2) isDlUploaded = true;
        if (type == 3) isIdUploaded = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Document uploaded successfully!'), backgroundColor: Colors.green),
      );
    });
  }

  void _submitAndProceed() {
    if (!isRcUploaded || !isDlUploaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload all mandatory documents (RC & DL)'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentSummaryScreen(
          carNumber: widget.carNumber,
          planName: widget.planName,
          planPrice: widget.planPrice,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Container(
            height: 320,
            decoration: const BoxDecoration(
              color: AppColors.brandPrimary,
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
                _buildHeaderSubtitle(),
                const SizedBox(height: 24),
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: _buildUploadCard(context),
                    ),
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
          CustomBackButton(),
          const Text(
            'Vehicle owner details',
            style: TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: AppColors.brandContrast,
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.headset_mic_outlined, size: 18, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderSubtitle() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.star, color: AppColors.brandContrast, size: 12),
        SizedBox(width: 8),
        Text(
          'CAR INSURANCE  •  DONE RIGHT',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 10,
            color: AppColors.brandContrast,
            letterSpacing: 1.5,
          ),
        ),
        SizedBox(width: 8),
        Icon(Icons.star, color: AppColors.brandContrast, size: 12),
      ],
    );
  }

  Widget _buildUploadCard(BuildContext context) {
    return Container(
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
          const SizedBox(height: 24),
          const Text(
            'Upload Documents',
            style: TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Keep the following documents ready',
            style: TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 12,
              color: Colors.teal.shade800,
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              children: [
                _buildUploadItem('Registration Certificate (RC)', 'Upload RC Copy', isRcUploaded, () => _handleUpload(1)),
                const SizedBox(height: 16),
                _buildUploadItem('Driving License (DL)', 'Upload DL Copy', isDlUploaded, () => _handleUpload(2)),
                const SizedBox(height: 16),
                _buildUploadItem('Identity Proof', 'Upload Aadhaar / PAN / Voter ID', isIdUploaded, () => _handleUpload(3)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildAlertBox(),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.brandPrimary, AppColors.brandPrimary],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ElevatedButton(
                  onPressed: _submitAndProceed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Submit & Proceed',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.brandContrast,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildUploadItem(String title, String subtitle, bool isUploaded, VoidCallback onTap) {
    return GestureDetector(
      onTap: isUploaded ? null : onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isUploaded ? AppColors.secondarySurface : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isUploaded ? AppColors.success : Colors.grey.shade200,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isUploaded ? AppColors.brandPrimary : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 11,
                      color: isUploaded ? AppColors.success : Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isUploaded ? Colors.white : AppColors.secondarySurface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: isUploaded
                  ? const Icon(Icons.check_circle, color: AppColors.success, size: 20)
                  : const Icon(Icons.upload_file, color: AppColors.brandContrast, size: 20),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertBox() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(Icons.security, color: AppColors.success, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Your information is\nsafe and secure',
              style: TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 13,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
