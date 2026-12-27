import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/auth_tokens_dto.dart';
import 'api_client.dart';

class AuthRemoteService {
  final ApiClient _apiClient;

  AuthRemoteService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<AuthTokensDto> loginWithFirebaseToken(String firebaseIdToken) async {
    Object? lastError;

    // Retry once on transient cold-start / network errors so a user's very
    // first login on a fresh install doesn't fail silently.
    for (int attempt = 0; attempt < 2; attempt++) {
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
        }

        lastError =
            'Server login failed (${response.statusCode}). Please try again.';
        debugPrint(
          '[AUTH] Backend /auth/login attempt ${attempt + 1} returned ${response.statusCode}: ${response.body}',
        );
        if (response.statusCode < 500 && response.statusCode != 429) {
          break;
        }
      } catch (e) {
        lastError = e;
        debugPrint(
          '[AUTH] Backend /auth/login attempt ${attempt + 1} exception: $e',
        );
      }

      if (attempt == 0) {
        await Future<void>.delayed(const Duration(milliseconds: 800));
      }
    }

    // Never save a raw Firebase ID token as a backend JWT — doing so causes
    // every booking API call to fail with 401 until the user restarts/re-logs in.
    throw Exception(lastError?.toString() ?? 'Unable to sign in right now. Please try again.');
  }

  Future<bool> logout() async {
    try {
      await _apiClient.post('/auth/logout', authenticated: true);
    } catch (_) {}
    await _apiClient.clearSession();
    return true;
  }
}
