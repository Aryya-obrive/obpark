abstract class IAuthRepository {
  Future<bool> loginWithFirebaseToken(String firebaseIdToken);
  Future<bool> refreshToken();
  Future<bool> logout();
  Future<bool> isLoggedIn();
  Future<String?> getAccessToken();
}
