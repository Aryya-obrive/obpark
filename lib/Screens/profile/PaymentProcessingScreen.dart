import 'package:flutter/material.dart';
import 'PaymentSuccessScreen.dart';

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
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00392F)),
            ),
            SizedBox(height: 24),
            Text(
              'Processing Payment...',
              style: TextStyle(
                fontFamily: 'Microgramma',
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF00392F),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
