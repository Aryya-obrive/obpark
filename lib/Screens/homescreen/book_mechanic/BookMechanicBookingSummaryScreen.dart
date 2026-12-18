import 'package:flutter/material.dart';
import 'package:ob_park/data/services/mechanic_service.dart';
import 'BookMechanicFindingScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/widgets/pressable.dart';

class BookMechanicBookingSummaryScreen extends StatelessWidget {
  final String serviceTitle;
  final String servicePrice;
  final String registrationNumber;
  final String vehicleName;
  final String kmDriven;
  final String locationType;
  final String address;
  final String instructions;
  final String selectedDate;
  final String selectedTimeSlot;
  final bool isImmediate;
  final DateTime? scheduledDateTime;
  final double? pickupLat;
  final double? pickupLng;
  final MechanicIssueSymptom? issueSymptom;
  final String? customerProblemDesc;
  final List<String>? problemMediaUrls;

  const BookMechanicBookingSummaryScreen({
    super.key,
    this.serviceTitle = 'Full Car Service',
    this.servicePrice = '1,999',
    this.registrationNumber = '',
    this.vehicleName = 'My Vehicle',
    this.kmDriven = '',
    this.locationType = 'Home',
    this.address = '',
    this.instructions = '',
    this.selectedDate = '12 May 2026',
    this.selectedTimeSlot = '11:00 AM – 01:00 PM',
    this.isImmediate = true,
    this.scheduledDateTime,
    this.pickupLat,
    this.pickupLng,
    this.issueSymptom,
    this.customerProblemDesc,
    this.problemMediaUrls,
  });

  static const Color primaryDark = AppColors.textPrimary;

  @override
  Widget build(BuildContext context) {
    final int cleanPrice = int.tryParse(servicePrice.replaceAll(RegExp(r'[^0-9]'), '')) ?? 1999;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const CustomBackButton(),
        centerTitle: true,
        title: const Text(
          'Booking Summary',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 8.0),
              child: Text(
                'Please review your booking',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                      child: Container(
                        decoration: AppColors.frostedDecoration(borderRadius: 20),
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            // Service Row
                            _buildSummaryItem(
                              icon: Icons.build_circle_outlined,
                              title: 'Service',
                              value: serviceTitle,
                              priceText: '₹${cleanPrice.toString()}',
                            ),
                            Divider(color: AppColors.frostedDivider, height: 28),

                            // Vehicle Row
                            _buildSummaryItem(
                              icon: Icons.directions_car_outlined,
                              title: 'Vehicle',
                              value: '$vehicleName • $registrationNumber',
                              subtitle: kmDriven.trim().isNotEmpty ? kmDriven : null,
                            ),
                            Divider(color: AppColors.frostedDivider, height: 28),

                            // Location Row
                            _buildSummaryItem(
                              icon: Icons.location_on_outlined,
                              title: 'Location',
                              value: locationType,
                              subtitle: address,
                            ),
                            Divider(color: AppColors.frostedDivider, height: 28),

                            // Date & Time Row
                            _buildSummaryItem(
                              icon: Icons.calendar_today_outlined,
                              title: 'Date & Time',
                              value: isImmediate
                                  ? 'Immediate (ASAP)'
                                  : '$selectedDate, $selectedTimeSlot',
                            ),
                            Divider(color: AppColors.frostedDivider, height: 28),

                            // Instructions Row
                            _buildSummaryItem(
                              icon: Icons.chat_bubble_outline_rounded,
                              title: 'Instructions',
                              value: instructions.isNotEmpty
                                  ? instructions
                                  : 'No specific instructions provided.',
                            ),

                            const SizedBox(height: 24),

                            // Estimated Pricing & Post-Repair Payment Card
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Estimated Base Service',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Text(
                                        '₹$cleanPrice',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Payment Mode',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.secondarySurface,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const Text(
                                          'Pay After Repair',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: primaryDark,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Divider(color: Colors.grey.shade300),
                                  const SizedBox(height: 8),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Icon(
                                        Icons.info_outline_rounded,
                                        size: 18,
                                        color: primaryDark,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'No upfront payment required. Final repair total will be calculated in real time after mechanic inspection and quote approval.',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            color: Colors.grey.shade700,
                                            height: 1.35,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    ),
                  ),

                    // Confirm & Find Mechanic Button (Pay After Repair)
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Pressable(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BookMechanicFindingScreen(
                                serviceTitle: serviceTitle,
                                registrationNumber: registrationNumber,
                                locationType: locationType,
                                pickupAddress: address,
                                pickupLat: pickupLat,
                                pickupLng: pickupLng,
                                issueSymptom: issueSymptom,
                                customerProblemDesc: customerProblemDesc,
                                problemMediaUrls: problemMediaUrls,
                                isImmediate: isImmediate,
                                scheduledDateTime: scheduledDateTime,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          height: 54,
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryBannerGradient,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.brandPrimary.withValues(alpha: 0.35),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              isImmediate ? 'Confirm & Find Mechanic' : 'Schedule Mechanic',
                              style: const TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.brandContrast,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem({
    required IconData icon,
    required String title,
    required String value,
    String? subtitle,
    String? priceText,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: primaryDark.withOpacity(0.08),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 20,
            color: primaryDark,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 14.5,
                  fontWeight: FontWeight.bold,
                  color: primaryDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              if (subtitle != null && subtitle.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Colors.grey.shade600,
                    height: 1.2,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (priceText != null)
          Text(
            priceText,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: primaryDark,
            ),
          ),
      ],
    );
  }
}
