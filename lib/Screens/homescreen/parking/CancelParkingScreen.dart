import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/widgets/pressable.dart';

class CancelParkingScreen extends StatefulWidget {
  const CancelParkingScreen({super.key});

  @override
  State<CancelParkingScreen> createState() => _CancelParkingScreenState();
}

class _CancelParkingScreenState extends State<CancelParkingScreen> {
  String _selectedReason = 'Schedule Change';
  final TextEditingController _otherReasonController = TextEditingController();

  final List<String> _reasons = [
    'Schedule Change',
    'Found Alternative Parking',
    'Change of Plan',
    'Want to Book Another Slot',
    'Booking Mistake',
    'Other',
  ];

  @override
  void dispose() {
    _otherReasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: const CustomBackButton(),
        title: const Text(
          'Cancel Parking Slot',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Please select the reason for cancellation:',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ..._reasons.map((reason) => _buildRadioOption(reason)),
                      const SizedBox(height: 12),
                      const Text(
                        'Additional Notes',
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFE9EEEC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.8),
                            width: 1.0,
                          ),
                        ),
                        child: TextField(
                          controller: _otherReasonController,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            hintText: 'Enter your reason...',
                            hintStyle: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              color: AppColors.textSecondary,
                              fontSize: 13.5,
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            disabledBorder: InputBorder.none,
                            filled: false,
                            contentPadding: EdgeInsets.all(14),
                          ),
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 13.5,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Pressable(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Parking booking cancelled.'),
                      backgroundColor: AppColors.darkBackground,
                    ),
                  );
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                child: Container(
                  width: double.infinity,
                  height: 54,
                  decoration: AppColors.skeuomorphicCtaDecoration(
                    borderRadius: 10,
                  ),
                  child: const Center(
                    child: Text(
                      'Cancel Booking',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.brandContrast,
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

  Widget _buildRadioOption(String reason) {
    final bool isSelected = _selectedReason == reason;
    return Pressable(
      onTap: () => setState(() => _selectedReason = reason),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: isSelected
            ? AppColors.neumorphicDecoration(borderRadius: 10).copyWith(
                border: Border.all(color: AppColors.brandContrast, width: 1.4),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.brandPrimary.withValues(alpha: 0.22),
                    const Color(0xFFF3F6F4),
                  ],
                ),
              )
            : AppColors.neumorphicDecoration(borderRadius: 10),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.brandContrast : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? AppColors.brandContrast
                      : AppColors.textSecondary,
                  width: 1.5,
                ),
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check,
                      size: 13,
                      color: AppColors.brandPrimary,
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                reason,
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 14,
                  color: AppColors.textPrimary,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
