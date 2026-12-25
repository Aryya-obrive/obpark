import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:ob_park/widgets/liquid_glass_bottom_sheet.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ReceiptLineItem {
  final String label;
  final double amount;

  const ReceiptLineItem({required this.label, required this.amount});
}

class ReceiptData {
  final String title;
  final String serviceType;
  final String bookingCode;
  final String? bookingId;
  final DateTime dateTime;
  final String crewName;
  final String locationSummary;
  final String serviceDetail;
  final List<ReceiptLineItem> items;
  final double totalAmount;
  final String paymentStatus;
  final String paymentMethod;

  const ReceiptData({
    required this.title,
    required this.serviceType,
    required this.bookingCode,
    this.bookingId,
    required this.dateTime,
    required this.crewName,
    required this.locationSummary,
    required this.serviceDetail,
    this.items = const [],
    required this.totalAmount,
    required this.paymentStatus,
    this.paymentMethod = 'Online / Cash',
  });
}

/// Generates valid PDF 1.4 receipts/invoices and presents an interactive
/// preview & share/save bottom sheet without external PDF dependencies.
class ReceiptService {
  ReceiptService._();

  static const MethodChannel _downloadsChannel =
      MethodChannel('obpark.app/downloads');

  static String _formatDate(DateTime dt) {
    final local = dt.toLocal();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final h = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final m = local.minute.toString().padLeft(2, '0');
    final ap = local.hour >= 12 ? 'PM' : 'AM';
    return '${local.day.toString().padLeft(2, '0')} ${months[local.month - 1]} ${local.year}, $h:$m $ap';
  }

