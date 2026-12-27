import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/data/services/driver_booking_service.dart';
import 'package:ob_park/services/receipt_service.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/widgets/obpark_loader.dart';
import 'package:ob_park/widgets/pressable.dart';

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  final DriverBookingService _bookingService = DriverBookingService();
  List<CustomerBookingResult> _orders = const [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final items = await _bookingService.getMyBookings();
      items.sort((a, b) {
        final aDt = a.createdAt ?? a.scheduledAt ?? DateTime(2000);
        final bDt = b.createdAt ?? b.scheduledAt ?? DateTime(2000);
        return bDt.compareTo(aDt);
      });
      if (!mounted) return;
      setState(() {
        _orders = items;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return 'Recent';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final local = dt.toLocal();
    return '${local.day.toString().padLeft(2, '0')} ${months[local.month - 1]} ${local.year}';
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
          'My Orders',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadOrders,
        color: AppColors.brandContrast,
        child: _isLoading
            ? const Center(child: ObparkLoader())
            : _error != null
                ? ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      const SizedBox(height: 80),
                      const Icon(
                        Icons.cloud_off_rounded,
                        size: 44,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 13.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: Pressable(
                          onTap: _loadOrders,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 12,
                            ),
                            decoration: AppColors.skeuomorphicCtaDecoration(
                              borderRadius: 10,
                            ),
                            child: const Text(
                              'Retry',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontWeight: FontWeight.w700,
                                color: AppColors.brandContrast,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : _orders.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.all(24),
                        children: const [
                          SizedBox(height: 90),
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 48,
                            color: AppColors.textSecondary,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'No orders or bookings yet',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Your completed and active OBPARK bookings will appear here.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(20.0),
                        itemCount: _orders.length,
                        itemBuilder: (context, index) {
                          final order = _orders[index];
                          final fare =
                              order.finalFare ?? order.estimatedFare;
                          final code = order.bookingCode.isNotEmpty
                              ? order.bookingCode
                              : order.id;
                          final isDriver = order.serviceType == 'DRIVER';
                          final serviceLabel =
                              isDriver ? 'Book Driver' : 'Book Mechanic';
                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(18.0),
                            decoration: AppColors.claymorphicDecoration(
                              borderRadius: 18,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '$serviceLabel • #$code',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily: 'HelveticaNeue',
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    if (fare > 0)
                                      Text(
                                        '₹${fare.toStringAsFixed(0)}',
                                        style: const TextStyle(
                                          fontFamily: 'HelveticaNeue',
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Date: ${_formatDate(order.createdAt ?? order.scheduledAt)} • ${order.status}',
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 12.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  order.pickupAddress,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'HelveticaNeue',
                                    fontSize: 13,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                if (order.status == 'COMPLETED') ...[
                                  const SizedBox(height: 14),
                                  Pressable(
                                    onTap: () {
                                      ReceiptService.downloadAndPreviewReceipt(
                                        context,
                                        ReceiptData(
                                          title: 'Order Receipt & Invoice',
                                          serviceType: serviceLabel,
                                          bookingCode: code,
                                          bookingId: order.id,
                                          dateTime: order.createdAt ??
                                              DateTime.now(),
                                          crewName: order.crewName ??
                                              'OBCREW Partner',
                                          locationSummary:
                                              order.dropoffAddress != null &&
                                                      order.dropoffAddress!
                                                          .isNotEmpty
                                                  ? '${order.pickupAddress} -> ${order.dropoffAddress}'
                                                  : order.pickupAddress,
                                          serviceDetail: serviceLabel,
                                          items: [
                                            ReceiptLineItem(
                                              label: serviceLabel,
                                              amount: fare,
                                            ),
                                          ],
                                          totalAmount: fare,
                                          paymentStatus: 'Completed',
                                          paymentMethod: 'Online / Cash',
                                        ),
                                      );
                                    },
                                    child: Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      decoration:
                                          AppColors.skeuomorphicCtaDecoration(
                                        borderRadius: 10,
                                      ),
                                      child: const Center(
                                        child: Text(
                                          'Download Receipt',
                                          style: TextStyle(
                                            fontFamily: 'HelveticaNeue',
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.brandContrast,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
      ),
    );
  }
}
