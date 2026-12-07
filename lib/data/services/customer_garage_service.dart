import 'dart:convert';
import 'package:ob_park/data/services/api_client.dart';

class CustomerGarageException implements Exception {
  final String message;
  final int? statusCode;

  const CustomerGarageException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class CustomerAddressDto {
  final String id;
  final String firstName;
  final String lastName;
  final String streetAddress;
  final String? apartmentSuite;
  final String city;
  final String zipCode;
  final String phoneNumber;
  final String email;
  final String label;
  final String type;
  final double? latitude;
  final double? longitude;
  final bool isDefault;

  const CustomerAddressDto({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.streetAddress,
    this.apartmentSuite,
    required this.city,
    required this.zipCode,
    required this.phoneNumber,
    required this.email,
    required this.label,
    required this.type,
    this.latitude,
    this.longitude,
    this.isDefault = false,
  });

  String get fullName => '$firstName $lastName'.trim();

  String get formattedAddress {
    final parts = [
      streetAddress,
      if (apartmentSuite != null && apartmentSuite!.trim().isNotEmpty)
        apartmentSuite!.trim(),
      city,
      zipCode,
    ].where((p) => p.trim().isNotEmpty).toList();
    return parts.join(', ');
  }

  Map<String, dynamic> toUiMap() => {
        'id': id,
        'firstName': firstName,
        'lastName': lastName,
        'name': fullName,
        'houseNo': apartmentSuite ?? '',
        'landmark': city,
        'streetAddress': streetAddress,
        'city': city,
        'zipCode': zipCode,
        'fullAddress': formattedAddress,
        'address': formattedAddress,
        'contact': phoneNumber,
        'phoneNumber': phoneNumber,
        'email': email,
        'label': label,
        'type': label == 'WORK'
            ? 'Office'
            : (label == 'OTHER' ? 'Other' : 'Home'),
        'isDefault': isDefault,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      };

  static double? _toDouble(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v.trim());
    return null;
  }

  factory CustomerAddressDto.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] is Map<String, dynamic>)
        ? json['data'] as Map<String, dynamic>
        : json;
    return CustomerAddressDto(
      id: data['id']?.toString() ?? '',
      firstName: data['firstName']?.toString() ?? '',
      lastName: data['lastName']?.toString() ?? '',
      streetAddress: data['streetAddress']?.toString() ?? '',
      apartmentSuite: data['apartmentSuite']?.toString(),
      city: data['city']?.toString() ?? '',
      zipCode: data['zipCode']?.toString() ?? '',
      phoneNumber: data['phoneNumber']?.toString() ?? '',
      email: data['email']?.toString() ?? '',
      label: (data['label']?.toString() ?? 'HOME').toUpperCase(),
      type: (data['type']?.toString() ?? 'HOME').toUpperCase(),
      latitude: _toDouble(data['latitude']),
      longitude: _toDouble(data['longitude']),
      isDefault: data['isDefault'] as bool? ?? false,
    );
  }
}

class CustomerVehicleDto {
  final String id;
  final String registrationNumber;
  final String? maker;
  final String? model;
  final String? fuelType;
  final String? nickname;
  final bool isDefault;

  const CustomerVehicleDto({
    required this.id,
    required this.registrationNumber,
    this.maker,
    this.model,
    this.fuelType,
    this.nickname,
    this.isDefault = false,
  });

  String get displayName {
    final title = [maker, model]
        .where((e) => e != null && e.trim().isNotEmpty)
        .join(' ')
        .trim();
    if (title.isNotEmpty) return title;
    if (nickname != null && nickname!.trim().isNotEmpty) return nickname!.trim();
    return registrationNumber;
  }

  factory CustomerVehicleDto.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] is Map<String, dynamic>)
        ? json['data'] as Map<String, dynamic>
        : json;
    return CustomerVehicleDto(
      id: data['id']?.toString() ?? '',
      registrationNumber: data['registrationNumber']?.toString() ?? '',
      maker: data['maker']?.toString(),
      model: data['model']?.toString(),
      fuelType: data['fuelType']?.toString(),
      nickname: data['nickname']?.toString(),
      isDefault: data['isDefault'] as bool? ?? false,
    );
  }
}