  static String _pdfEscape(String raw) {
    final sanitized = raw
        .replaceAll('₹', 'INR ')
        .replaceAll('•', '-')
        .replaceAll('→', '->')
        .replaceAll('–', '-')
        .replaceAll('—', '-')
        .replaceAll(RegExp(r'[^\x20-\x7E]'), '');
    return sanitized
        .replaceAll(r'\', r'\\')
        .replaceAll('(', r'\(')
        .replaceAll(')', r'\)');
  }

  static List<String> _wrapText(String text, int maxChars) {
    final words = text.trim().split(RegExp(r'\s+'));
    final lines = <String>[];
    var current = '';
    for (final w in words) {
      if (current.isEmpty) {
        current = w;
      } else if (current.length + 1 + w.length <= maxChars) {
        current = '$current $w';
      } else {
        lines.add(current);
        current = w;
      }
    }
    if (current.isNotEmpty) lines.add(current);
    return lines.isEmpty ? ['-'] : lines;
  }

  /// Builds a valid single-page A4 PDF 1.4 document for [data].
  static Uint8List buildPdfBytes(ReceiptData data) {
    final buf = StringBuffer();

    // Header band (#D5E24A)
    buf.writeln('0.835 0.886 0.290 rg');
    buf.writeln('36 734 523 72 re f');

    // Brand Title (#2A2720)
    buf.writeln('0.165 0.153 0.125 rg');
    buf.writeln('BT /F2 22 Tf 52 778 Td (${_pdfEscape("OBPARK")}) Tj ET');
    buf.writeln('BT /F1 10 Tf 52 758 Td (${_pdfEscape("OFFICIAL RECEIPT & TAX INVOICE")}) Tj ET');
    buf.writeln('BT /F2 11 Tf 390 778 Td (${_pdfEscape("INV-${data.bookingCode}")}) Tj ET');
    buf.writeln('BT /F1 9 Tf 390 758 Td (${_pdfEscape(_formatDate(data.dateTime))}) Tj ET');

    var y = 706;
    void drawLabelValue(String label, String value) {
      buf.writeln('0.471 0.522 0.498 rg');
      buf.writeln('BT /F1 10 Tf 44 $y Td (${_pdfEscape(label)}) Tj ET');
      buf.writeln('0.149 0.204 0.192 rg');
      final wrapped = _wrapText(value, 54);
      for (var i = 0; i < wrapped.length; i++) {
        buf.writeln('BT /F2 10 Tf 185 ${y - (i * 14)} Td (${_pdfEscape(wrapped[i])}) Tj ET');
      }
      y -= (wrapped.length * 14) + 8;
    }

    drawLabelValue('Service', data.serviceType);
    drawLabelValue('Booking Code', data.bookingCode);
    if (data.bookingId != null && data.bookingId!.trim().isNotEmpty) {
      drawLabelValue('Reference ID', data.bookingId!.trim());
    }
    drawLabelValue('Assigned Crew', data.crewName);
    drawLabelValue('Service Detail', data.serviceDetail);
    drawLabelValue('Location / Route', data.locationSummary);
    drawLabelValue('Payment Status', '${data.paymentStatus} (${data.paymentMethod})');

    // Divider (#A3B197)
    y -= 6;
    buf.writeln('0.639 0.694 0.592 RG 1 w');
    buf.writeln('44 $y m 551 $y l S');
    y -= 22;

    // Charges Header (#2A2720)
    buf.writeln('0.165 0.153 0.125 rg');
    buf.writeln('BT /F2 11 Tf 44 $y Td (${_pdfEscape("CHARGE BREAKDOWN")}) Tj ET');
    buf.writeln('BT /F2 11 Tf 460 $y Td (${_pdfEscape("AMOUNT")}) Tj ET');
    y -= 18;

    final effectiveItems = data.items.isNotEmpty
        ? data.items
        : [
            ReceiptLineItem(
              label: '${data.serviceType} (${data.serviceDetail})',
              amount: data.totalAmount,
            ),
          ];

    buf.writeln('0.149 0.204 0.192 rg');
    for (final item in effectiveItems) {
      final itemLines = _wrapText(item.label, 52);
      for (var i = 0; i < itemLines.length; i++) {
        buf.writeln('BT /F1 10 Tf 44 ${y - (i * 13)} Td (${_pdfEscape(itemLines[i])}) Tj ET');
      }
      buf.writeln(
        'BT /F1 10 Tf 460 $y Td (${_pdfEscape("INR ${item.amount.toStringAsFixed(2)}")}) Tj ET',
      );
      y -= (itemLines.length * 13) + 8;
    }

    // Total Box (#E3ECE7)
    y -= 6;
    buf.writeln('0.890 0.925 0.906 rg');
    buf.writeln('44 ${y - 10} 507 32 re f');
    buf.writeln('0.165 0.153 0.125 rg');
    buf.writeln('BT /F2 12 Tf 56 $y Td (${_pdfEscape("TOTAL AMOUNT")}) Tj ET');
    buf.writeln(
      'BT /F2 13 Tf 448 $y Td (${_pdfEscape("INR ${data.totalAmount.toStringAsFixed(2)}")}) Tj ET',
    );

    // Footer
    buf.writeln('0.471 0.522 0.498 rg');
    buf.writeln(
      'BT /F1 9 Tf 44 54 Td (${_pdfEscape("Generated by OBPARK (Obrive Industries) - Thank you for choosing OBPARK.")}) Tj ET',
    );

    final stream = buf.toString();
    final objects = <String>[
      '1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n',
      '2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n',
      '3 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources << /Font << /F1 4 0 R /F2 5 0 R >> >> /Contents 6 0 R >>\nendobj\n',
      '4 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>\nendobj\n',
      '5 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold >>\nendobj\n',
      '6 0 obj\n<< /Length ${latin1.encode(stream).length} >>\nstream\n$stream\nendstream\nendobj\n',
    ];

    final pdf = StringBuffer('%PDF-1.4\n');
    final offsets = <int>[0];
    for (final obj in objects) {
      offsets.add(latin1.encode(pdf.toString()).length);
      pdf.write(obj);
    }
    final xrefOffset = latin1.encode(pdf.toString()).length;
    pdf.writeln('xref');
    pdf.writeln('0 ${objects.length + 1}');
    pdf.writeln('0000000000 65535 f ');
    for (var i = 1; i <= objects.length; i++) {
      pdf.writeln('${offsets[i].toString().padLeft(10, '0')} 00000 n ');
    }
    pdf.writeln('trailer');
    pdf.writeln('<< /Size ${objects.length + 1} /Root 1 0 R >>');
    pdf.writeln('startxref');
    pdf.writeln('$xrefOffset');
    pdf.write('%%EOF');

    return Uint8List.fromList(latin1.encode(pdf.toString()));
  }

  /// Saves the PDF file to app storage and opens a preview + share/save sheet.
  static Future<void> downloadAndPreviewReceipt(
    BuildContext context,
    ReceiptData data,
  ) async {
    final safeCode = data.bookingCode
        .replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_')
        .replaceAll(RegExp(r'_+'), '_');
    final fileName = 'OBPARK_Receipt_$safeCode.pdf';
    final bytes = buildPdfBytes(data);

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);

    if (!context.mounted) return;
    await showLiquidGlassBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        final bottomInset = MediaQuery.of(sheetCtx).padding.bottom;
        final receiptKey = GlobalKey();
        String? savedBannerText;
        final items = data.items.isNotEmpty
            ? data.items
            : [
                ReceiptLineItem(
                  label: '${data.serviceType} (${data.serviceDetail})',
                  amount: data.totalAmount,
                ),
              ];
        final shareCaption =
            'OBPARK ${data.serviceType} Receipt (INV-${data.bookingCode}) - ₹${data.totalAmount.toStringAsFixed(2)}';
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(20, 8, 20, 20 + bottomInset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              RepaintBoundary(
                key: receiptKey,
                child: Container(
                  decoration: AppColors.frostedDecoration(borderRadius: 20),
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.brandPrimary,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    data.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.brandContrast,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'OBPARK • INV-${data.bookingCode}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'HelveticaNeue',
                                      fontSize: 10.5,
                                      color: AppColors.brandContrast,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.brandContrast,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                data.paymentStatus.toUpperCase(),
                                style: const TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.brandPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      _previewRow('Date', _formatDate(data.dateTime)),
                      _previewRow('Service', data.serviceType),
                      _previewRow('Crew', data.crewName),
                      _previewRow('Location', data.locationSummary),
                      const Divider(height: 22),
                      ...items.map(
                        (item) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  item.label,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              Text(
                                '₹${item.amount.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontFamily: 'HelveticaNeue',
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.secondarySurface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Amount',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.brandContrast,
                              ),
                            ),
                            Text(
                              '₹${data.totalAmount.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppColors.brandContrast,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (savedBannerText != null) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.success.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_rounded,
                          size: 16, color: AppColors.success),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          savedBannerText!,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.success,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    String savedLocation = 'App Documents/$fileName';
                    if (Platform.isAndroid) {
                      try {
                        final res = await _downloadsChannel.invokeMethod<String>(
                          'saveToDownloads',
                          <String, dynamic>{
                            'fileName': fileName,
                            'mimeType': 'application/pdf',
                            'bytes': bytes,
                          },
                        );
                        if (res != null && res.isNotEmpty) {
                          savedLocation = res;
                        }
                      } catch (_) {
                        // Fallback to share sheet so user can save to Files/Drive
                        await SharePlus.instance.share(
                          ShareParams(
                            files: [XFile(file.path, mimeType: 'application/pdf')],
                            text: shareCaption,
                            subject: 'OBPARK Receipt - ${data.bookingCode}',
                          ),
                        );
                        return;
                      }
                    } else {
                      await SharePlus.instance.share(
                        ShareParams(
                          files: [XFile(file.path, mimeType: 'application/pdf')],
                          text: shareCaption,
                          subject: 'OBPARK Receipt - ${data.bookingCode}',
                        ),
                      );
                      return;
                    }
                    setSheetState(() {
                      savedBannerText = 'PDF saved to $savedLocation';
                    });
                  },
                  icon: const Icon(Icons.download_rounded, size: 19),
                  label: const Text(
                    'Download PDF',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandPrimary,
                    foregroundColor: AppColors.brandContrast,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final boundary = receiptKey.currentContext
                              ?.findRenderObject() as RenderRepaintBoundary?;
                          if (boundary == null) return;
                          final image = await boundary.toImage(pixelRatio: 3.0);
                          final byteData = await image.toByteData(
                            format: ui.ImageByteFormat.png,
                          );
                          if (byteData == null) return;
                          final pngFile = File(
                            '${dir.path}/OBPARK_Receipt_$safeCode.png',
                          );
                          await pngFile.writeAsBytes(
                            byteData.buffer.asUint8List(),
                            flush: true,
                          );
                          await SharePlus.instance.share(
                            ShareParams(
                              files: [XFile(pngFile.path, mimeType: 'image/png')],
                              text: shareCaption,
                              subject: 'OBPARK Receipt - ${data.bookingCode}',
                            ),
                          );
                        },
                        icon: const Icon(Icons.share_rounded, size: 17),
                        label: const Text(
                          'Share Image',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.brandContrast,
                          side: const BorderSide(
                            color: AppColors.brandContrast,
                            width: 1.2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await SharePlus.instance.share(
                            ShareParams(
                              files: [XFile(file.path, mimeType: 'application/pdf')],
                              text: shareCaption,
                              subject: 'OBPARK Receipt - ${data.bookingCode}',
                            ),
                          );
                        },
                        icon: const Icon(Icons.picture_as_pdf_rounded, size: 17),
                        label: const Text(
                          'Share PDF',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.brandContrast,
                          side: const BorderSide(
                            color: AppColors.brandContrast,
                            width: 1.2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
          },
        );
      },
    );
  }

  static Widget _previewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 86,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
