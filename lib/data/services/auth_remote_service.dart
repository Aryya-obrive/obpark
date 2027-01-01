import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/auth_tokens_dto.dart';
import 'api_client.dart';

class AuthRemoteService {
  final ApiClient _apiClient;

  AuthRemoteService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  String _formatIndianE164(String phoneNumber) {
    final digits = phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) {
      throw Exception('Please enter a valid 10-digit mobile number.');
    }
    if (digits.startsWith('91') && digits.length == 12) {
      return '+$digits';
    }
    return '+91${digits.substring(digits.length - 10)}';
  }

  String _extractErrorMessage(String body, String fallback) {
    if (body.isEmpty) return fallback;
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final msg = decoded['message'];
        if (msg is List && msg.isNotEmpty) return msg.join(', ');
        if (msg is String && msg.trim().isNotEmpty) return msg.trim();
      }
    } catch (_) {}
    return fallback;
  }

  Future<bool> sendWhatsAppOtp(String phoneNumber) async {
    final e164Phone = _formatIndianE164(phoneNumber);
    final response = await _apiClient.post(
      '/auth/whatsapp/send-otp',
      authenticated: false,
      body: {
        'phoneNumber': e164Phone,
        'targetRole': 'CUSTOMER',
        'source': 'APP',
      },
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return true;
    }

    throw Exception(
      _extractErrorMessage(response.body, 'Unable to send WhatsApp OTP. Please try again.'),
    );
  }

  Future<AuthTokensDto> verifyWhatsAppOtp(String phoneNumber, String otp) async {
    final e164Phone = _formatIndianE164(phoneNumber);
    final cleanOtp = otp.replaceAll(RegExp(r'\D'), '');
    if (cleanOtp.length != 6) {
      throw Exception('Please enter the 6-digit verification code.');
    }

    final response = await _apiClient.post(
      '/auth/whatsapp/verify-otp',
      authenticated: false,
      body: {
        'phoneNumber': e164Phone,
        'otp': cleanOtp,
        'targetRole': 'CUSTOMER',
        'source': 'APP',
      },
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final tokens = AuthTokensDto.fromJson(data);
      if (tokens.accessToken.isEmpty) {
        throw Exception('Verification succeeded but session token was missing.');
      }
      await _apiClient.saveTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
        userId: tokens.userId,
      );
      return tokens;
    }

    throw Exception(
      _extractErrorMessage(response.body, 'Invalid verification code. Please try again.'),
    );
  }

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
