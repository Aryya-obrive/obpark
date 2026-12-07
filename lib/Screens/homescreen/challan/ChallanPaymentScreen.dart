import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/challan_provider.dart';
import 'ChallanSuccessScreen.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';

class ChallanPaymentScreen extends ConsumerStatefulWidget {
  final int challanAmount;
  final String vehicleNumber;
  final String challanNo;

  const ChallanPaymentScreen({
    super.key,
    required this.challanAmount,
    required this.vehicleNumber,
    required this.challanNo,
  });

  @override
  ConsumerState<ChallanPaymentScreen> createState() => _ChallanPaymentScreenState();
}

class _ChallanPaymentScreenState extends ConsumerState<ChallanPaymentScreen> {
  String _selectedPaymentMethod = 'UPI';

  @override
  Widget build(BuildContext context) {
    int convenienceFee = 20;
    int totalAmount = widget.challanAmount + convenienceFee;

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
                          'Payment',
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
                        'SECURE PAYMENT  •  OBPARK',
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Payment Summary',
                          style: TextStyle(
                            fontFamily: 'Microgramma',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF00392F),
                          ),
                        ),
                        const SizedBox(height: 20),
                        
                        // Summary Details
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Challan Amount',
                              style: TextStyle(
                                fontFamily: 'Microgramma',
                                color: Colors.grey,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              '₹${widget.challanAmount}',
                              style: const TextStyle(
                                fontFamily: 'Microgramma',
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Convenience Fee',
                              style: TextStyle(
                                fontFamily: 'Microgramma',
                                color: Colors.grey,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              '₹$convenienceFee',
                              style: const TextStyle(
                                fontFamily: 'Microgramma',
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(color: Colors.grey),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Amount',
                              style: TextStyle(
                                fontFamily: 'Microgramma',
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF00392F),
                              ),
                            ),
                            Text(
                              '₹$totalAmount',
                              style: const TextStyle(
                                fontFamily: 'Microgramma',
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF00392F),
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 30),
                        
                        const Text(
                          'Payment Method',
                          style: TextStyle(
                            fontFamily: 'Microgramma',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF00392F),
                          ),
                        ),
                        const SizedBox(height: 15),
                        
                        // Payment Methods
                        _buildPaymentMethodOption('UPI', Icons.account_balance_wallet),
                        const SizedBox(height: 10),
                        _buildPaymentMethodOption('Credit / Debit Card', Icons.credit_card),
                        const SizedBox(height: 10),
                        _buildPaymentMethodOption('Net Banking', Icons.account_balance),
                        
                        const SizedBox(height: 30),
                        
                        // Confirm Button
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
                                // Mark as paid in provider
                                ref.read(challanHistoryProvider.notifier).markAsPaid(widget.challanNo);
                                
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Payment Successful!'),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ChallanSuccessScreen(
                                      challanNo: widget.challanNo,
                                      vehicleNumber: widget.vehicleNumber,
                                      amountPaid: totalAmount,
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
                              child: Text(
                                'Pay ₹$totalAmount',
                                style: const TextStyle(
                                  fontFamily: 'Microgramma',
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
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

  Widget _buildPaymentMethodOption(String method, IconData icon) {
    bool isSelected = _selectedPaymentMethod == method;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPaymentMethod = method;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE8F6F3) : Colors.white,
          border: Border.all(
            color: isSelected ? const Color(0xFF00392F) : Colors.grey.shade300,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? const Color(0xFF00392F) : Colors.grey,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                method,
                style: TextStyle(
                  fontFamily: 'Microgramma',
                  color: isSelected ? const Color(0xFF00392F) : Colors.black87,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 14,
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: Color(0xFF00392F),
              )
            else
              const Icon(
                Icons.circle_outlined,
                color: Colors.grey,
              ),
          ],
        ),
      ),
    );
  }
}
