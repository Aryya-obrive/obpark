import 'package:flutter/material.dart';
import 'package:ob_park/data/services/driver_booking_service.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/services/receipt_service.dart';

class BookingCard extends StatelessWidget {
  final CustomerBookingResult booking;
  final VoidCallback? onCancel;
  final VoidCallback? onOpenLive;
  final bool isCancelling;

  const BookingCard({
    super.key,
    required this.booking,
    this.onCancel,
    this.onOpenLive,
    this.isCancelling = false,
  });

  static const Color primaryDark = AppColors.textPrimary;

  bool get _isMechanic => booking.serviceType == 'MECHANIC';
  bool get _isScheduled => booking.status == 'SCHEDULED';
  bool get _isPending => booking.status == 'PENDING';
  bool get _isActive =>
      booking.status == 'PENDING' ||
      booking.status == 'ACCEPTED' ||
      booking.status == 'ARRIVED' ||
      booking.status == 'IN_PROGRESS';
  bool get _canCancel => _isScheduled || _isPending;

  Color _statusBgColor() {
    switch (booking.status) {
      case 'SCHEDULED':
        return const Color(0xFFE3F2FD);
      case 'PENDING':
        return const Color(0xFFFFF8E1);
      case 'ACCEPTED':
      case 'ARRIVED':
      case 'IN_PROGRESS':
      case 'COMPLETED':
        return AppColors.secondarySurface;
      case 'CANCELLED':
        return const Color(0xFFFFEBEE);
      default:
        return Colors.grey.shade100;
    }
  }

  Color _statusTextColor() {
    switch (booking.status) {
      case 'SCHEDULED':
        return const Color(0xFF1565C0);
      case 'PENDING':
        return const Color(0xFFEF6C00);
      case 'ACCEPTED':
      case 'ARRIVED':
      case 'IN_PROGRESS':
      case 'COMPLETED':
        return AppColors.success;
      case 'CANCELLED':
        return Colors.red.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  String _statusLabel() {
    switch (booking.status) {
      case 'SCHEDULED':
        return 'Scheduled';
      case 'PENDING':
        return 'Finding Crew';
      case 'ACCEPTED':
        return 'Assigned';
      case 'ARRIVED':
        return 'Arrived';
      case 'IN_PROGRESS':
        return 'In Progress';
      case 'COMPLETED':
        return 'Completed';
      case 'CANCELLED':
        return 'Cancelled';
      default:
        return booking.status;
    }
  }

  String _formatDateTime(DateTime? dt) {
    if (dt == null) return 'Immediate';
    final local = dt.toLocal();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final min = local.minute.toString().padLeft(2, '0');
    final ampm = local.hour >= 12 ? 'PM' : 'AM';
    return '${local.day} ${months[local.month - 1]} ${local.year}, ${hour.toString().padLeft(2, '0')}:$min $ampm';
  }

  @override
  Widget build(BuildContext context) {
    final displayFare = booking.finalFare ?? booking.estimatedFare;
    final dateToShow = booking.scheduledAt ?? booking.createdAt;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: Service Type + Status Badge
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.secondarySurface,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _isMechanic ? Icons.build_circle_outlined : Icons.directions_car_outlined,
                  color: primaryDark,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isMechanic ? 'Mechanic Service' : 'Driver Booking',
                      style: const TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: primaryDark,
                      ),
                    ),
                    if (booking.bookingCode.isNotEmpty)
                      Text(
                        '#${booking.bookingCode}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _statusBgColor(),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _statusLabel(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: _statusTextColor(),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          Divider(height: 1, color: Colors.grey.shade200),
          const SizedBox(height: 12),

          // Pickup / Location
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.location_on_outlined, size: 16, color: primaryDark),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  booking.pickupAddress.isNotEmpty
                      ? booking.pickupAddress
                      : 'Pickup location unavailable',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),

          if (booking.dropoffAddress != null &&
              booking.dropoffAddress!.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.flag_outlined, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    booking.dropoffAddress!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 8),

          // Scheduled Date/Time & Fare
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    _isScheduled ? Icons.event_available : Icons.schedule,
                    size: 15,
                    color: _isScheduled ? const Color(0xFF1565C0) : Colors.grey.shade600,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _formatDateTime(dateToShow),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: _isScheduled ? FontWeight.w600 : FontWeight.normal,
                      color: _isScheduled ? const Color(0xFF1565C0) : Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
              if (displayFare > 0)
                Text(
                  '₹${displayFare.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: primaryDark,
                  ),
                ),
            ],
          ),

          if (booking.crewName != null && booking.crewName!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.person_outline, size: 15, color: Colors.grey.shade600),
                const SizedBox(width: 6),
                Text(
                  'Assigned: ${booking.crewName}',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
              ],
            ),
          ],

          if (_canCancel || _isActive) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                if (_canCancel && onCancel != null)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: isCancelling ? null : onCancel,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red.shade700,
                        side: BorderSide(color: Colors.red.shade300),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      child: isCancelling
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text(
                              'Cancel Booking',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                if (_canCancel && onCancel != null && _isActive && onOpenLive != null)
                  const SizedBox(width: 10),
                if (_isActive && onOpenLive != null)
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onOpenLive,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandPrimary,
                        foregroundColor: AppColors.brandContrast,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      child: Text(
                        _isPending ? 'View Search' : 'Track Live',
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
          if (booking.status.toUpperCase() == 'COMPLETED') ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  final code = booking.bookingCode.trim().isNotEmpty
                      ? booking.bookingCode.trim()
                      : booking.id;
                  final dropoff = (booking.dropoffAddress ?? '').trim();
                  final location = _isMechanic || dropoff.isEmpty
                      ? booking.pickupAddress
                      : '${booking.pickupAddress} -> $dropoff';
                  ReceiptService.downloadAndPreviewReceipt(
                    context,
                    ReceiptData(
                      title: _isMechanic
                          ? 'Service Receipt & Invoice'
                          : 'Trip Receipt & Invoice',
                      serviceType: _isMechanic ? 'Book Mechanic' : 'Book Driver',
                      bookingCode: code,
                      bookingId: booking.id,
                      dateTime: booking.createdAt ?? DateTime.now(),
                      crewName: (booking.crewName != null &&
                              booking.crewName!.trim().isNotEmpty)
                          ? booking.crewName!.trim()
                          : (_isMechanic ? 'OBCREW Mechanic' : 'OBCREW Driver'),
                      locationSummary: location.trim().isNotEmpty
                          ? location
                          : 'OBPARK Service',
                      serviceDetail: _isMechanic
                          ? (booking.issueSymptom ?? 'Mechanic Service')
                          : 'Driver Trip',
                      totalAmount: displayFare,
                      paymentStatus: 'Completed',
                    ),
                  );
                },
                icon: const Icon(
                  Icons.receipt_long_rounded,
                  size: 16,
                  color: AppColors.brandContrast,
                ),
                label: const Text(
                  'View, Share & Download Receipt',
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.brandContrast,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.secondarySurface.withValues(alpha: 0.45),
                  side: const BorderSide(
                    color: AppColors.brandContrast,
                    width: 1.1,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
