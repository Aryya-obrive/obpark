import 'package:flutter/material.dart';
import 'ChallanHistoryScreen.dart';
import 'ChallanReceiptScreen.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class ChallanSuccessScreen extends StatelessWidget {
  final String challanNo;
  final String vehicleNumber;
  final int amountPaid;

  const ChallanSuccessScreen({
    super.key,
    required this.challanNo,
    required this.vehicleNumber,
    required this.amountPaid,
  });

  String _formatDate(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    String day = date.day.toString().padLeft(2, '0');
    String month = months[date.month - 1];
    int hour = date.hour;
    String ampm = hour >= 12 ? 'PM' : 'AM';
    hour = hour % 12;
    if (hour == 0) hour = 12;
    String min = date.minute.toString().padLeft(2, '0');
    return '$day $month ${date.year}, $hour:$min $ampm';
  }

  @override
  Widget build(BuildContext context) {
    String paymentDate = _formatDate(DateTime.now());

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
                          'E-challan',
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
                        'CAR INSURANCE  •  DONE RIGHT',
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
                        const SizedBox(height: 20),
                        // Success Icon
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                color: Colors.green.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                              ),
                            ),
                            Container(
                              width: 70,
                              height: 70,
                              decoration: const BoxDecoration(
                                color: AppColors.brandPrimary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.check, color: AppColors.brandContrast, size: 40),
                            ),
                            // Small decorative dots
                            Positioned(top: 10, left: 0, child: CircleAvatar(radius: 3, backgroundColor: Colors.greenAccent)),
                            Positioned(bottom: 20, right: 0, child: CircleAvatar(radius: 4, backgroundColor: Colors.amber)),
                            Positioned(top: 20, right: 10, child: CircleAvatar(radius: 3, backgroundColor: Colors.amber)),
                            Positioned(bottom: 10, left: 10, child: CircleAvatar(radius: 4, backgroundColor: Colors.tealAccent)),
                          ],
                        ),
                        const SizedBox(height: 20),
                        
                        const Text(
                          'Payment Successful!',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            color: Colors.green,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Your e-challan payment\nhas been processed successfully.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            color: Colors.black87,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 30),
                        
                        // Details Box
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade200),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              _buildDetailRow('Challan No.', challanNo),
                              const SizedBox(height: 12),
                              _buildDetailRow('Vehicle No.', vehicleNumber),
                              const SizedBox(height: 12),
                              _buildDetailRow('Amount Paid', '₹$amountPaid'),
                              const SizedBox(height: 12),
                              _buildDetailRow('Payment Date', paymentDate),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 30),
                        
                        // View Receipt Button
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
                                    builder: (context) => ChallanReceiptScreen(
                                      challanNo: challanNo,
                                      vehicleNumber: vehicleNumber,
                                      amountPaid: amountPaid,
                                      paymentDate: paymentDate,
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
                                'View Receipt',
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
                        const SizedBox(height: 12),
                        
                        // View Challan History Button
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ChallanHistoryScreen(vehicleNumber: vehicleNumber),
                                ),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              side: const BorderSide(color: Colors.grey, width: 1),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'View Challan History',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                color: AppColors.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        
                        // Back to Home Button
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.popUntil(context, (route) => route.isFirst);
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              side: const BorderSide(color: Colors.grey, width: 1),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Back to Home',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                color: AppColors.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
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

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'HelveticaNeue',
            color: Colors.grey,
            fontSize: 12,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'HelveticaNeue',
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
