import 'package:flutter/material.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';

class FastagPaymentSuccessScreen extends StatelessWidget {
  const FastagPaymentSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD1F3E9), // Mint green background
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Align(
                alignment: Alignment.topLeft,
                child: CustomBackButton(),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF00392F),
                          width: 8,
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.check,
                          color: Color(0xFF00392F),
                          size: 80,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    const Text(
                      'Payment Successful',
                      style: TextStyle(
                        fontFamily: 'Microgramma',
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.black,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Please click button to find your car from\nparking location',
                      style: TextStyle(
                        fontFamily: 'Microgramma',
                        fontSize: 14,
                        color: Color(0xFF555555),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 60), // Push slightly up
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 48.0),
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1A817F), Color(0xFF59D0B5)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context, true); // Returns true indicating success
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    elevation: 0,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: const Text(
                    'Home',
                    style: TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
        ),
      ),
    );
  }
}
