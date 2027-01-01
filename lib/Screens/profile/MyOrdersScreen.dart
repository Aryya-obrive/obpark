import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ob_park/Screens/stores/CartReceiptScreen.dart';
import 'package:ob_park/Screens/stores/StoreScreen.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/data/models/store_models.dart';
import 'package:ob_park/providers/cart_provider.dart';
import 'package:ob_park/providers/store_provider.dart';
import 'package:ob_park/providers/user_provider.dart';
import 'package:ob_park/services/receipt_service.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/widgets/obpark_loader.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class MyOrdersScreen extends ConsumerStatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  ConsumerState<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends ConsumerState<MyOrdersScreen> {
  static const MethodChannel _downloadsChannel =
      MethodChannel('obpark.app/downloads');

  List<StoreOrderDto> _orders = const [];
  bool _isLoading = true;
  String? _error;
  String? _busyOrderActionId;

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
      final repo = ref.read(storeRepositoryProvider);
      final allOrders = await repo.getMyOrders();
      final items = allOrders.where((o) => o.isPaid).toList();
      if (!mounted) return;
      setState(() {
        _orders = items;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '').trim();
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

  String _shortCode(String raw) {
    final trimmed = raw.trim().toUpperCase();
    if (trimmed.length <= 14) return trimmed;
    if (trimmed.startsWith('OP-')) {
      final suffix = trimmed.substring(3);
      return suffix.length > 8
          ? 'OP-${suffix.substring(suffix.length - 8)}'
          : trimmed;
    }
    return trimmed.substring(0, 12);
  }

  CartReceiptSnapshot _toReceiptSnapshot(StoreOrderDto order) {
    final cartItems = [
      for (final item in order.items)
        CartItem(
          id: item.productId.isNotEmpty ? item.productId : item.id,
          productId: item.productId,
          name: item.name,
          brand: 'OBPARK Store',
          originalPrice: item.unitPrice,
          currentPrice: item.unitPrice,
          quantity: item.quantity,
          imageUrl: item.imageUrl,
          size: item.variant,
        ),
    ];
    final mrp = order.subtotal > 0
        ? order.subtotal
        : order.items.fold<double>(0.0, (s, i) => s + i.totalPrice);
    return CartReceiptSnapshot(
      items: cartItems,
      totalMrp: mrp > 0 ? mrp : order.totalAmount,
      totalDiscount: order.discount,
      deliveryCharges: order.shipping,
      couponDiscount: 0.0,
      appliedCoupon: order.couponCode,
      grandTotal: order.totalAmount,
    );
  }

  ReceiptData _toReceiptData(StoreOrderDto order) {
    final userState = ref.read(userProvider);
    final customerName =
        userState.name.isNotEmpty ? userState.name : 'OBPARK Customer';
    final customerPhone =
        userState.phoneNumber.isNotEmpty ? userState.phoneNumber : 'N/A';

    final lineItems = <ReceiptLineItem>[
      for (final item in order.items)
        ReceiptLineItem(
          label: '${item.name} (x${item.quantity})',
          amount: item.totalPrice,
        ),
      if (order.shipping > 0)
        ReceiptLineItem(label: 'Delivery Charges', amount: order.shipping),
      if (order.discount > 0)
        ReceiptLineItem(label: 'Discount', amount: -order.discount),
    ];

    return ReceiptData(
      title: 'OBPARK Store E-Receipt',
      serviceType: 'OBPARK Store Order',
      bookingCode: order.orderCode,
      bookingId: order.paymentId ?? order.id,
      dateTime: order.createdAt ?? DateTime.now(),
      crewName: customerName,
      locationSummary: order.shippingSummary.isNotEmpty
          ? order.shippingSummary
          : customerPhone,
      serviceDetail: '${order.items.length} item(s) • ${order.status}',
      items: lineItems,
      totalAmount: order.totalAmount,
      paymentStatus: order.paymentStatus,
      paymentMethod: 'Online',
    );
  }

  void _viewOrderReceipt(StoreOrderDto order) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CartReceiptScreen(
          orderId: order.orderCode,
          paymentId: order.paymentId,
          amount: order.totalAmount,
          orderDate: order.createdAt,
          receiptSnapshot: _toReceiptSnapshot(order),
          clearCartOnExit: false,
          printDuration: const Duration(milliseconds: 1400),
        ),
      ),
    );
  }

  Future<void> _downloadOrderReceipt(StoreOrderDto order) async {
    final actionKey = 'dl_${order.id}';
    if (_busyOrderActionId == actionKey) return;
    setState(() => _busyOrderActionId = actionKey);

    try {
      final bytes = ReceiptService.buildPdfBytes(_toReceiptData(order));
      final safeCode =
          order.orderCode.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '');
      final fileName = 'OBPARK_Store_Order_$safeCode.pdf';

      if (Platform.isAndroid) {
        try {
          final saved = await _downloadsChannel.invokeMethod<String>(
            'saveToDownloads',
            <String, dynamic>{
              'fileName': fileName,
              'mimeType': 'application/pdf',
              'bytes': bytes,
            },
          );
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                saved != null && saved.isNotEmpty
                    ? 'Receipt saved to $saved'
                    : 'Receipt saved to Downloads',
              ),
              backgroundColor: AppColors.success,
            ),
          );
          return;
        } catch (_) {}
      }

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(bytes, flush: true);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/pdf')],
          text: 'OBPARK Store Order #${order.orderCode}',
          subject: 'OBPARK Store Receipt - ${order.orderCode}',
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not download receipt: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _busyOrderActionId = null);
    }
  }

  Future<void> _shareOrderReceipt(StoreOrderDto order) async {
    final actionKey = 'sh_${order.id}';
    if (_busyOrderActionId == actionKey) return;
    setState(() => _busyOrderActionId = actionKey);

    try {
      final bytes = ReceiptService.buildPdfBytes(_toReceiptData(order));
      final safeCode =
          order.orderCode.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '');
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/OBPARK_Store_Order_$safeCode.pdf');
      await file.writeAsBytes(bytes, flush: true);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/pdf')],
          text:
              'OBPARK Store Order #${order.orderCode} • Total ₹${order.totalAmount.toStringAsFixed(2)}',
          subject: 'OBPARK Store Receipt - ${order.orderCode}',
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not share receipt: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _busyOrderActionId = null);
    }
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
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadOrders,
        color: AppColors.brandContrast,
        child: _isLoading
            ? ListView.builder(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
                itemCount: 3,
                itemBuilder: (_, __) => const ObparkOrderCardSkeleton(),
              )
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
                        children: [
                          const SizedBox(height: 80),
                          const Icon(
                            Icons.shopping_bag_outlined,
                            size: 48,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No store orders yet',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Your OBPARK Store purchases and receipts will appear here.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Center(
                            child: Pressable(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const StoreScreen(),
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 12,
                                ),
                                decoration: AppColors.skeuomorphicCtaDecoration(
                                  borderRadius: 10,
                                ),
                                child: const Text(
                                  'Browse Store',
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
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
                        itemCount: _orders.length,
                        itemBuilder: (context, index) {
                          final order = _orders[index];
                          return _StoreOrderCard(
                            order: order,
                            formattedDate: _formatDate(order.createdAt),
                            shortCode: _shortCode(order.orderCode),
                            isDownloading:
                                _busyOrderActionId == 'dl_${order.id}',
                            isSharing: _busyOrderActionId == 'sh_${order.id}',
                            onView: () => _viewOrderReceipt(order),
                            onDownload: () => _downloadOrderReceipt(order),
                            onShare: () => _shareOrderReceipt(order),
                          );
                        },
                      ),
      ),
    );
  }
}

