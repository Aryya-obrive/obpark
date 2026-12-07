import 'package:flutter_riverpod/flutter_riverpod.dart';

class PuccRecord {
  final String certificateNo;
  final String dateOfGeneration;
  final String validTill;
  final String status;

  PuccRecord({
    required this.certificateNo,
    required this.dateOfGeneration,
    required this.validTill,
    required this.status,
  });
}

class PuccHistoryNotifier extends Notifier<List<PuccRecord>> {
  @override
  List<PuccRecord> build() {
    return [
      PuccRecord(
        certificateNo: 'UP14G0987654321',
        dateOfGeneration: '12 May 2024',
        validTill: '11 May 2025',
        status: 'PASS',
      ),
      PuccRecord(
        certificateNo: 'UP14G0567891234',
        dateOfGeneration: '12 May 2023',
        validTill: '11 May 2024',
        status: 'PASS',
      ),
    ];
  }

  void addRecord(PuccRecord record) {
    state = [record, ...state];
  }
}

final puccHistoryProvider = NotifierProvider<PuccHistoryNotifier, List<PuccRecord>>(() {
  return PuccHistoryNotifier();
});
