class ChallanDto {
  final int? serialNumber;
  final String challanNumber;
  final String offenseDetails;
  final String? place;
  final String date;
  final String state;
  final String? rto;
  final String upstreamCode;
  final String accusedName;
  final num amount;
  final String? status;
  final bool? courtChallan;

  ChallanDto({
    this.serialNumber,
    required this.challanNumber,
    required this.offenseDetails,
    this.place,
    required this.date,
    required this.state,
    this.rto,
    required this.upstreamCode,
    required this.accusedName,
    required this.amount,
    this.status,
    this.courtChallan,
  });

  factory ChallanDto.fromJson(Map<String, dynamic> json) {
    return ChallanDto(
      serialNumber: (json['serialNumber'] as num?)?.toInt(),
      challanNumber: json['challanNumber']?.toString() ?? '',
      offenseDetails: json['offenseDetails']?.toString() ?? '',
      place: json['place']?.toString(),
      date: json['date']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      rto: json['rto']?.toString(),
      upstreamCode: json['upstreamCode']?.toString() ?? '',
      accusedName: json['accusedName']?.toString() ?? '',
      amount: (json['amount'] is num)
          ? json['amount'] as num
          : num.tryParse(json['amount']?.toString() ?? '') ?? 0,
      status: json['status']?.toString(),
      courtChallan: json['courtChallan'] as bool?,
    );
  }

  bool get isPaid =>
      status?.toUpperCase() == 'PAID' || status?.toUpperCase() == 'DISPOSED';

  Map<String, dynamic> toJson() => {
        if (serialNumber != null) 'serialNumber': serialNumber,
        'challanNumber': challanNumber,
        'offenseDetails': offenseDetails,
        if (place != null) 'place': place,
        'date': date,
        'state': state,
        if (rto != null) 'rto': rto,
        'upstreamCode': upstreamCode,
        'accusedName': accusedName,
        'amount': amount,
        if (status != null) 'status': status,
        if (courtChallan != null) 'courtChallan': courtChallan,
      };
}

class RcChallanResponseDto {
  final String clientId;
  final List<ChallanDto> challans;
  final List<Map<String, dynamic>> blacklist;

  RcChallanResponseDto({
    required this.clientId,
    required this.challans,
    required this.blacklist,
  });

  factory RcChallanResponseDto.fromJson(Map<String, dynamic> json) {
    return RcChallanResponseDto(
      clientId: json['clientId']?.toString() ?? '',
      challans: (json['challans'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(ChallanDto.fromJson)
          .toList(),
      blacklist: (json['blacklist'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .toList(),
    );
  }
}

class OffenseDetailAdvancedDto {
  final String offenseName;

  OffenseDetailAdvancedDto({required this.offenseName});

  factory OffenseDetailAdvancedDto.fromJson(Map<String, dynamic> json) {
    return OffenseDetailAdvancedDto(
      offenseName: json['offenseName']?.toString() ?? '',
    );
  }
}

class ChallanAdvancedDto {
  final int? serialNumber;
  final String challanNumber;
  final String offenseDetails;
  final String? place;
  final List<OffenseDetailAdvancedDto> offenseDetailsList;
  final String date;
  final String dateTime;
  final String state;
  final String? rto;
  final String accusedName;
  final num amount;
  final String status;
  final bool courtChallan;
  final String? courtName;
  final String upstreamCode;

  ChallanAdvancedDto({
    this.serialNumber,
    required this.challanNumber,
    required this.offenseDetails,
    this.place,
    required this.offenseDetailsList,
    required this.date,
    required this.dateTime,
    required this.state,
    this.rto,
    required this.accusedName,
    required this.amount,
    required this.status,
    required this.courtChallan,
    this.courtName,
    required this.upstreamCode,
  });

  factory ChallanAdvancedDto.fromJson(Map<String, dynamic> json) {
    return ChallanAdvancedDto(
      serialNumber: (json['serialNumber'] as num?)?.toInt(),
      challanNumber: json['challanNumber']?.toString() ?? '',
      offenseDetails: json['offenseDetails']?.toString() ?? '',
      place: json['place']?.toString(),
      offenseDetailsList: (json['offenseDetailsList'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(OffenseDetailAdvancedDto.fromJson)
          .toList(),
      date: json['date']?.toString() ?? '',
      dateTime: json['dateTime']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      rto: json['rto']?.toString(),
      accusedName: json['accusedName']?.toString() ?? '',
      amount: (json['amount'] is num)
          ? json['amount'] as num
          : num.tryParse(json['amount']?.toString() ?? '') ?? 0,
      status: json['status']?.toString() ?? '',
      courtChallan: json['courtChallan'] as bool? ?? false,
      courtName: json['courtName']?.toString(),
      upstreamCode: json['upstreamCode']?.toString() ?? '',
    );
  }

  bool get isPaid => status.toUpperCase() == 'PAID' || status.toUpperCase() == 'DISPOSED';
}

class RcChallanAdvancedResponseDto {
  final String clientId;
  final String rcNumber;
  final List<ChallanAdvancedDto> challans;

  RcChallanAdvancedResponseDto({
    required this.clientId,
    required this.rcNumber,
    required this.challans,
  });

  factory RcChallanAdvancedResponseDto.fromJson(Map<String, dynamic> json) {
    return RcChallanAdvancedResponseDto(
      clientId: json['clientId']?.toString() ?? '',
      rcNumber: json['rcNumber']?.toString() ?? '',
      challans: (json['challans'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(ChallanAdvancedDto.fromJson)
          .toList(),
    );
  }
}
