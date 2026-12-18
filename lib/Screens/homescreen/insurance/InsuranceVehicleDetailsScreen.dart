// lib/Screens/homescreen/insurance/InsuranceVehicleDetailsScreen.dart
import 'package:flutter/material.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
// for navigation reference
import 'InsurancePolicyTypeScreen.dart'; // added import
import 'package:ob_park/core/theme/app_colors.dart';

class InsuranceVehicleDetailsScreen extends StatelessWidget {
  final String carNumber;
  const InsuranceVehicleDetailsScreen({super.key, required this.carNumber});

  // Mock fetched data based on car number
  Map<String, String> _fetchDetails() {
    // In real app, call API. Here we return static data.
    return {
      'registration': 'IND | $carNumber',
      'make': 'Hyundai',
      'model': 'Creta',
      'year': '2020',
      'fuel': 'Diesel',
      'expiry': '15 Apr 2026',
      'status': 'Expired', // could be Active/Expired
    };
  }

  @override
  Widget build(BuildContext context) {
    final details = _fetchDetails();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Green curved background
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
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildAppBar(context),
                  const SizedBox(height: 12),
                  _buildStepIndicator(current: 1, total: 6),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: _buildDetailsCard(details),
                  ),
                  const SizedBox(height: 32),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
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
                          Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => const InsurancePolicyTypeScreen(),
                          ));
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          minimumSize: const Size(double.infinity, 50),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Continue',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: AppColors.brandContrast,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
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
          const CustomBackButton(),
          const Text(
            'Vehicle Details',
            style: TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: AppColors.brandContrast,
            ),
          ),
          const Icon(Icons.headset_mic_outlined, size: 20, color: AppColors.background),
        ],
      ),
    );
  }

  Widget _buildStepIndicator({required int current, required int total}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40.0),
      child: Row(
        children: [
          Expanded(
            child: Stack(
              children: [
                Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: current / total,
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.secondarySurface,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '$current/$total',
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsCard(Map<String, String> details) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Vehicle Information',
            style: TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 20, // Matched with Policy Type screen
              fontWeight: FontWeight.w900, // Matched with Policy Type screen
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          _infoRow('Registration', details['registration']!),
          _infoRow('Make', details['make']!),
          _infoRow('Model', details['model']!),
          _infoRow('Year', details['year']!),
          _infoRow('Fuel Type', details['fuel']!),
          const Divider(height: 32),
          const Text('Current Policy',
            style: TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 16, // Bumped up from 14
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          _infoRow('Expiry Date', details['expiry']!),
          Row(
            children: [
              const Text('Status: ',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 14, // Bumped up from 12
                  color: AppColors.textSecondary,
                ),
              ),
              Text(details['status']!,
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 14, // Bumped up from 12
                  fontWeight: FontWeight.bold,
                  color: details['status'] == 'Expired' ? Colors.red : Colors.green,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(label,
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 14, // Bumped up from 12
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Text(value,
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 14, // Bumped up from 12
                fontWeight: FontWeight.w700, // Make it bold like Policy Type option
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Placeholder import for next screen navigation
