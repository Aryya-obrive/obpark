import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/cart_provider.dart';
import 'CartReceiptScreen.dart';

class CartPaymentSuccessScreen extends ConsumerWidget {
  final String? orderId;
  final String? paymentId;
  final double? amount;

  const CartPaymentSuccessScreen({
    super.key,
    this.orderId,
    this.paymentId,
    this.amount,
  });

  String _formatOrderId(String rawId) {
    if (rawId.contains('-') && rawId.length > 12) {
      return '#${rawId.split('-').first.toUpperCase()}';
    }
    if (rawId.startsWith('order_')) {
      return '#${rawId.replaceAll('order_', '').toUpperCase()}';
    }
    return '#$rawId';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          ref.read(cartProvider.notifier).clearCart();
          Navigator.popUntil(context, (route) => route.isFirst);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFFAFAFA),
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 90,
                            height: 90,
                            decoration: const BoxDecoration(
                              color: Color(0xFF074139),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check,
                              size: 50,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 28),
                          const Text(
                            'Payment Successful!',
                            style: TextStyle(
                              fontFamily: 'Microgramma',
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF00392F),
                            ),
                          ),
                          const SizedBox(height: 14),
                          if (orderId != null && orderId!.isNotEmpty) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8FCEB),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: const Color(0xFF8CE99A), width: 1),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.receipt_long, size: 14, color: Color(0xFF00392F)),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Order ID: ${_formatOrderId(orderId!)}',
                                    style: const TextStyle(
                                      fontFamily: 'Microgramma',
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF00392F),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  GestureDetector(
                                    onTap: () {
                                      Clipboard.setData(ClipboardData(text: orderId!));
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Order ID copied to clipboard!'),
                                          duration: Duration(seconds: 1),
                                        ),
                                      );
                                    },
                                    child: const Icon(Icons.copy, size: 13, color: Color(0xFF00392F)),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 32.0),
                            child: Text(
                              'Your order has been successfully placed.\nYou can track your order on the Home Menu.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Microgramma',
                                fontSize: 12,
                                color: Color(0xFF777777),
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x0A000000),
                          blurRadius: 10,
                          offset: Offset(0, -5),
                        ),
                      ],
                    ),
                    child: SafeArea(
                      top: false,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: double.infinity,
                            height: 50,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF1A817F), Color(0xFF59D0B5)],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                              borderRadius: BorderRadius.circular(25),
                            ),
                            child: ElevatedButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Downloading E-Receipt...'), duration: Duration(seconds: 2)),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                              ),
                              child: const Text(
                                'Download E-Receipt',
                                style: TextStyle(
                                  fontFamily: 'Microgramma',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => CartReceiptScreen(
                                      orderId: orderId,
                                      paymentId: paymentId,
                                      amount: amount,
                                    ),
                                  ),
                                );
                              },
                              style: TextButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                              ),
                              child: const Text(
                                'View E-Receipt',
                                style: TextStyle(
                                  fontFamily: 'Microgramma',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF074139),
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
              Positioned(
                top: 8,
                left: 8,
                child: IconButton(
                  icon: const Icon(Icons.home, color: Color(0xFF00392F), size: 28),
                  onPressed: () {
                    ref.read(cartProvider.notifier).clearCart();
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
