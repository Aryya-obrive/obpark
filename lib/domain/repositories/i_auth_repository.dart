abstract class IAuthRepository {
  Future<bool> sendWhatsAppOtp(String phoneNumber);
  Future<bool> verifyWhatsAppOtp(String phoneNumber, String otp);
  Future<bool> loginWithFirebaseToken(String firebaseIdToken);
  Future<bool> refreshToken();
  Future<bool> logout();
  Future<bool> isLoggedIn();
  Future<String?> getAccessToken();
}
