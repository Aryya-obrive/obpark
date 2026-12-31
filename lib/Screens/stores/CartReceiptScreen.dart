import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/services/receipt_service.dart';
import '../../providers/cart_provider.dart';
import '../../providers/user_provider.dart';

class CartReceiptScreen extends ConsumerStatefulWidget {
  final String? orderId;
  final String? paymentId;
  final double? amount;
  final DateTime? orderDate;
  final CartReceiptSnapshot? receiptSnapshot;
  final ReceiptData? customReceiptData;
  final bool useBackButton;
  final bool clearCartOnExit;
  final Duration printDuration;

  const CartReceiptScreen({
    super.key,
    this.orderId,
    this.paymentId,
    this.amount,
    this.orderDate,
    this.receiptSnapshot,
    this.customReceiptData,
    this.useBackButton = false,
    this.clearCartOnExit = false,
    this.printDuration = const Duration(milliseconds: 3200),
  });

  @override
  ConsumerState<CartReceiptScreen> createState() => _CartReceiptScreenState();
}

class _CartReceiptScreenState extends ConsumerState<CartReceiptScreen>
    with SingleTickerProviderStateMixin {
  static const MethodChannel _downloadsChannel =
      MethodChannel('obpark.app/downloads');

  final GlobalKey _receiptKey = GlobalKey();
  late final AnimationController _printController;

  late final String _serialNumber;
  late final DateTime _printedAt;

  // Snapshot of cart data so clearing cart on exit never blanks the receipt.
  late final List<CartItem> _itemsSnapshot;
  late final double _totalMrpSnapshot;
  late final double _totalDiscountSnapshot;
  late final double _deliveryChargesSnapshot;
  late final double _couponDiscountSnapshot;
  late final String? _appliedCouponSnapshot;
  late final double _grandTotalSnapshot;

  bool _isPrintReady = false;
  bool _isDownloading = false;
  bool _isSharing = false;

  @override
  void initState() {
    super.initState();

    _printedAt =
        widget.customReceiptData?.dateTime ?? widget.orderDate ?? DateTime.now();
    _serialNumber = widget.customReceiptData?.bookingCode ??
        widget.orderId ??
        'OBP-${_printedAt.millisecondsSinceEpoch.toString().substring(5)}';

    final snapshot = widget.receiptSnapshot ??
        CartReceiptSnapshot.fromCart(
          ref.read(cartProvider),
          ref.read(cartProvider.notifier),
          overrideAmount: widget.customReceiptData?.totalAmount ?? widget.amount,
        );
    _itemsSnapshot = List<CartItem>.from(snapshot.items);
    _totalMrpSnapshot = snapshot.totalMrp;
    _totalDiscountSnapshot = snapshot.totalDiscount;
    _deliveryChargesSnapshot = snapshot.deliveryCharges;
    _couponDiscountSnapshot = snapshot.couponDiscount;
    _appliedCouponSnapshot = snapshot.appliedCoupon;
    _grandTotalSnapshot = snapshot.grandTotal;

    _printController = AnimationController(
      vsync: this,
      duration: widget.printDuration,
    );

    _printController.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _isPrintReady = true);
      }
    });

    _printController.forward();
  }

  @override
  void dispose() {
    _printController.dispose();
    super.dispose();
  }

  void _replayPrint() {
    setState(() => _isPrintReady = false);
    _printController.forward(from: 0);
  }

  void _goHome() {
    if (widget.clearCartOnExit) {
      ref.read(cartProvider.notifier).clearCart();
    }
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  String _formatDateTime(DateTime dt) {
    const months = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
    ];
    final local = dt.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '${local.day.toString().padLeft(2, '0')}-${months[local.month - 1]} $hh:$mm';
  }

  ReceiptData _buildReceiptData(String customerName, String customerPhone) {
    if (widget.customReceiptData != null) {
      return widget.customReceiptData!;
    }
    final lineItems = <ReceiptLineItem>[
      for (final item in _itemsSnapshot)
        ReceiptLineItem(
          label: '${item.name} (x${item.quantity})',
          amount: item.currentPrice * item.quantity,
        ),
      if (_deliveryChargesSnapshot > 0)
        ReceiptLineItem(
          label: 'Delivery Charges',
          amount: _deliveryChargesSnapshot,
        ),
      if (_totalDiscountSnapshot > 0)
        ReceiptLineItem(
          label: 'Discount',
          amount: -_totalDiscountSnapshot,
        ),
      if (_appliedCouponSnapshot != null && _couponDiscountSnapshot > 0)
        ReceiptLineItem(
          label: 'Coupon ($_appliedCouponSnapshot)',
          amount: -_couponDiscountSnapshot,
        ),
    ];

    return ReceiptData(
      title: 'OBPARK Store E-Receipt',
      serviceType: 'OBPARK Store Order',
      bookingCode: _serialNumber,
      bookingId: widget.paymentId,
      dateTime: _printedAt,
      crewName: customerName.isNotEmpty ? customerName : 'Guest User',
      locationSummary: customerPhone.isNotEmpty ? customerPhone : 'N/A',
      serviceDetail:
          '${_itemsSnapshot.length} item(s) • Paid Online${widget.paymentId != null ? ' (${widget.paymentId})' : ''}',
      items: lineItems,
      totalAmount: _grandTotalSnapshot,
      paymentStatus: 'PAID',
      paymentMethod: 'Online',
    );
  }

  Future<void> _downloadReceipt(String customerName, String customerPhone) async {
    if (_isDownloading) return;
    setState(() => _isDownloading = true);

    try {
      final receiptData = _buildReceiptData(customerName, customerPhone);
      final bytes = ReceiptService.buildPdfBytes(receiptData);
      final safeCode = _serialNumber.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '');
      final fileName = 'OBPARK_Store_Receipt_$safeCode.pdf';

      if (Platform.isAndroid) {
        try {
          final savedLocation = await _downloadsChannel.invokeMethod<String>(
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
                savedLocation != null && savedLocation.isNotEmpty
                    ? 'Receipt saved to $savedLocation'
                    : 'Receipt saved to Downloads',
              ),
              backgroundColor: AppColors.success,
              duration: const Duration(seconds: 2),
            ),
          );
          return;
        } catch (_) {
          // Fall through to share sheet fallback
        }
      }

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(bytes, flush: true);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/pdf')],
          text: 'OBPARK Store Receipt - $_serialNumber',
          subject: 'OBPARK Store Receipt - $_serialNumber',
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
      if (mounted) {
        setState(() => _isDownloading = false);
      }
    }
  }

  Future<void> _shareReceipt(String customerName, String customerPhone) async {
    if (_isSharing) return;
    setState(() => _isSharing = true);

    try {
      final dir = await getTemporaryDirectory();
      final safeCode = _serialNumber.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '');
      final boundary = _receiptKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;

      if (boundary != null) {
        final image = await boundary.toImage(pixelRatio: 3.0);
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        if (byteData != null) {
          final pngFile = File('${dir.path}/OBPARK_Store_Receipt_$safeCode.png');
          await pngFile.writeAsBytes(
            byteData.buffer.asUint8List(),
            flush: true,
          );
          await SharePlus.instance.share(
            ShareParams(
              files: [XFile(pngFile.path, mimeType: 'image/png')],
              text:
                  'OBPARK Store E-Receipt ($_serialNumber) • Total: ₹${_grandTotalSnapshot.toStringAsFixed(2)}',
              subject: 'OBPARK Store Receipt - $_serialNumber',
            ),
          );
          return;
        }
      }

      // Fallback to PDF if boundary image is unavailable
      final receiptData = _buildReceiptData(customerName, customerPhone);
      final bytes = ReceiptService.buildPdfBytes(receiptData);
      final pdfFile = File('${dir.path}/OBPARK_Store_Receipt_$safeCode.pdf');
      await pdfFile.writeAsBytes(bytes, flush: true);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(pdfFile.path, mimeType: 'application/pdf')],
          text: 'OBPARK Store E-Receipt ($_serialNumber)',
          subject: 'OBPARK Store Receipt - $_serialNumber',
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
      if (mounted) {
        setState(() => _isSharing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userState = ref.watch(userProvider);
    final customerName =
        userState.name.isNotEmpty ? userState.name : 'Guest User';
    final customerPhone =
        userState.phoneNumber.isNotEmpty ? userState.phoneNumber : 'N/A';

    return PopScope(
      canPop: widget.useBackButton,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !widget.useBackButton) {
          _goHome();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 28),
            child: Column(
              children: [
                // Scrollable simple top bar (no border, no title; scrolls away)
                Padding(
                  padding: const EdgeInsets.fromLTRB(2, 0, 2, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: widget.useBackButton
                            ? () => Navigator.of(context).pop()
                            : _goHome,
                        tooltip: widget.useBackButton ? 'Back' : 'Home',
                        icon: Icon(
                          widget.useBackButton
                              ? Icons.arrow_back_rounded
                              : Icons.home_rounded,
                          size: 22,
                          color: AppColors.brandContrast,
                        ),
                      ),
                      IconButton(
                        onPressed: _isPrintReady ? _replayPrint : null,
                        tooltip: 'Replay Print Animation',
                        icon: Icon(
                          Icons.print_rounded,
                          size: 20,
                          color: _isPrintReady
                              ? AppColors.brandContrast
                              : AppColors.textSecondary.withValues(alpha: 0.35),
                        ),
                      ),
                    ],
                  ),
                ),

                // Minimalist Pill Printer Mouth + Smooth Paper Extrusion
                AnimatedBuilder(
                  animation: _printController,
                  builder: (context, _) {
                    final t = _printController.value;
                    // 0.0 -> 0.84: paper & text print together in lockstep
                    // 0.84 -> 0.97: emerald PAID stamp slam (scale 1.7 -> 1.0)
                    const printEnd = 0.84;
                    const stampStart = 0.84;
                    const stampEnd = 0.97;

                    final printT = (t / printEnd).clamp(0.0, 1.0);
                    final isPrinting = t < printEnd;

                    // Keep paper feed and text printing on the exact same linear
                    // timeline so every line prints right as it leaves the mouth.
                    final feedFactor = printT.clamp(0.015, 1.0);

                    // Glowing print head sweeps back and forth in sync with lines
                    final sweepCycles = printT * 10.0;
                    final cycleIndex = sweepCycles.floor();
                    final cycleFrac = sweepCycles - cycleIndex;
                    final headSweep = isPrinting
                        ? (cycleIndex.isEven ? cycleFrac : (1.0 - cycleFrac))
                        : 0.5;

                    // Stamp slam animation (scale 1.7 -> 1.0)
                    final stampRaw =
                        ((t - stampStart) / (stampEnd - stampStart))
                            .clamp(0.0, 1.0);
                    final stampEased = Curves.easeOutBack.transform(stampRaw);
                    final stampScale = 1.7 - (0.7 * stampEased);
                    final stampOpacity = (stampRaw * 2.4).clamp(0.0, 1.0);

                    return Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        // Printer mouth bezel
                        _PillPrinterMouth(
                          isPrinting: isPrinting,
                          headPosition: headSweep,
                        ),

                        // Receipt paper sliding directly out of the slot
                        Padding(
                          padding: const EdgeInsets.fromLTRB(6, 14, 6, 0),
                          child: ClipRect(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              heightFactor: feedFactor,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  10,
                                  0,
                                  10,
                                  16,
                                ),
                                child: RepaintBoundary(
                                  key: _receiptKey,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      _ThermalReceiptPaper(
                                        printProgress: printT,
                                        serialNumber: _serialNumber,
                                        paymentId: widget.paymentId,
                                        printedAtText:
                                            _formatDateTime(_printedAt),
                                        customerName: customerName,
                                        customerPhone: customerPhone,
                                        items: _itemsSnapshot,
                                        totalMrp: _totalMrpSnapshot,
                                        totalDiscount: _totalDiscountSnapshot,
                                        deliveryCharges:
                                            _deliveryChargesSnapshot,
                                        couponDiscount: _couponDiscountSnapshot,
                                        appliedCoupon: _appliedCouponSnapshot,
                                        grandTotal: _grandTotalSnapshot,
                                        customReceiptData:
                                            widget.customReceiptData,
                                      ),

                                    // Rotated Emerald PAID Stamp Slam
                                    if (stampRaw > 0)
                                      Positioned(
                                        bottom: 84,
                                        right: 26,
                                        child: IgnorePointer(
                                          child: Opacity(
                                            opacity: stampOpacity,
                                            child: Transform.rotate(
                                              angle: -12 * math.pi / 180,
                                              child: Transform.scale(
                                                scale: stampScale,
                                                child:
                                                    const _PaidEmeraldStamp(),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 20),

                // Compact pill buttons at the bottom of the receipt (no fixed nav bar)
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 320),
                  switchInCurve: Curves.easeOutCubic,
                  child: _isPrintReady
                      ? Row(
                          key: const ValueKey('receipt-actions-ready'),
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _ReceiptPillButton(
                              icon: Icons.download_rounded,
                              label: _isDownloading ? 'SAVING' : 'SAVE',
                              isPrimary: true,
                              isLoading: _isDownloading,
                              onTap: _isDownloading
                                  ? null
                                  : () => _downloadReceipt(
                                        customerName,
                                        customerPhone,
                                      ),
                            ),
                            const SizedBox(width: 14),
                            _ReceiptPillButton(
                              icon: Icons.share_rounded,
                              label: _isSharing ? 'SHARING' : 'SHARE',
                              isPrimary: false,
                              isLoading: _isSharing,
                              onTap: _isSharing
                                  ? null
                                  : () => _shareReceipt(
                                        customerName,
                                        customerPhone,
                                      ),
                            ),
                          ],
                        )
                      : const Padding(
                          key: ValueKey('receipt-actions-printing'),
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 13,
                                height: 13,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.brandContrast,
                                ),
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Printing receipt...',
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PillPrinterMouth extends StatelessWidget {
  final bool isPrinting;
  final double headPosition;

  const _PillPrinterMouth({
    required this.isPrinting,
    required this.headPosition,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF141310),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final slotWidth = constraints.maxWidth;
          final headX = (slotWidth - 20) * headPosition.clamp(0.0, 1.0);
          return Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF070706),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (isPrinting)
                  Positioned(
                    left: headX,
                    top: 3,
                    child: Container(
                      width: 20,
                      height: 6,
                      decoration: BoxDecoration(
                        color: AppColors.brandPrimary,
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: [
                          BoxShadow(
                            color:
                                AppColors.brandPrimary.withValues(alpha: 0.85),
                            blurRadius: 9,
                            spreadRadius: 1.5,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ThermalReceiptPaper extends StatelessWidget {
  final double printProgress;
  final String serialNumber;
  final String? paymentId;
  final String printedAtText;
  final String customerName;
  final String customerPhone;
  final List<CartItem> items;
  final double totalMrp;
  final double totalDiscount;
  final double deliveryCharges;
  final double couponDiscount;
  final String? appliedCoupon;
  final double grandTotal;
  final ReceiptData? customReceiptData;

  const _ThermalReceiptPaper({
    required this.printProgress,
    required this.serialNumber,
    required this.paymentId,
    required this.printedAtText,
    required this.customerName,
    required this.customerPhone,
    required this.items,
    required this.totalMrp,
    required this.totalDiscount,
    required this.deliveryCharges,
    required this.couponDiscount,
    required this.appliedCoupon,
    required this.grandTotal,
    this.customReceiptData,
  });

  @override
  Widget build(BuildContext context) {
    final lines = <Widget>[
      // Top micro metadata strip
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'OBPARK',
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            printedAtText,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
      const _MonoDashedDivider(),

      // Bold Hero Total Row
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'TOTAL:',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              '₹${grandTotal.toStringAsFixed(2)}',
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 8),

      // Clean aligned key-value rows
      if (customReceiptData != null) ...[
        _MonoKeyValueRow(
            label: 'SERVICE', value: customReceiptData!.serviceType),
        _MonoKeyValueRow(label: 'PARTNER', value: customReceiptData!.crewName),
        _MonoKeyValueRow(
            label: 'ROUTE', value: customReceiptData!.locationSummary),
        _MonoKeyValueRow(
            label: 'DETAIL', value: customReceiptData!.serviceDetail),
        _MonoKeyValueRow(
            label: 'CODE', value: customReceiptData!.bookingCode),
        _MonoKeyValueRow(
            label: 'PAYMENT', value: customReceiptData!.paymentMethod),
        if (customReceiptData!.items.isNotEmpty) ...[
          const _MonoDashedDivider(),
          for (final item in customReceiptData!.items)
            _MonoKeyValueRow(
              label: item.label,
              value: '₹${item.amount.toStringAsFixed(2)}',
            ),
        ],
      ] else ...[
        _MonoKeyValueRow(label: 'CUSTOMER', value: customerName),
        _MonoKeyValueRow(label: 'PHONE', value: customerPhone),
        _MonoKeyValueRow(label: 'ORDER ID', value: serialNumber),
        if (paymentId != null && paymentId!.isNotEmpty)
          _MonoKeyValueRow(label: 'PAY ID', value: paymentId!),

        if (items.isNotEmpty) ...[
          const _MonoDashedDivider(),
          for (final item in items)
            _MonoKeyValueRow(
              label: '${item.name} x${item.quantity}',
              value: '₹${(item.currentPrice * item.quantity).toStringAsFixed(2)}',
            ),
          const SizedBox(height: 4),
          _MonoKeyValueRow(
            label: 'TOTAL MRP',
            value: '₹${totalMrp.toStringAsFixed(2)}',
          ),
          _MonoKeyValueRow(
            label: 'DISCOUNT',
            value: '-₹${totalDiscount.toStringAsFixed(2)}',
          ),
          _MonoKeyValueRow(
            label: 'DELIVERY',
            value: '₹${deliveryCharges.toStringAsFixed(2)}',
          ),
          if (appliedCoupon != null)
            _MonoKeyValueRow(
              label: 'COUPON ($appliedCoupon)',
              value: '-₹${couponDiscount.toStringAsFixed(2)}',
            ),
        ],
      ],

      const _MonoDashedDivider(),
      const Padding(
        padding: EdgeInsets.only(top: 6),
        child: Center(
          child: Text(
            '*** PAID E-RECEIPT ***',
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 13,
              letterSpacing: 1.0,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ),
      const Padding(
        padding: EdgeInsets.only(top: 6),
        child: Center(
          child: Text(
            'KEEP FOR YOUR RECORDS',
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 10.5,
              letterSpacing: 0.8,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 10),
        child: Center(
          child: QrImageView(
            data: serialNumber,
            version: QrVersions.auto,
            size: 84,
            dataModuleStyle: const QrDataModuleStyle(
              dataModuleShape: QrDataModuleShape.square,
              color: AppColors.brandContrast,
            ),
            eyeStyle: const QrEyeStyle(
              eyeShape: QrEyeShape.square,
              color: AppColors.brandContrast,
            ),
          ),
        ),
      ),
      const _MonoDashedDivider(),
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Center(
          child: Text(
            printedAtText,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ),
      const Padding(
        padding: EdgeInsets.only(top: 10),
        child: Center(
          child: Text(
            'THANK YOU FOR SHOPPING WITH OBPARK.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ),
      const Padding(
        padding: EdgeInsets.only(top: 6),
        child: Center(
          child: Text(
            'GENERATED LOCALLY VIA OBPARK.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 9.5,
              letterSpacing: 0.4,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ),
    ];

    final total = lines.length;
    final clampedProgress = printProgress.clamp(0.0, 1.0);
    final exactStep = clampedProgress * total;
    final completedFromBottom = exactStep.floor().clamp(0, total);
    final activeLineIndex = total - 1 - completedFromBottom;
    final activeLineFrac = (exactStep - completedFromBottom).clamp(0.04, 1.0);
    final isComplete = clampedProgress >= 1.0;

    return PhysicalShape(
      clipper: _ReceiptPaperClipper(),
      color: Colors.white,
      elevation: 6,
      shadowColor: Colors.black.withValues(alpha: 0.20),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Subtle shadow cast from the printer mouth lip
            Container(
              height: 14,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.14),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 2, 22, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int i = 0; i < total; i++)
                    if (isComplete || i > activeLineIndex)
                      lines[i]
                    else if (i < activeLineIndex)
                      Opacity(opacity: 0.0, child: lines[i])
                    else
                      Stack(
                        children: [
                          Opacity(opacity: 0.0, child: lines[i]),
                          ClipRect(
                            child: Align(
                              alignment: completedFromBottom.isEven
                                  ? Alignment.centerLeft
                                  : Alignment.centerRight,
                              widthFactor: activeLineFrac,
                              child: lines[i],
                            ),
                          ),
                        ],
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReceiptPillButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isPrimary;
  final bool isLoading;
  final VoidCallback? onTap;

  const _ReceiptPillButton({
    required this.icon,
    required this.label,
    required this.isPrimary,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fgColor = AppColors.brandContrast;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minWidth: 96),
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 22),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: isPrimary
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFDEE95A),
                    AppColors.brandPrimary,
                  ],
                )
              : const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFFFFFFF),
                    Color(0xFFEFF2EB),
                  ],
                ),
          border: Border.all(
            color: isPrimary
                ? Colors.white.withValues(alpha: 0.65)
                : Colors.white,
            width: 1.8,
          ),
          boxShadow: [
            const BoxShadow(
              color: Colors.white,
              offset: Offset(-4, -4),
              blurRadius: 10,
            ),
            BoxShadow(
              color: isPrimary
                  ? AppColors.brandPrimary.withValues(alpha: 0.35)
                  : const Color(0xFF1F2D2A).withValues(alpha: 0.12),
              offset: const Offset(4, 6),
              blurRadius: 14,
            ),
            BoxShadow(
              color: const Color(0xFF1F2D2A).withValues(alpha: 0.06),
              offset: const Offset(0, 3),
              blurRadius: 6,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isLoading)
              SizedBox(
                width: 17,
                height: 17,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: fgColor,
                ),
              )
            else
              Icon(icon, size: 17, color: fgColor),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 10,
                letterSpacing: 0.8,
                fontWeight: FontWeight.w800,
                color: fgColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaidEmeraldStamp extends StatelessWidget {
  const _PaidEmeraldStamp();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.success, width: 2.5),
      ),
      child: const Text(
        'PAID',
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: 22,
          letterSpacing: 3.0,
          fontWeight: FontWeight.w900,
          color: AppColors.success,
        ),
      ),
    );
  }
}

class _MonoDashedDivider extends StatelessWidget {
  const _MonoDashedDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Text(
        '----------------------------------------',
        maxLines: 1,
        overflow: TextOverflow.clip,
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: 11,
          color: AppColors.border,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

class _MonoKeyValueRow extends StatelessWidget {
  final String label;
  final String value;

  const _MonoKeyValueRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceiptPaperClipper extends CustomClipper<Path> {
  static const double _toothHeight = 9.0;
  static const double _toothWidth = 14.0;

  @override
  Path getClip(Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - _toothHeight);

    double x = size.width;
    while (x > 0) {
      final mid = (x - _toothWidth / 2).clamp(0.0, size.width);
      final next = (x - _toothWidth).clamp(0.0, size.width);
      path.lineTo(mid, size.height);
      path.lineTo(next, size.height - _toothHeight);
      x -= _toothWidth;
    }

    path.close();
    return path;
  }

  @override
  bool shouldReclip(_ReceiptPaperClipper oldClipper) => false;
}
