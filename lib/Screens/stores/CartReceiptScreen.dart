import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../providers/cart_provider.dart';
import '../../providers/user_provider.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class CartReceiptScreen extends ConsumerWidget {
  final String? orderId;
  final String? paymentId;
  final double? amount;

  const CartReceiptScreen({
    super.key,
    this.orderId,
    this.paymentId,
    this.amount,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartState = ref.watch(cartProvider);
    final cartNotifier = ref.watch(cartProvider.notifier);
    final userState = ref.watch(userProvider);
    
    final String serialNumber = orderId ?? 'OBP-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'E-Receipt',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
          ),
        ),
        leading: const CustomBackButton(),
        actions: [
          IconButton(
            icon: const Icon(Icons.download, color: AppColors.brandContrast),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Downloading E-Receipt to Gallery...')),
              );
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Logo
              Center(
                child: SvgPicture.asset(
                  'assets/images/app icon and logo/OBPARK FINAL LOGO (1).svg',
                  height: 48,
                  placeholderBuilder: (context) => const Icon(Icons.local_parking, size: 40, color: AppColors.brandContrast),
                ),
              ),
              const SizedBox(height: 24),
              const Divider(color: AppColors.border),
              const SizedBox(height: 16),

              // 2. User Details
              _buildSectionTitle('Customer Details'),
              const SizedBox(height: 8),
              _buildDetailRow('Name', userState.name.isNotEmpty ? userState.name : 'Guest User'),
              const SizedBox(height: 4),
              _buildDetailRow('Phone', userState.phoneNumber.isNotEmpty ? userState.phoneNumber : 'N/A'),
              const SizedBox(height: 16),
              
              // 3. Serial Number & Barcode
              _buildSectionTitle('Order Info'),
              const SizedBox(height: 10),
              _buildTwoLineDetail('Order ID', serialNumber),
              if (paymentId != null && paymentId!.isNotEmpty) ...[
                const SizedBox(height: 8),
                _buildTwoLineDetail('Payment ID', paymentId!),
              ],
              const SizedBox(height: 16),
              Center(
                child: Column(
                  children: [
                    QrImageView(
                      data: serialNumber,
                      version: QrVersions.auto,
                      size: 90,
                      dataModuleStyle: const QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.square,
                        color: AppColors.brandPrimary,
                      ),
                      eyeStyle: const QrEyeStyle(
                        eyeShape: QrEyeShape.square,
                        color: AppColors.brandPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        serialNumber,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 9,
                          letterSpacing: 0.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Divider(color: AppColors.border),
              const SizedBox(height: 16),

              // 4. Item Details Table
              if (cartState.items.isNotEmpty) ...[
                _buildSectionTitle('Order Items'),
                const SizedBox(height: 12),
                const Row(
                  children: [
                    Expanded(flex: 3, child: Text('Item', style: TextStyle(fontFamily: 'HelveticaNeue', fontSize: 10, color: AppColors.textSecondary))),
                    Expanded(flex: 1, child: Text('Qty', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'HelveticaNeue', fontSize: 10, color: AppColors.textSecondary))),
                    Expanded(flex: 2, child: Text('Price', textAlign: TextAlign.right, style: TextStyle(fontFamily: 'HelveticaNeue', fontSize: 10, color: AppColors.textSecondary))),
                  ],
                ),
                const SizedBox(height: 8),
                ...cartState.items.map((item) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6.0),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3, 
                          child: Text(
                            item.name, 
                            style: const TextStyle(fontFamily: 'HelveticaNeue', fontSize: 12, color: AppColors.textPrimary),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Expanded(
                          flex: 1, 
                          child: Text(
                            'x${item.quantity}', 
                            textAlign: TextAlign.center, 
                            style: const TextStyle(fontFamily: 'HelveticaNeue', fontSize: 12, color: AppColors.textSecondary),
                          ),
                        ),
                        Expanded(
                          flex: 2, 
                          child: Text(
                            '₹${(item.currentPrice * item.quantity).toStringAsFixed(2)}', 
                            textAlign: TextAlign.right, 
                            style: const TextStyle(fontFamily: 'HelveticaNeue', fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 16),
                const Divider(color: AppColors.border),
                const SizedBox(height: 16),

                // 5. Total
                _buildDetailRow('Total MRP', '₹${cartNotifier.totalMRP.toStringAsFixed(2)}'),
                const SizedBox(height: 6),
                _buildDetailRow('Discount', '-₹${cartNotifier.totalDiscount.toStringAsFixed(2)}'),
                const SizedBox(height: 6),
                _buildDetailRow('Delivery Charges', '₹${cartNotifier.deliveryCharges.toStringAsFixed(2)}'),
                if (cartState.appliedCoupon != null) ...[
                  const SizedBox(height: 6),
                  _buildDetailRow('Coupon (${cartState.appliedCoupon})', '-₹${cartNotifier.discountFreeDelivery.toStringAsFixed(2)}'),
                ],
                const SizedBox(height: 12),
                const Divider(color: AppColors.border),
                const SizedBox(height: 12),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Grand Total',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    '₹${(amount ?? cartNotifier.grandTotal).toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // 6. Footer note
              const Center(
                child: Text(
                  'Thank you for shopping with Obpark!',
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'HelveticaNeue',
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: AppColors.textSecondary,
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildTwoLineDetail(String label, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          SelectableText(
            value,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}