class CustomerCardDto {
  final String id;
  final String cardholderName;
  final String cardBrand;
  final String cardLast4;
  final int expiryMonth;
  final int expiryYear;
  final bool isDefault;

  const CustomerCardDto({
    required this.id,
    required this.cardholderName,
    required this.cardBrand,
    required this.cardLast4,
    required this.expiryMonth,
    required this.expiryYear,
    this.isDefault = false,
  });

  String get maskedNumber => '**** **** **** $cardLast4';

  String get formattedExpiry =>
      '${expiryMonth.toString().padLeft(2, '0')}/${(expiryYear % 100).toString().padLeft(2, '0')}';

  static int _toInt(dynamic v, int fallback) {
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v.trim()) ?? fallback;
    return fallback;
  }

  factory CustomerCardDto.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] is Map<String, dynamic>)
        ? json['data'] as Map<String, dynamic>
        : json;
    return CustomerCardDto(
      id: data['id']?.toString() ?? '',
      cardholderName: data['cardholderName']?.toString() ?? '',
      cardBrand: data['cardBrand']?.toString() ?? 'CARD',
      cardLast4: data['cardLast4']?.toString() ?? '0000',
      expiryMonth: _toInt(data['expiryMonth'], 1),
      expiryYear: _toInt(data['expiryYear'], 2028),
      isDefault: data['isDefault'] as bool? ?? false,
    );
  }
}

class CustomerGarageService {
  final ApiClient _apiClient;

  CustomerGarageService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  List<dynamic> _extractList(String body) {
    final decoded = jsonDecode(body);
    if (decoded is List) return decoded;
    if (decoded is Map<String, dynamic>) {
      if (decoded['data'] is List) return decoded['data'] as List<dynamic>;
      if (decoded['items'] is List) return decoded['items'] as List<dynamic>;
    }
    return const [];
  }

