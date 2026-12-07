import 'package:flutter/material.dart';
import 'PaymentSummaryScreen.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';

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
      builder: (context) => const Center(child: CircularProgressIndicator(color: Color(0xFF00392F))),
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
          backgroundColor: Colors.redAccent,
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
      backgroundColor: const Color(0xFFFAFAFA),
      body: Stack(
        children: [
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
        Icon(Icons.star, color: Colors.white, size: 12),
        SizedBox(width: 8),
        Text(
          'CAR INSURANCE  •  DONE RIGHT',
          style: TextStyle(
            fontFamily: 'Microgramma',
            fontSize: 10,
            color: Colors.white,
            letterSpacing: 1.5,
          ),
        ),
        SizedBox(width: 8),
        Icon(Icons.star, color: Colors.white, size: 12),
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
              fontFamily: 'Microgramma',
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00392F),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Keep the following documents ready',
            style: TextStyle(
              fontFamily: 'Inter',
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
                    colors: [Color(0xFF1A817F), Color(0xFF59D0B5)],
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
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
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
          color: isUploaded ? const Color(0xFFE4F8EE) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isUploaded ? const Color(0xFF00A95D) : Colors.grey.shade200,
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
                      fontFamily: 'Microgramma',
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isUploaded ? const Color(0xFF00392F) : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      color: isUploaded ? const Color(0xFF00A95D) : Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isUploaded ? Colors.white : const Color(0xFFE4F8EE),
                borderRadius: BorderRadius.circular(8),
              ),
              child: isUploaded
                  ? const Icon(Icons.check_circle, color: Color(0xFF00A95D), size: 20)
                  : const Icon(Icons.upload_file, color: Color(0xFF00392F), size: 20),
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
        color: const Color(0xFFE4F8EE),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(Icons.security, color: Color(0xFF00A95D), size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Your information is\nsafe and secure',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                color: const Color(0xFF00392F),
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
