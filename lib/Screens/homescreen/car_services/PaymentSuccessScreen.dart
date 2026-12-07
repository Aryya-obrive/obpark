import 'package:flutter/material.dart';
import 'LiveTrackingScreen.dart';

class PaymentSuccessScreen extends StatelessWidget {
  final String shopTitle;
  final List<Map<String, dynamic>> selectedServices;

  const PaymentSuccessScreen({
    super.key,
    required this.shopTitle,
    required this.selectedServices,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: const BoxDecoration(
                  color: Color(0xFFE4F8EE),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(
                    Icons.check_circle,
                    color: Color(0xFF00A95D),
                    size: 80,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Payment Successful!',
                style: TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00392F),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Your car service booking is confirmed.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Microgramma',
                  fontSize: 14,
                  color: Color(0xFF757575),
                ),
              ),
              const SizedBox(height: 48),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LiveTrackingScreen(
                        shopTitle: shopTitle,
                        selectedServices: selectedServices,
                      ),
                    ),
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1A817F), Color(0xFF59D0B5)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Center(
                    child: Text(
                      'Track Live',
                      style: TextStyle(
                        fontFamily: 'Microgramma',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: const Color(0xFF00392F)),
                  ),
                  child: const Center(
                    child: Text(
                      'Go to Home',
                      style: TextStyle(
                        fontFamily: 'Microgramma',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF00392F),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
