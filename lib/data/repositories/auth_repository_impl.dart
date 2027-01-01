import '../../domain/repositories/i_auth_repository.dart';
import '../services/api_client.dart';
import '../services/auth_remote_service.dart';

class AuthRepositoryImpl implements IAuthRepository {
  final AuthRemoteService _remoteService;
  final ApiClient _apiClient;

  AuthRepositoryImpl({
    AuthRemoteService? remoteService,
    ApiClient? apiClient,
  })  : _remoteService = remoteService ?? AuthRemoteService(),
        _apiClient = apiClient ?? ApiClient();

  @override
  Future<bool> sendWhatsAppOtp(String phoneNumber) async {
    return await _remoteService.sendWhatsAppOtp(phoneNumber);
  }

  @override
  Future<bool> verifyWhatsAppOtp(String phoneNumber, String otp) async {
    final tokens = await _remoteService.verifyWhatsAppOtp(phoneNumber, otp);
    return tokens.accessToken.isNotEmpty;
  }

  @override
  Future<bool> loginWithFirebaseToken(String firebaseIdToken) async {
    final tokens = await _remoteService.loginWithFirebaseToken(firebaseIdToken);
    return tokens.accessToken.isNotEmpty;
  }

  @override
  Future<bool> refreshToken() async {
    return await _apiClient.refreshAccessToken();
  }

  @override
  Future<bool> logout() async {
    return await _remoteService.logout();
  }

  @override
  Future<bool> isLoggedIn() async {
    final accessToken = await _apiClient.getAccessToken();
    return accessToken?.isNotEmpty == true;
  }

  @override
  Future<String?> getAccessToken() async {
    return await _apiClient.getAccessToken();
  }
}
