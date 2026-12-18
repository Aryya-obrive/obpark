import 'package:flutter/material.dart';
import '../ChallanInfo.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class ChallanCard extends StatelessWidget {
  final ChallanInfo challan;

  const ChallanCard({super.key, required this.challan});

  @override
  Widget build(BuildContext context) {
    final c = challan;
    final location =
        (c.place != null && c.place!.trim().isNotEmpty) ? c.place! : c.state;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: challan no + status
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
                        color: Colors.grey,
                        fontSize: 9,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      c.challanNumber,
                      style: const TextStyle(
                        fontFamily: 'HelveticaNeue',
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              _statusPill(c.isPaid),
              if (c.courtChallan) ...[
                const SizedBox(width: 6),
                _courtPill(),
              ],
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 12),
          // Offence
          _detailLine(Icons.speed, 'Offence', c.offenseDetails),
          if (c.offenseNames.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: c.offenseNames
                  .map(
                    (o) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.secondarySurface,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        o,
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          color: AppColors.textPrimary,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
          // Location — full text, never truncated
          if (location.isNotEmpty) ...[
            const SizedBox(height: 12),
            _detailLine(Icons.location_on_outlined, 'Location', location),
          ],
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 10),
          // Footer: date + amount
          Row(
            children: [
              const Icon(Icons.calendar_month_outlined, size: 14, color: Colors.grey),
              const SizedBox(width: 6),
              Text(
                formatDate(c.date),
                style: const TextStyle(fontFamily: 'HelveticaNeue', color: Colors.grey, fontSize: 12),
              ),
              const Spacer(),
              Text(
                '₹${formatAmount(c.amount)}',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  color: c.isPaid ? Colors.green.shade700 : AppColors.brandPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _detailLine(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(color: AppColors.secondarySurface, shape: BoxShape.circle),
          child: Icon(icon, color: AppColors.brandContrast, size: 16),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  color: Colors.grey,
                  fontSize: 9,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value.isEmpty ? '—' : value,
                style: const TextStyle(
                  fontFamily: 'HelveticaNeue',
                  color: Colors.black87,
                  fontSize: 12.5,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _statusPill(bool isPaid) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isPaid ? Colors.green.withValues(alpha: 0.15) : Colors.red.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        isPaid ? 'PAID' : 'UNPAID',
        style: TextStyle(
          fontFamily: 'HelveticaNeue',
          color: isPaid ? Colors.green.shade700 : Colors.red,
          fontWeight: FontWeight.bold,
          fontSize: 10,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _courtPill() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'COURT',
        style: TextStyle(
          fontFamily: 'HelveticaNeue',
          color: AppColors.warning,
          fontWeight: FontWeight.bold,
          fontSize: 9,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
