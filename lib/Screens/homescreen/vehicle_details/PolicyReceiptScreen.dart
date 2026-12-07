import 'package:flutter/material.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';

class PolicyReceiptScreen extends StatelessWidget {
  final String carNumber;
  final String planName;
  final double totalAmount;

  const PolicyReceiptScreen({
    super.key,
    required this.carNumber,
    required this.planName,
    required this.totalAmount,
  });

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
                      child: _buildReceiptCard(),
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
          'DONE RIGHT',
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

  Widget _buildReceiptCard() {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 32),
          
          // QR Code section
          Center(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: const Icon(Icons.qr_code_2, size: 120, color: Colors.black87),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Scan to Verify Policy',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 32),
          const Divider(color: Colors.grey, height: 1),
          const SizedBox(height: 32),
          
          // Details List
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              children: [
                _buildDetailRow('Policy Number', 'OBP/2024/567890'),
                const SizedBox(height: 16),
                _buildDetailRow('Vehicle Number', carNumber.isEmpty ? 'HP21011234' : carNumber),
                const SizedBox(height: 16),
                _buildDetailRow('Plan Name', planName),
                const SizedBox(height: 16),
                _buildDetailRow('Policy Period', '12 May 2024 to 11 May 2025'),
                const SizedBox(height: 16),
                _buildDetailRow('Insured Name', 'Rahul Sharma'),
                const SizedBox(height: 16),
                _buildDetailRow('Insured Mobile', '+91 98765 43210'),
                const SizedBox(height: 16),
                _buildDetailRow('Amount Paid', '₹${totalAmount.toStringAsFixed(2)}'),
                const SizedBox(height: 16),
                _buildDetailRow('Idv (Insured Declared Value)', '₹5,000'),
                const SizedBox(height: 16),
                _buildDetailRow('NCB (No Claim Bonus)', '20%'),
              ],
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Policy Benefits
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Policy Benefits',
                  style: TextStyle(
                    fontFamily: 'Microgramma',
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF00392F),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildBenefitIcon(Icons.directions_car, 'Own Damage\nCover'),
                    _buildBenefitIcon(Icons.groups, 'Third Party\nLiability'),
                    _buildBenefitIcon(Icons.security, 'Theft\nProtection'),
                    _buildBenefitIcon(Icons.health_and_safety, 'Personal\nAccident'),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 40),
          
          // Action Buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      // Handle download
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00392F),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Download Policy',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton(
                    onPressed: () {
                      // Handle share
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Share Policy',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF00392F),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'Microgramma',
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black87,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBenefitIcon(IconData icon, String text) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F2F5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF00392F), size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              color: Colors.black87,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
