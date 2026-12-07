import '../../data/models/fastag_dto.dart';
import '../../data/models/rc_details_dto.dart';
import '../../data/models/vehicle_challan_dto.dart';

abstract class IVehicleRepository {
  Future<RcDetailsDto> fetchRcDetails(String vehicleNumber, {bool enrich = false});
  Future<RcChallanResponseDto> fetchChallans({
    required String rcNumber,
    String chassisNumber = '',
    String engineNumber = '',
    List<String> statePortal = const ['DL', 'TS', 'KA', 'GJ'],
  });

  Future<RcChallanAdvancedResponseDto> fetchChallansAdvanced(String rcNumber);

  Future<FastagResponseDto> verifyFastag(String rcNumber);

  Future<FastagV2ResponseDto> verifyFastagV2(String rcNumber);

  Future<FastagBalanceResponseDto> fetchFastagBalance({
    required String rcNumber,
    required String providerName,
  });
}
