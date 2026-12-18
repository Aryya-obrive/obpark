import 'package:flutter/material.dart';
import 'PaymentSuccessScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class PaymentProcessingScreen extends StatefulWidget {
  final double amount;
  const PaymentProcessingScreen({super.key, required this.amount});

  @override
  State<PaymentProcessingScreen> createState() => _PaymentProcessingScreenState();
}

class _PaymentProcessingScreenState extends State<PaymentProcessingScreen> {
  @override
  void initState() {
    super.initState();
    _processPayment();
  }

  Future<void> _processPayment() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentSuccessScreen(amount: widget.amount)
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.brandPrimary),
            ),
            SizedBox(height: 24),
            Text(
              'Processing Payment...',
              style: TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
