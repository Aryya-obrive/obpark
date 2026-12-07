import 'package:flutter_test/flutter_test.dart';
import 'package:ob_park/Screens/homescreen/challan/ChallanInfo.dart';

void main() {
  test('formatAmount uses Indian digit grouping', () {
    expect(formatAmount(0), '0');
    expect(formatAmount(500), '500');
    expect(formatAmount(2500), '2,500');
    expect(formatAmount(100000), '1,00,000');
    expect(formatAmount(1234567), '12,34,567');
    expect(formatAmount(1234.5), '1,234.5');
    expect(formatAmount(99.99), '99.99');
  });

  test('formatDate renders dd Mon yyyy', () {
    expect(formatDate('2025-03-12T10:00:00'), '12 Mar 2025');
    expect(formatDate('garbage'), '');
  });
}
