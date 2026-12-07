import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/fastag_dto.dart';
import '../data/models/rc_details_dto.dart';
import '../data/models/vehicle_challan_dto.dart';
import '../data/repositories/vehicle_repository_impl.dart';
import '../domain/repositories/i_vehicle_repository.dart';

final vehicleRepositoryProvider = Provider<IVehicleRepository>((ref) {
  return VehicleRepositoryImpl();
});

String providerNameFromBank(String bankName) {
  final b = bankName.toLowerCase();
  if (b.contains('idfc')) return 'idfc_first_bank';
  if (b.contains('hdfc')) return 'hdfc_bank';
  if (b.contains('icici')) return 'icici_bank';
  if (b.contains('axis')) return 'axis_bank';
  if (b.contains('sbi')) return 'sbi';
  if (b.contains('kotak')) return 'kotak_mahindra_bank';
  if (b.contains('pnb')) return 'pnb';
  return 'idfc_first_bank';
}

class VehicleState {
  final bool isLoading;
  final bool isRcLoading;
  final String? error;
  final List<ChallanDto> challans;
  final List<Map<String, dynamic>> blacklist;
  final List<ChallanAdvancedDto> advancedChallans;
  final FastagV2ResponseDto? fastag;
  final FastagBalanceResponseDto? fastagBalance;
  final RcDetailsDto? rcDetails;

  VehicleState({
    this.isLoading = false,
    this.isRcLoading = false,
    this.error,
    this.challans = const [],
    this.blacklist = const [],
    this.advancedChallans = const [],
    this.fastag,
    this.fastagBalance,
    this.rcDetails,
  });

  bool get hasChallans => challans.isNotEmpty || advancedChallans.isNotEmpty;

  VehicleState copyWith({
    bool? isLoading,
    bool? isRcLoading,
    String? error,
    bool clearError = false,
    List<ChallanDto>? challans,
    List<Map<String, dynamic>>? blacklist,
    List<ChallanAdvancedDto>? advancedChallans,
    FastagV2ResponseDto? fastag,
    FastagBalanceResponseDto? fastagBalance,
    RcDetailsDto? rcDetails,
    bool clearRcDetails = false,
    bool clearChallans = false,
    bool clearAdvanced = false,
  }) {
    return VehicleState(
      isLoading: isLoading ?? this.isLoading,
      isRcLoading: isRcLoading ?? this.isRcLoading,
      error: clearError ? null : (error ?? this.error),
      challans: clearChallans ? const [] : (challans ?? this.challans),
      blacklist: blacklist ?? this.blacklist,
      advancedChallans:
          clearAdvanced ? const [] : (advancedChallans ?? this.advancedChallans),
      fastag: fastag ?? this.fastag,
      fastagBalance: fastagBalance ?? this.fastagBalance,
      rcDetails: clearRcDetails ? null : (rcDetails ?? this.rcDetails),
    );
  }
}

class VehicleNotifier extends Notifier<VehicleState> {
  late final IVehicleRepository _repo;

  @override
  VehicleState build() {
    _repo = ref.read(vehicleRepositoryProvider);
    return VehicleState();
  }

  /// Drops all fetched data (rc details, challans, fastag) so the next
  /// fetch starts from a blank slate instead of showing stale data.
  void reset() => state = VehicleState();

  String _msg(Object e) =>
      e.toString().replaceFirst('Exception: ', '');

  Future<bool> fetchRcDetails(String vehicleNumber) async {
    state = state.copyWith(isRcLoading: true, clearRcDetails: true);
    try {
      final data = await _repo.fetchRcDetails(vehicleNumber);
      state = state.copyWith(rcDetails: data, isRcLoading: false);
      return true;
    } catch (_) {
      state = state.copyWith(isRcLoading: false);
      return false;
    }
  }

  Future<bool> fetchChallans({
    required String rcNumber,
    String chassisNumber = '',
    String engineNumber = '',
  }) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearChallans: true,
      clearAdvanced: true,
    );
    try {
      final data = await _repo.fetchChallans(
        rcNumber: rcNumber,
        chassisNumber: chassisNumber,
        engineNumber: engineNumber,
      );
      state = state.copyWith(
        challans: data.challans,
        blacklist: data.blacklist,
        advancedChallans: const [],
        isLoading: false,
      );
      return true;
    } catch (e) {
      try {
        return await fetchChallansAdvanced(rcNumber);
      } catch (_) {}
      state = state.copyWith(isLoading: false, error: _msg(e));
      return false;
    }
  }

  Future<bool> fetchChallansAdvanced(String rcNumber) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearChallans: true,
      clearAdvanced: true,
    );
    try {
      final data = await _repo.fetchChallansAdvanced(rcNumber);
      state = state.copyWith(
        advancedChallans: data.challans,
        challans: const [],
        isLoading: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _msg(e));
      return false;
    }
  }

  Future<bool> fetchFastag(String rcNumber) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final tag = await _repo.verifyFastagV2(rcNumber);
      FastagBalanceResponseDto? balance;
      try {
        balance = await _repo.fetchFastagBalance(
          rcNumber: rcNumber,
          providerName: providerNameFromBank(tag.bankName),
        );
      } catch (_) {}
      state = state.copyWith(fastag: tag, fastagBalance: balance, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _msg(e));
      return false;
    }
  }

  /// Validates a vehicle number against FASTag records (used on vehicle save).
  Future<FastagResponseDto?> verifyFastag(String rcNumber) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final data = await _repo.verifyFastag(rcNumber);
      state = state.copyWith(isLoading: false);
      return data;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _msg(e));
      return null;
    }
  }
}

final vehicleProvider = NotifierProvider<VehicleNotifier, VehicleState>(() {
  return VehicleNotifier();
});