class _StoreOrderCard extends StatelessWidget {
  final StoreOrderDto order;
  final String formattedDate;
  final String shortCode;
  final bool isDownloading;
  final bool isSharing;
  final VoidCallback onView;
  final VoidCallback onDownload;
  final VoidCallback onShare;

  const _StoreOrderCard({
    required this.order,
    required this.formattedDate,
    required this.shortCode,
    required this.isDownloading,
    required this.isSharing,
    required this.onView,
    required this.onDownload,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final statusUpper = order.status.toUpperCase().replaceAll('_', ' ').trim();
    final isFailed = statusUpper == 'FAILED' || statusUpper == 'CANCELLED';
    final isReturn =
        statusUpper.contains('RETURN') || statusUpper == 'REFUNDED';
    final isTransit = statusUpper.contains('TRANSIT') ||
        statusUpper.contains('OUT FOR DELIVERY') ||
        statusUpper == 'SHIPPED' ||
        statusUpper == 'DISPATCHED' ||
        statusUpper == 'PACKED' ||
        statusUpper == 'PROCESSING';
    final badgeColor = order.isSamplePreview
        ? AppColors.brandContrast
        : isFailed
            ? AppColors.error
            : isReturn
                ? const Color(0xFFD97706)
                : isTransit
                    ? const Color(0xFF1D6FA3)
                    : AppColors.success;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: AppColors.claymorphicDecoration(borderRadius: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Order ID + Status pill + Total
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Order #$shortCode',
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: badgeColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            order.isSamplePreview ? 'SAMPLE' : statusUpper,
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: badgeColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$formattedDate • ${order.paymentStatus.toUpperCase()}',
                      style: const TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '₹${order.totalAmount.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),

          if (order.items.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.formCard,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  for (int i = 0; i < order.items.length; i++) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${order.items[i].name} × ${order.items[i].quantity}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '₹${order.items[i].totalPrice.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    if (i < order.items.length - 1) const SizedBox(height: 6),
                  ],
                ],
              ),
            ),
          ],

          if (order.shippingSummary.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    order.shippingSummary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 14),

          // Actions: View, Download, Share
          Row(
            children: [
              Expanded(
                child: _OrderActionPill(
                  icon: Icons.receipt_long_rounded,
                  label: 'View',
                  isPrimary: true,
                  onTap: onView,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _OrderActionPill(
                  icon: Icons.download_rounded,
                  label: isDownloading ? 'Saving...' : 'Download',
                  isLoading: isDownloading,
                  onTap: isDownloading ? null : onDownload,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _OrderActionPill(
                  icon: Icons.share_rounded,
                  label: isSharing ? 'Sharing...' : 'Share',
                  isLoading: isSharing,
                  onTap: isSharing ? null : onShare,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrderActionPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isPrimary;
  final bool isLoading;
  final VoidCallback? onTap;

  const _OrderActionPill({
    required this.icon,
    required this.label,
    this.isPrimary = false,
    this.isLoading = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: isPrimary
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFDEE95A), AppColors.brandPrimary],
                )
              : const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFFFFFF), Color(0xFFEFF2EB)],
                ),
          border: Border.all(
            color: isPrimary
                ? Colors.white.withValues(alpha: 0.65)
                : Colors.white,
            width: 1.5,
          ),
          boxShadow: [
            const BoxShadow(
              color: Colors.white,
              offset: Offset(-2, -2),
              blurRadius: 6,
            ),
            BoxShadow(
              color: const Color(0xFF1F2D2A).withValues(alpha: 0.08),
              offset: const Offset(2, 3),
              blurRadius: 8,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isLoading)
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 1.8,
                  color: AppColors.brandContrast,
                ),
              )
            else
              Icon(icon, size: 15, color: AppColors.brandContrast),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.brandContrast,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
