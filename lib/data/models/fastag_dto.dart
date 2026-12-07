class FastagResponseDto {
  final String clientId;
  final String rcNumber;
  final String bankName;
  final String tagId;
  final String status;

  FastagResponseDto({
    required this.clientId,
    required this.rcNumber,
    required this.bankName,
    required this.tagId,
    required this.status,
  });

  factory FastagResponseDto.fromJson(Map<String, dynamic> json) {
    return FastagResponseDto(
      clientId: json['clientId']?.toString() ?? '',
      rcNumber: json['rcNumber']?.toString() ?? '',
      bankName: json['bankName']?.toString() ?? '',
      tagId: json['tagId']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
    );
  }
}

class FastagTransactionDto {
  final String laneDirection;
  final String transactionDateTime;
  final String seqNo;
  final String tollPlazaGeocode;
  final String tollPlazaName;
  final String vehicleType;

  FastagTransactionDto({
    required this.laneDirection,
    required this.transactionDateTime,
    required this.seqNo,
    required this.tollPlazaGeocode,
    required this.tollPlazaName,
    required this.vehicleType,
  });

  factory FastagTransactionDto.fromJson(Map<String, dynamic> json) {
    return FastagTransactionDto(
      laneDirection: json['laneDirection']?.toString() ?? '',
      transactionDateTime: json['transactionDateTime']?.toString() ?? '',
      seqNo: json['seqNo']?.toString() ?? '',
      tollPlazaGeocode: json['tollPlazaGeocode']?.toString() ?? '',
      tollPlazaName: json['tollPlazaName']?.toString() ?? '',
      vehicleType: json['vehicleType']?.toString() ?? '',
    );
  }
}

class FastagV2ResponseDto {
  final String clientId;
  final String rcNumber;
  final String bankName;
  final String tagId;
  final List<FastagTransactionDto> transactions;
  final String status;

  FastagV2ResponseDto({
    required this.clientId,
    required this.rcNumber,
    required this.bankName,
    required this.tagId,
    required this.transactions,
    required this.status,
  });

  factory FastagV2ResponseDto.fromJson(Map<String, dynamic> json) {
    return FastagV2ResponseDto(
      clientId: json['clientId']?.toString() ?? '',
      rcNumber: json['rcNumber']?.toString() ?? '',
      bankName: json['bankName']?.toString() ?? '',
      tagId: json['tagId']?.toString() ?? '',
      transactions: (json['transactions'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(FastagTransactionDto.fromJson)
          .toList(),
      status: json['status']?.toString() ?? '',
    );
  }
}

class FastagBalanceResponseDto {
  final String clientId;
  final String rcNumber;
  final String providerName;
  final String providerCode;
  final String customerName;
  final String availableRechargeLimit;
  final String availableBalance;
  final String tagStatus;
  final String vehicleClass;
  final String vehicleClassDesc;
  final String? modelName;

  FastagBalanceResponseDto({
    required this.clientId,
    required this.rcNumber,
    required this.providerName,
    required this.providerCode,
    required this.customerName,
    required this.availableRechargeLimit,
    required this.availableBalance,
    required this.tagStatus,
    required this.vehicleClass,
    required this.vehicleClassDesc,
    this.modelName,
  });

  factory FastagBalanceResponseDto.fromJson(Map<String, dynamic> json) {
    return FastagBalanceResponseDto(
      clientId: json['clientId']?.toString() ?? '',
      rcNumber: json['rcNumber']?.toString() ?? '',
      providerName: json['providerName']?.toString() ?? '',
      providerCode: json['providerCode']?.toString() ?? '',
      customerName: json['customerName']?.toString() ?? '',
      availableRechargeLimit: json['availableRechargeLimit']?.toString() ?? '0',
      availableBalance: json['availableBalance']?.toString() ?? '0',
      tagStatus: json['tagStatus']?.toString() ?? '',
      vehicleClass: json['vehicleClass']?.toString() ?? '',
      vehicleClassDesc: json['vehicleClassDesc']?.toString() ?? '',
      modelName: json['modelName']?.toString(),
    );
  }

  double get balance => num.tryParse(availableBalance)?.toDouble() ?? 0;
  double get rechargeLimit => num.tryParse(availableRechargeLimit)?.toDouble() ?? 0;
}
