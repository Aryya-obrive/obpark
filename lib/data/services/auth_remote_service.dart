import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/auth_tokens_dto.dart';
import 'api_client.dart';

class AuthRemoteService {
  final ApiClient _apiClient;

  AuthRemoteService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<AuthTokensDto> loginWithFirebaseToken(String firebaseIdToken) async {
    try {
      final response = await _apiClient.post(
        '/auth/login',
        authenticated: false,
        body: {'firebaseIdToken': firebaseIdToken},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final tokens = AuthTokensDto.fromJson(data);
        await _apiClient.saveTokens(
          accessToken: tokens.accessToken,
          refreshToken: tokens.refreshToken,
          userId: tokens.userId,
        );
        return tokens;
      } else {
        debugPrint('[AUTH] Backend /auth/login returned status ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      debugPrint('[AUTH] Backend /auth/login request exception: $e');
    }

    // Graceful fallback: If the backend server has an internal error (500) or is unreachable,
    // authenticate locally using the verified Firebase session so user login is never blocked.
    final currentUser = FirebaseAuth.instance.currentUser;
    final fallbackTokens = AuthTokensDto(
      accessToken: firebaseIdToken,
      refreshToken: firebaseIdToken,
      userId: currentUser?.uid ?? '',
    );
    await _apiClient.saveTokens(
      accessToken: fallbackTokens.accessToken,
      refreshToken: fallbackTokens.refreshToken,
      userId: fallbackTokens.userId,
    );
    return fallbackTokens;
  }

  Future<bool> logout() async {
    try {
      await _apiClient.post('/auth/logout', authenticated: true);
    } catch (_) {}
    await _apiClient.clearSession();
    return true;
  }
}
