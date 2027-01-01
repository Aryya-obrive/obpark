import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../data/services/active_driver_trip_store.dart';
import '../domain/repositories/i_auth_repository.dart';
import '../services/notification_service.dart';
import '../services/store_location_mismatch_service.dart';
import 'cart_provider.dart';
import 'notification_provider.dart';
import 'user_provider.dart';
import 'wishlist_provider.dart';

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
  IAuthRepository get _authRepository => ref.read(authRepositoryProvider);

  @override
  AuthState build() {
    _checkLoginStatus();
    return AuthState();
  }

  Future<void> _checkLoginStatus() async {
    final status = await _authRepository.isLoggedIn();
    state = state.copyWith(isLoggedIn: status);
  }

  Future<bool> sendWhatsAppOtp(String phoneNumber) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final success = await _authRepository.sendWhatsAppOtp(phoneNumber);
      state = state.copyWith(isLoading: false);
      return success;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      rethrow;
    }
  }

  Future<bool> verifyWhatsAppOtp(String phoneNumber, String otp) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final success = await _authRepository.verifyWhatsAppOtp(phoneNumber, otp);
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

  Future<bool> loginWithFirebaseToken(String firebaseIdToken) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final success = await _authRepository.loginWithFirebaseToken(firebaseIdToken);
      state = state.copyWith(isLoggedIn: success, isLoading: false);
      if (success) {
        StoreLocationMismatchService.resetSession();
        ref.invalidate(userProvider);
        ref.invalidate(cartProvider);
        ref.invalidate(wishlistProvider);
        ref.invalidate(notificationProvider);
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
    ActiveDriverTripStore.instance.clear();
    StoreLocationMismatchService.resetSession();
    ref.read(userProvider.notifier).clearOnLogout();
    ref.read(cartProvider.notifier).resetOnLogout();
    ref.read(wishlistProvider.notifier).clear();
    ref.read(notificationProvider.notifier).resetOnLogout();
    try {
      if (Firebase.apps.isNotEmpty) {
        await FirebaseAuth.instance.signOut();
      }
    } catch (_) {}
    state = AuthState(isLoggedIn: false, isLoading: false);
    return success;
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(() {
  return AuthNotifier();
});
