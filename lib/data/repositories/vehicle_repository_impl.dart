import '../../domain/repositories/i_vehicle_repository.dart';
import '../models/fastag_dto.dart';
import '../models/rc_details_dto.dart';
import '../models/vehicle_challan_dto.dart';
import '../services/vehicle_remote_service.dart';

class VehicleRepositoryImpl implements IVehicleRepository {
  final VehicleRemoteService _remoteService;

  VehicleRepositoryImpl({VehicleRemoteService? remoteService})
      : _remoteService = remoteService ?? VehicleRemoteService();

  @override
  Future<RcDetailsDto> fetchRcDetails(String vehicleNumber, {bool enrich = false}) {
    return _remoteService.fetchRcDetails(vehicleNumber, enrich: enrich);
  }

  @override
  Future<RcChallanResponseDto> fetchChallans({
    required String rcNumber,
    String chassisNumber = '',
    String engineNumber = '',
    List<String> statePortal = const ['DL', 'TS', 'KA', 'GJ'],
  }) {
    return _remoteService.fetchChallans(
      rcNumber: rcNumber,
      chassisNumber: chassisNumber,
      engineNumber: engineNumber,
      statePortal: statePortal,
    );
  }

  @override
  Future<RcChallanAdvancedResponseDto> fetchChallansAdvanced(String rcNumber) {
    return _remoteService.fetchChallansAdvanced(rcNumber);
  }

  @override
  Future<FastagResponseDto> verifyFastag(String rcNumber) {
    return _remoteService.verifyFastag(rcNumber);
  }

  @override
  Future<FastagV2ResponseDto> verifyFastagV2(String rcNumber) {
    return _remoteService.verifyFastagV2(rcNumber);
  }

  @override
  Future<FastagBalanceResponseDto> fetchFastagBalance({
    required String rcNumber,
    required String providerName,
  }) {
    return _remoteService.fetchFastagBalance(
      rcNumber: rcNumber,
      providerName: providerName,
    );
  }
}
