class RcDetailsDto {
  final String clientId;
  final String rcNumber;
  final String ownerName;
  final String ownerNumber;
  final String registrationDate;
  final String registeredAt;
  final String vehicleCategory;
  final String vehicleCategoryDescription;
  final String chassisNumber;
  final String engineNumber;
  final String maker;
  final String model;
  final String bodyType;
  final String fuelType;
  final String color;
  final String cubicCapacity;
  final String insuranceCompany;
  final String insurancePolicyNumber;
  final String insuranceValidTill;
  final String manufacturingDate;
  final String normsType;
  final String rcStatus;
  final String puccNumber;
  final String puccValidTill;
  final String taxValidTill;
  final String fitnessValidTill;
  final String seatCapacity;

  RcDetailsDto({
    required this.clientId,
    required this.rcNumber,
    required this.ownerName,
    required this.ownerNumber,
    required this.registrationDate,
    required this.registeredAt,
    required this.vehicleCategory,
    required this.vehicleCategoryDescription,
    required this.chassisNumber,
    required this.engineNumber,
    required this.maker,
    required this.model,
    required this.bodyType,
    required this.fuelType,
    required this.color,
    required this.cubicCapacity,
    required this.insuranceCompany,
    required this.insurancePolicyNumber,
    required this.insuranceValidTill,
    required this.manufacturingDate,
    required this.normsType,
    required this.rcStatus,
    required this.puccNumber,
    required this.puccValidTill,
    required this.taxValidTill,
    required this.fitnessValidTill,
    required this.seatCapacity,
  });

  factory RcDetailsDto.fromJson(Map<String, dynamic> json) {
    String s(String key) => json[key]?.toString() ?? '';
    return RcDetailsDto(
      clientId: s('clientId'),
      rcNumber: s('rcNumber'),
      ownerName: s('ownerName'),
      ownerNumber: s('ownerNumber'),
      registrationDate: s('registrationDate'),
      registeredAt: s('registeredAt'),
      vehicleCategory: s('vehicleCategory'),
      vehicleCategoryDescription: s('vehicleCategoryDescription'),
      chassisNumber: s('chassisNumber'),
      engineNumber: s('engineNumber'),
      maker: s('maker'),
      model: s('model'),
      bodyType: s('bodyType'),
      fuelType: s('fuelType'),
      color: s('color'),
      cubicCapacity: s('cubicCapacity'),
      insuranceCompany: s('insuranceCompany'),
      insurancePolicyNumber: s('insurancePolicyNumber'),
      insuranceValidTill: s('insuranceValidTill'),
      manufacturingDate: s('manufacturingDate'),
      normsType: s('normsType'),
      rcStatus: s('rcStatus'),
      puccNumber: s('puccNumber'),
      puccValidTill: s('puccValidTill'),
      taxValidTill: s('taxValidTill'),
      fitnessValidTill: s('fitnessValidTill'),
      seatCapacity: s('seatCapacity'),
    );
  }

  String get vehicleDisplayName {
    final name = '$maker $model'.trim();
    return name.isEmpty ? 'Vehicle' : name;
  }

  bool get isInsured {
    final till = DateTime.tryParse(insuranceValidTill);
    return till != null && !till.isBefore(DateTime.now());
  }

  String get insuranceStatus {
    if (insuranceValidTill.isEmpty) return 'Not Insured';
    return isInsured ? 'Insured' : 'Expired';
  }
}