  String _extractError(String body, String fallback) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic> && decoded['message'] != null) {
        final msg = decoded['message'];
        if (msg is List) return msg.join(', ');
        return msg.toString();
      }
    } catch (_) {}
    return fallback;
  }

  // ===========================================================================
  // 1. Saved Addresses (/customer/addresses)
  // ===========================================================================

  Future<List<CustomerAddressDto>> getAddresses() async {
    final response = await _apiClient.get('/customer/addresses');
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return _extractList(response.body)
          .whereType<Map<String, dynamic>>()
          .map(CustomerAddressDto.fromJson)
          .toList();
    }
    throw CustomerGarageException(
      _extractError(response.body, 'Failed to load addresses (${response.statusCode}).'),
      statusCode: response.statusCode,
    );
  }

  Future<CustomerAddressDto> addAddress({
    required String firstName,
    required String lastName,
    required String streetAddress,
    String? apartmentSuite,
    required String city,
    required String zipCode,
    required String phoneNumber,
    required String email,
    String label = 'HOME',
    String type = 'HOME',
    double? latitude,
    double? longitude,
    bool isDefault = false,
  }) async {
    final response = await _apiClient.post(
      '/customer/addresses',
      body: {
        'firstName': firstName.trim(),
        'lastName': lastName.trim().isEmpty ? '-' : lastName.trim(),
        'country': 'India',
        'streetAddress': streetAddress.trim(),
        if (apartmentSuite != null && apartmentSuite.trim().isNotEmpty)
          'apartmentSuite': apartmentSuite.trim(),
        'city': city.trim(),
        'zipCode': zipCode.trim(),
        'phoneNumber': phoneNumber.trim(),
        'email': email.trim(),
        'label': label.toUpperCase(),
        'type': type.toUpperCase(),
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
        'isDefault': isDefault,
      },
    );
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return CustomerAddressDto.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }
    throw CustomerGarageException(
      _extractError(response.body, 'Failed to save address (${response.statusCode}).'),
      statusCode: response.statusCode,
    );
  }

  Future<CustomerAddressDto> updateAddress(
    String addressId, {
    String? firstName,
    String? lastName,
    String? streetAddress,
    String? apartmentSuite,
    String? city,
    String? zipCode,
    String? phoneNumber,
    String? email,
    String? label,
    String? type,
    bool? isDefault,
  }) async {
    final response = await _apiClient.patch(
      '/customer/addresses/$addressId',
      body: {
        if (firstName != null) 'firstName': firstName.trim(),
        if (lastName != null) 'lastName': lastName.trim(),
        if (streetAddress != null) 'streetAddress': streetAddress.trim(),
        if (apartmentSuite != null) 'apartmentSuite': apartmentSuite.trim(),
        if (city != null) 'city': city.trim(),
        if (zipCode != null) 'zipCode': zipCode.trim(),
        if (phoneNumber != null) 'phoneNumber': phoneNumber.trim(),
        if (email != null) 'email': email.trim(),
        if (label != null) 'label': label.toUpperCase(),
        if (type != null) 'type': type.toUpperCase(),
        if (isDefault != null) 'isDefault': isDefault,
      },
    );
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return CustomerAddressDto.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }
    throw CustomerGarageException(
      _extractError(response.body, 'Failed to update address (${response.statusCode}).'),
      statusCode: response.statusCode,
    );
  }

  Future<CustomerAddressDto> setDefaultAddress(String addressId) async {
    final response =
        await _apiClient.patch('/customer/addresses/$addressId/default');
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return CustomerAddressDto.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }
    throw CustomerGarageException(
      _extractError(response.body, 'Failed to set default address (${response.statusCode}).'),
      statusCode: response.statusCode,
    );
  }

  Future<void> deleteAddress(String addressId) async {
    final response = await _apiClient.delete('/customer/addresses/$addressId');
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw CustomerGarageException(
        _extractError(response.body, 'Failed to delete address (${response.statusCode}).'),
        statusCode: response.statusCode,
      );
    }
  }

  // ===========================================================================
  // 2. Saved Vehicles / Garage (/customer/vehicles)
  // ===========================================================================

  Future<List<CustomerVehicleDto>> getVehicles() async {
    final response = await _apiClient.get('/customer/vehicles');
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return _extractList(response.body)
          .whereType<Map<String, dynamic>>()
          .map(CustomerVehicleDto.fromJson)
          .toList();
    }
    throw CustomerGarageException(
      _extractError(response.body, 'Failed to load vehicles (${response.statusCode}).'),
      statusCode: response.statusCode,
    );
  }

  Future<CustomerVehicleDto> addVehicle({
    required String registrationNumber,
    String? maker,
    String? model,
    String? fuelType,
    String? nickname,
    bool isDefault = false,
  }) async {
    final normalizedPlate =
        registrationNumber.replaceAll(RegExp(r'\s+'), '').toUpperCase();
    final response = await _apiClient.post(
      '/customer/vehicles',
      body: {
        'registrationNumber': normalizedPlate,
        if (maker != null && maker.trim().isNotEmpty) 'maker': maker.trim(),
        if (model != null && model.trim().isNotEmpty) 'model': model.trim(),
        if (fuelType != null && fuelType.trim().isNotEmpty)
          'fuelType': fuelType.trim(),
        if (nickname != null && nickname.trim().isNotEmpty)
          'nickname': nickname.trim(),
        'isDefault': isDefault,
      },
    );
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return CustomerVehicleDto.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }
    throw CustomerGarageException(
      _extractError(response.body, 'Failed to add vehicle (${response.statusCode}).'),
      statusCode: response.statusCode,
    );
  }

  Future<CustomerVehicleDto> updateVehicle({
    required String vehicleId,
    String? registrationNumber,
    String? maker,
    String? model,
    String? fuelType,
    String? nickname,
    bool? isDefault,
  }) async {
    final body = <String, dynamic>{};
    if (registrationNumber != null && registrationNumber.trim().isNotEmpty) {
      body['registrationNumber'] =
          registrationNumber.replaceAll(RegExp(r'\s+'), '').toUpperCase();
    }
    if (maker != null && maker.trim().isNotEmpty) body['maker'] = maker.trim();
    if (model != null && model.trim().isNotEmpty) body['model'] = model.trim();
    if (fuelType != null && fuelType.trim().isNotEmpty) {
      body['fuelType'] = fuelType.trim();
    }
    if (nickname != null && nickname.trim().isNotEmpty) {
      body['nickname'] = nickname.trim();
    }
    if (isDefault != null) body['isDefault'] = isDefault;

    final response = await _apiClient.patch(
      '/customer/vehicles/$vehicleId',
      body: body,
    );
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return CustomerVehicleDto.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }
    throw CustomerGarageException(
      _extractError(response.body, 'Failed to update vehicle (${response.statusCode}).'),
      statusCode: response.statusCode,
    );
  }

  Future<CustomerVehicleDto> setDefaultVehicle(String vehicleId) async {
    final response =
        await _apiClient.patch('/customer/vehicles/$vehicleId/default');
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return CustomerVehicleDto.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }
    throw CustomerGarageException(
      _extractError(response.body, 'Failed to set default vehicle (${response.statusCode}).'),
      statusCode: response.statusCode,
    );
  }

  Future<void> deleteVehicle(String vehicleId) async {
    final response = await _apiClient.delete('/customer/vehicles/$vehicleId');
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw CustomerGarageException(
        _extractError(response.body, 'Failed to remove vehicle (${response.statusCode}).'),
        statusCode: response.statusCode,
      );
    }
  }

  Future<CustomerVehicleDto?> getBookingAutoFill({String? vehicleId}) async {
    try {
      final path = (vehicleId != null && vehicleId.isNotEmpty)
          ? '/customer/vehicles/booking/auto-fill?vehicleId=$vehicleId'
          : '/customer/vehicles/booking/auto-fill';
      final response = await _apiClient.get(path);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          final inner = decoded['data'] is Map<String, dynamic>
              ? decoded['data'] as Map<String, dynamic>
              : decoded;
          final vehicleJson = inner['vehicle'] is Map<String, dynamic>
              ? inner['vehicle'] as Map<String, dynamic>
              : inner;
          final dto = CustomerVehicleDto.fromJson(vehicleJson);
          if (dto.id.isNotEmpty) return dto;
        }
      }
    } catch (_) {}
    return null;
  }

  // ===========================================================================
  // 3. Saved Payment Cards (/customer/cards)
  // ===========================================================================

  Future<List<CustomerCardDto>> getCards() async {
    final response = await _apiClient.get('/customer/cards');
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return _extractList(response.body)
          .whereType<Map<String, dynamic>>()
          .map(CustomerCardDto.fromJson)
          .toList();
    }
    throw CustomerGarageException(
      _extractError(response.body, 'Failed to load cards (${response.statusCode}).'),
      statusCode: response.statusCode,
    );
  }

  Future<CustomerCardDto> addCard({
    required String cardholderName,
    required String cardBrand,
    required String cardLast4,
    required int expiryMonth,
    required int expiryYear,
    String? gatewayToken,
    bool isDefault = false,
  }) async {
    final response = await _apiClient.post(
      '/customer/cards',
      body: {
        'cardholderName': cardholderName.trim(),
        'cardBrand': cardBrand.trim().toUpperCase(),
        'cardLast4': cardLast4.trim(),
        'expiryMonth': expiryMonth,
        'expiryYear': expiryYear,
        if (gatewayToken != null && gatewayToken.trim().isNotEmpty)
          'gatewayToken': gatewayToken.trim(),
        'isDefault': isDefault,
      },
    );
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return CustomerCardDto.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }
    throw CustomerGarageException(
      _extractError(response.body, 'Failed to save card (${response.statusCode}).'),
      statusCode: response.statusCode,
    );
  }

  Future<CustomerCardDto> setDefaultCard(String cardId) async {
    final response = await _apiClient.patch('/customer/cards/$cardId/default');
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return CustomerCardDto.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }
    throw CustomerGarageException(
      _extractError(response.body, 'Failed to set default card (${response.statusCode}).'),
      statusCode: response.statusCode,
    );
  }

  Future<void> deleteCard(String cardId) async {
    final response = await _apiClient.delete('/customer/cards/$cardId');
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw CustomerGarageException(
        _extractError(response.body, 'Failed to remove card (${response.statusCode}).'),
        statusCode: response.statusCode,
      );
    }
  }
}
