import 'package:flutter_riverpod/flutter_riverpod.dart';

class EvSessionRecord {
  final String sessionId;
  final String stationName;
  final String dateTime;
  final String durationText;
  final double energyKwh;
  final double cost;
  final String status;
  final double? rating;
  final String? vehicleLabel;

  const EvSessionRecord({
    required this.sessionId,
    required this.stationName,
    required this.dateTime,
    required this.durationText,
    required this.energyKwh,
    required this.cost,
    required this.status,
    this.rating,
    this.vehicleLabel,
  });
}

class EvHistoryNotifier extends Notifier<List<EvSessionRecord>> {
  @override
  List<EvSessionRecord> build() {
    return [];
  }

  void addSession(EvSessionRecord record) {
    state = [record, ...state];
  }
}

final evHistoryProvider =
    NotifierProvider<EvHistoryNotifier, List<EvSessionRecord>>(() {
  return EvHistoryNotifier();
});
