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
    return [
      ChallanRecord(
        challanNo: 'CHL 1234567890',
        date: '12 May 2025',
        location: 'MG Road, Delhi',
        amount: 2000,
        status: 'UNPAID',
      ),
      ChallanRecord(
        challanNo: 'CHL0987654321',
        date: '05 May 2025',
        location: 'Ring Road, Delhi',
        amount: 1500,
        status: 'PAID',
      ),
      ChallanRecord(
        challanNo: 'CHL 1122334455',
        date: '20 Apr 2025',
        location: 'NH-44, Delhi',
        amount: 500,
        status: 'PAID',
      ),
    ];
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
          amount: record.amount + 20, // Add convenience fee when paid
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
