import 'package:flutter_riverpod/flutter_riverpod.dart';

class ChallanRecord {
  final String challanNo;
  final String date;
  final String location;
  final int amount;
  final String status;

  ChallanRecord({
    required this.challanNo,
    required this.date,
    required this.location,
    required this.amount,
    required this.status,
  });
}

class ChallanHistoryNotifier extends Notifier<List<ChallanRecord>> {
  @override
  List<ChallanRecord> build() {
    return [];
  }

  void addRecord(ChallanRecord record) {
    state = [record, ...state];
  }

  void markAsPaid(String challanNo) {
    state = state.map((record) {
      if (record.challanNo == challanNo) {
        return ChallanRecord(
          challanNo: record.challanNo,
          date: record.date,
          location: record.location,
          amount: record.amount,
          status: 'PAID',
        );
      }
      return record;
    }).toList();
  }
}

final challanHistoryProvider = NotifierProvider<ChallanHistoryNotifier, List<ChallanRecord>>(() {
  return ChallanHistoryNotifier();
});
