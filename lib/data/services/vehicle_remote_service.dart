import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/fastag_dto.dart';
import '../models/rc_details_dto.dart';
import '../models/vehicle_challan_dto.dart';
import 'api_client.dart';

class VehicleRemoteService {
  final ApiClient _apiClient;

  VehicleRemoteService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  String _normalizePlate(String raw) =>
      raw.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();

  Future<RcChallanResponseDto> fetchChallans({
    required String rcNumber,
    String chassisNumber = '',
    String engineNumber = '',
    List<String> statePortal = const ['DL', 'TS', 'KA', 'GJ'],
  }) async {
    final response = await _apiClient.post(
      '/vehicle/rc/challan',
      authenticated: true,
      body: {
        'rcNumber': _normalizePlate(rcNumber),
        'chassisNumber': chassisNumber.trim(),
        'engineNumber': engineNumber.trim(),
        'stateOnly': false,
        'statePortal': statePortal,
      },
    );
    final data = _decode(response, '/vehicle/rc/challan');
    return RcChallanResponseDto.fromJson(data);
  }

  Future<RcChallanAdvancedResponseDto> fetchChallansAdvanced(String rcNumber) async {
    final response = await _apiClient.post(
      '/vehicle/rc/challan-advanced',
      authenticated: true,
      body: {'rcNumber': _normalizePlate(rcNumber)},
    );
    final data = _decode(response, '/vehicle/rc/challan-advanced');
    return RcChallanAdvancedResponseDto.fromJson(data);
  }

  Future<RcDetailsDto> fetchRcDetails(String vehicleNumber, {bool enrich = false}) async {
    final response = await _apiClient.post(
      '/vehicle/rc/v2',
      authenticated: true,
      body: {'vehicleNumber': _normalizePlate(vehicleNumber), 'enrich': enrich},
    );
    final data = _decode(response, '/vehicle/rc/v2');
    return RcDetailsDto.fromJson(data);
  }

  Future<FastagResponseDto> verifyFastag(String rcNumber) async {
    final response = await _apiClient.post(
      '/vehicle/fastag/verify',
      authenticated: true,
      body: {'rcNumber': _normalizePlate(rcNumber)},
    );
    final data = _decode(response, '/vehicle/fastag/verify');
    return FastagResponseDto.fromJson(data);
  }

  Future<FastagV2ResponseDto> verifyFastagV2(String rcNumber) async {
    final response = await _apiClient.post(
      '/vehicle/fastag/verify-v2',
      authenticated: true,
      body: {'rcNumber': _normalizePlate(rcNumber)},
    );
    final data = _decode(response, '/vehicle/fastag/verify-v2');
    return FastagV2ResponseDto.fromJson(data);
  }

  Future<FastagBalanceResponseDto> fetchFastagBalance({
    required String rcNumber,
    required String providerName,
  }) async {
    final response = await _apiClient.post(
      '/vehicle/fastag/balance',
      authenticated: true,
      body: {'rcNumber': _normalizePlate(rcNumber), 'providerName': providerName.trim()},
    );
    final data = _decode(response, '/vehicle/fastag/balance');
    return FastagBalanceResponseDto.fromJson(data);
  }

  Map<String, dynamic> _decode(http.Response response, String endpoint) {
    if (response.statusCode == 200 || response.statusCode == 201) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final data = body['data'];
      return data is Map<String, dynamic> ? data : body;
    }
    if (response.statusCode == 503) {
      throw Exception('Surepass service unavailable. Please try again later.');
    }
    String message = '$endpoint failed (${response.statusCode})';
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic> && decoded['message'] != null) {
        final m = decoded['message'];
        message = m is List ? m.join(', ') : m.toString();
      }
    } catch (_) {}
    throw Exception(message);
  }
}
