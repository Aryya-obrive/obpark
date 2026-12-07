import '../../../data/models/vehicle_challan_dto.dart';

class ChallanInfo {
  final String challanNumber;
  final String offenseDetails;
  final String? place;
  final String date;
  final String state;
  final String? rto;
  final num amount;
  final bool isPaid;
  final bool courtChallan;
  final List<String> offenseNames;

  ChallanInfo.basic(ChallanDto c)
      : challanNumber = c.challanNumber,
        offenseDetails = c.offenseDetails,
        place = c.place,
        date = c.date,
        state = c.state,
        rto = c.rto,
        amount = c.amount,
        isPaid = c.isPaid,
        courtChallan = c.courtChallan ?? false,
        offenseNames = const [];

  ChallanInfo.advanced(ChallanAdvancedDto c)
      : challanNumber = c.challanNumber,
        offenseDetails = c.offenseDetails,
        place = c.place,
        date = c.date,
        state = c.state,
        rto = c.rto,
        amount = c.amount,
        isPaid = c.isPaid,
        courtChallan = c.courtChallan,
        offenseNames = c.offenseDetailsList.map((o) => o.offenseName).toList();
}

String formatDate(String iso) {
  final d = DateTime.tryParse(iso);
  if (d == null) return '';
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${d.day} ${months[d.month - 1]} ${d.year}';
}

/// Formats an amount with Indian digit grouping, e.g. 1234567 -> 12,34,567.
String formatAmount(num amount) {
  var fixed = amount.toStringAsFixed(2);
  if (fixed.endsWith('.00')) {
    fixed = fixed.substring(0, fixed.length - 3);
  } else if (fixed.endsWith('0')) {
    fixed = fixed.substring(0, fixed.length - 1);
  }
  final neg = fixed.startsWith('-');
  final parts = (neg ? fixed.substring(1) : fixed).split('.');
  final digits = parts[0];
  final groups = <String>[];
  var end = digits.length;
  groups.add(end > 3 ? digits.substring(end - 3) : digits);
  end -= 3;
  while (end > 0) {
    final start = end > 2 ? end - 2 : 0;
    groups.add(digits.substring(start, end));
    end -= 2;
  }
  final out = groups.reversed.join(',');
  return '${neg ? '-' : ''}$out${parts.length > 1 ? '.${parts[1]}' : ''}';
}
