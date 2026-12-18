import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/pucc_provider.dart';
import 'PuccHistoryScreen.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class PuccSuccessScreen extends ConsumerStatefulWidget {
  final String vehicleNumber;
  const PuccSuccessScreen({super.key, required this.vehicleNumber});

  @override
  ConsumerState<PuccSuccessScreen> createState() => _PuccSuccessScreenState();
}

class _PuccSuccessScreenState extends ConsumerState<PuccSuccessScreen> {

  String _formatDate(DateTime date, {bool includeTime = false}) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    String dateStr = '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
    if (includeTime) {
      int hour = date.hour;
      String period = hour >= 12 ? 'PM' : 'AM';
      hour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
      String timeStr = '${hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')} $period';
      return '$dateStr $timeStr';
    }
    return dateStr;
  }

  late String certNo;
  late String dateGen;
  late String validTill;

  @override
  void initState() {
    super.initState();
    certNo = 'UP14G${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';
    dateGen = _formatDate(DateTime.now());
    validTill = _formatDate(DateTime.now().add(const Duration(days: 365)));

    // Add to history after frame renders
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(puccHistoryProvider.notifier).addRecord(
        PuccRecord(
          certificateNo: certNo,
          dateOfGeneration: _formatDate(DateTime.now()), // Short date for history
          validTill: validTill,
          status: 'PASS',
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandPrimary, // Dark green background
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Custom App Bar Area
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.white,
                    radius: 20,
                    child: CustomBackButton(),
                  ),
                  const Text(
                    'PUC Certificate',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      color: AppColors.brandContrast,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  CircleAvatar(
                    backgroundColor: Colors.white,
                    radius: 20,
                    child: IconButton(
                      icon: const Icon(Icons.headset_mic_outlined, color: Colors.black, size: 20),
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
            ),
            
            // Subtitle
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                '✦  PUC MADE EASY  •  DONE RIGHT  ✦',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  color: AppColors.brandContrast,
                  fontSize: 12,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Main White Card
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24.0),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(32),
                    topRight: Radius.circular(32),
                  ),
                ),
                child: Column(
                  children: [
                    // Title inside card
                    const Text(
                      'PUC Certificate Generated!',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        color: Colors.green, // Adjust to exact green if needed
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Shield Icon
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.verified_user,
                          color: Colors.green,
                          size: 60,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Number Plate
                    Container(
                      width: 240,
                      height: 40,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300, width: 2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 60,
                            decoration: const BoxDecoration(
                              color: AppColors.brandPrimary,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(6),
                                bottomLeft: Radius.circular(6),
                              ),
                            ),
                            child: const Center(
                              child: Text(
                                'IND',
                                style: TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  color: AppColors.brandContrast,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Center(
                              child: Text(
                                widget.vehicleNumber,
                                style: const TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  color: Colors.black,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 2,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Details
                    _buildDetailRow('Certificate No.', certNo),
                    const SizedBox(height: 16),
                    _buildDetailRow('Date of Generation', dateGen),
                    const SizedBox(height: 16),
                    _buildDetailRow('Valid Till', validTill),
                    const SizedBox(height: 16),
                    _buildDetailRow('Emission Status', 'PASS', valueColor: Colors.green),
                    
                    const SizedBox(height: 32),

                    // Environmental message container
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.secondarySurface, // Light green tint
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.shield_outlined, color: AppColors.brandContrast),
                          const SizedBox(width: 12),
                          Expanded(
                            child: const Text(
                              'Keep your vehicle pollution-free and help create a better environment.',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                color: AppColors.textPrimary,
                                fontSize: 12,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),

                    // Action Buttons
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const PuccHistoryScreen()),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: const BorderSide(color: AppColors.brandPrimary),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'View History',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'HelveticaNeue',
            color: Colors.grey,
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            color: valueColor ?? Colors.black,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
