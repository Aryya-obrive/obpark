import 'package:flutter/material.dart';
import 'package:ob_park/Screens/homescreen/HomeScreen.dart';
import 'package:ob_park/data/services/active_driver_trip_store.dart';
import 'package:ob_park/core/theme/app_colors.dart';

/// Shows a cancellation summary dialog when a mechanic cancels the repair job
/// and navigates cleanly back to [ObparkHomeScreen].
Future<void> showMechanicCancelledDialog(
  BuildContext context, {
  required String serviceTitle,
  String? bookingCode,
  String? mechanicName,
  String? cancelReason,
  String title = 'Mechanic Cancelled Job',
  String fallbackCrewName = 'The mechanic',
  String jobLabel = 'repair job',
  String detailLabel = 'Service',
}) async {
  ActiveDriverTripStore.instance.clear();
  if (!context.mounted) return;

  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      const primaryDark = AppColors.brandPrimary;
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.cancel_outlined, color: AppColors.error, size: 26),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: primaryDark,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${mechanicName != null && mechanicName.trim().isNotEmpty ? mechanicName.trim() : fallbackCrewName} cancelled this $jobLabel.',
              style: const TextStyle(fontSize: 13.5, color: Colors.black87),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFD5E9E2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$detailLabel: $serviceTitle',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: primaryDark,
                    ),
                  ),
                  if (bookingCode != null && bookingCode.trim().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Booking: ${bookingCode.trim()}',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                    ),
                  ],
                  if (cancelReason != null && cancelReason.trim().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Reason: ${cancelReason.trim()}',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ObparkHomeScreen(),
                  ),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandPrimary,
                foregroundColor: AppColors.brandContrast,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Back to Home',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}
