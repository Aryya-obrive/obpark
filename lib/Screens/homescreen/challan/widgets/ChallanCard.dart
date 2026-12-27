import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:ob_park/widgets/utility_section_chrome.dart';
import '../ChallanInfo.dart';

class ChallanCard extends StatelessWidget {
  final ChallanInfo challan;

  const ChallanCard({super.key, required this.challan});

  @override
  Widget build(BuildContext context) {
    final c = challan;
    final location =
        (c.place != null && c.place!.trim().isNotEmpty) ? c.place! : c.state;
    final cardKey = GlobalKey();

    return Pressable(
      onTap: () => showAnchoredSupportMenu(
        context: context,
        anchorKey: cardKey,
        title: 'Challan ${c.challanNumber}',
        body: c.offenseDetails,
        points: [
          'Amount: ₹${formatAmount(c.amount)}',
          'Status: ${c.isPaid ? 'PAID' : 'UNPAID'}',
          'Date: ${formatDate(c.date).isNotEmpty ? formatDate(c.date) : c.date}',
          'Location: ${location.isNotEmpty ? location : '—'}',
          if (c.rto != null && c.rto!.trim().isNotEmpty) 'RTO: ${c.rto}',
          if (c.courtChallan) 'Flag: Court Challan',
          ...c.offenseNames.map((o) => 'Section: $o'),
        ],
      ),
      child: Container(
        key: cardKey,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: AppColors.neumorphicDecoration(borderRadius: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CHALLAN NO.',
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          color: AppColors.textSecondary,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        c.challanNumber,
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                _pill(
                  c.isPaid ? 'PAID' : 'UNPAID',
                  c.isPaid ? AppColors.success : AppColors.error,
                ),
                if (c.courtChallan) ...[
                  const SizedBox(width: 6),
                  _pill('COURT', AppColors.warning),
                ],
              ],
            ),
            const Divider(height: 20, color: AppColors.frostedDivider),
            _line(Icons.speed_rounded, c.offenseDetails),
            const SizedBox(height: 6),
            _line(
              Icons.location_on_outlined,
              location.isNotEmpty ? location : '—',
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  formatDate(c.date).isNotEmpty ? formatDate(c.date) : c.date,
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  '₹${formatAmount(c.amount)}',
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: AppColors.brandContrast,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _pill(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'HelveticaNeue',
          color: color,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _line(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 15, color: AppColors.brandContrast),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'HelveticaNeue',
              fontSize: 12.5,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
