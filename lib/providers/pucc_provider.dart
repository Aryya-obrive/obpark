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
    return [];
  }

  void addRecord(PuccRecord record) {
    state = [record, ...state];
  }
}

final puccHistoryProvider = NotifierProvider<PuccHistoryNotifier, List<PuccRecord>>(() {
  return PuccHistoryNotifier();
});
