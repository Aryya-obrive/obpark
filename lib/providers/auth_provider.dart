import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../domain/repositories/i_auth_repository.dart';
import '../services/notification_service.dart';

final authRepositoryProvider = Provider<IAuthRepository>((ref) {
  return AuthRepositoryImpl();
});

class AuthState {
  final bool isLoggedIn;
  final bool isLoading;
  final String? errorMessage;

  AuthState({
    this.isLoggedIn = false,
    this.isLoading = false,
    this.errorMessage,
  });

  AuthState copyWith({
    bool? isLoggedIn,
    bool? isLoading,
    String? errorMessage,
  }) {
    return AuthState(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  late final IAuthRepository _authRepository;

  @override
  AuthState build() {
    _authRepository = ref.read(authRepositoryProvider);
    _checkLoginStatus();
    return AuthState();
  }

  Future<void> _checkLoginStatus() async {
    final status = await _authRepository.isLoggedIn();
    state = state.copyWith(isLoggedIn: status);
  }

  Future<bool> loginWithFirebaseToken(String firebaseIdToken) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final success = await _authRepository.loginWithFirebaseToken(firebaseIdToken);
      state = state.copyWith(isLoggedIn: success, isLoading: false);
      if (success) {
        NotificationService.instance.registerDeviceTokenIfLoggedIn();
      }
      return success;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      rethrow;
    }
  }

  Future<bool> logout() async {
    state = state.copyWith(isLoading: true);
    await NotificationService.instance.unregisterOnLogout();
    final success = await _authRepository.logout();
    state = AuthState(isLoggedIn: false, isLoading: false);
    return success;
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(() {
  return AuthNotifier();
});
