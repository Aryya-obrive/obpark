import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/user_dto.dart';
import 'api_client.dart';

class UserRemoteService {
  final ApiClient _apiClient;

  UserRemoteService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<UserDto?> fetchUserProfile() async {
    final response = await _apiClient.get('/profile', authenticated: true);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return UserDto.fromJson(data);
    }
    return null;
  }

  Future<String?> _mutateProfile(
    String method,
    String path, {
    required Map<String, dynamic> body,
    required String fallbackError,
  }) async {
    try {
      final response = method == 'POST'
          ? await _apiClient.post(path, authenticated: true, body: body)
          : await _apiClient.patch(path, authenticated: true, body: body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return null;
      }
      return _extractErrorMessage(
        response.body,
        '$fallbackError (${response.statusCode}).',
      );
    } catch (e) {
      return 'Network error: $e';
    }
  }

  /// Returns null on success, or an error message from the backend on failure.
  Future<String?> updateUserProfile({
    String? firstName,
    String? lastName,
    String? email,
    String? address,
    String? city,
    String? dob,
    String? gender,
  }) async {
    final body = <String, dynamic>{};
    if (firstName != null) body['firstName'] = firstName;
    if (lastName != null) body['lastName'] = lastName;
    if (email != null) body['email'] = email;
    if (address != null) body['address'] = address;
    if (city != null) body['city'] = city;
    if (dob != null) body['dob'] = dob;
    if (gender != null) body['gender'] = gender;

    return _mutateProfile(
      'PATCH',
      '/profile',
      body: body,
      fallbackError: 'Failed to update profile',
    );
  }

  /// Requests an OTP via WhatsApp to update personal phone (`POST /profile/phone/send-otp`).
  Future<String?> sendPhoneOtp({
    required String newPhoneNumber,
    String channel = 'WHATSAPP',
  }) {
    return _mutateProfile(
      'POST',
      '/profile/phone/send-otp',
      body: {
        'newPhoneNumber': newPhoneNumber.trim(),
        'channel': channel.toUpperCase(),
      },
      fallbackError: 'Failed to send phone OTP',
    );
  }

  /// Verifies WhatsApp OTP or Firebase ID token & updates phone (`PATCH /profile/phone`).
  Future<String?> verifyAndUpdatePhone({
    required String newPhoneNumber,
    required String channel,
    String? otp,
    String? firebaseIdToken,
  }) {
    final upperChannel = channel.toUpperCase();
    return _mutateProfile(
      'PATCH',
      '/profile/phone',
      body: {
        'newPhoneNumber': newPhoneNumber.trim(),
        'channel': upperChannel,
        if (otp != null && otp.trim().isNotEmpty) 'otp': otp.trim(),
        if (firebaseIdToken != null && firebaseIdToken.trim().isNotEmpty)
          'firebaseIdToken': firebaseIdToken.trim(),
      },
      fallbackError: 'Failed to verify and update phone number',
    );
  }

  /// Requests a Brevo email OTP to update personal email (`POST /profile/email/send-otp`).
  Future<String?> sendEmailOtp({required String newEmail}) {
    return _mutateProfile(
      'POST',
      '/profile/email/send-otp',
      body: {'newEmail': newEmail.trim()},
      fallbackError: 'Failed to send email OTP',
    );
  }

  /// Verifies Brevo email OTP & updates personal email (`PATCH /profile/email`).
  Future<String?> verifyAndUpdateEmail({
    required String newEmail,
    required String otp,
  }) {
    return _mutateProfile(
      'PATCH',
      '/profile/email',
      body: {
        'newEmail': newEmail.trim(),
        'otp': otp.trim(),
      },
      fallbackError: 'Failed to verify and update email',
    );
  }

  String _extractErrorMessage(String body, String fallback) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic> && decoded['message'] != null) {
        final msg = decoded['message'];
        if (msg is List) return msg.join(', ');
        return msg.toString();
      }
    } catch (_) {}
    return fallback;
  }

  /// Returns null on success, or error message on failure.
  Future<String?> uploadProfilePhoto(File photo) async {
    try {
      if (!photo.existsSync()) return 'File not found: ${photo.path}';

      final response = await _apiClient.multipartPatch(
        '/profile/photo',
        filePath: photo.path,
        fileField: 'photo',
        authenticated: true,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return null; // success
      }
      return 'Server error ${response.statusCode}: ${response.body}';
    } catch (e) {
      return 'Exception: $e';
    }
  }

  Future<bool> deleteProfilePhoto() async {
    final response = await _apiClient.delete('/profile/photo', authenticated: true);
    return response.statusCode == 200 || response.statusCode == 201;
  }

  /// Returns the profile photo (URL or raw bytes), or null if absent/error.
  Future<ProfilePhoto?> fetchProfilePhoto() async {
    final response = await _apiClient.get('/profile/photo', authenticated: true);
    if (response.statusCode != 200) return null;
    final contentType = response.headers['content-type'] ?? '';
    if (contentType.startsWith('image/') || contentType.contains('octet-stream')) {
      return ProfilePhoto(bytes: response.bodyBytes);
    }
    final photo = parseProfilePhoto(response.body);
    if (photo == null) return null;
    // Photos served by the app backend need auth — NetworkImage can't send it,
    // so fetch the bytes through the authenticated client instead.
    final url = photo.url;
    if (url != null && url.startsWith(ApiClient.baseUrl)) {
      final imgResponse = await _apiClient.get(
        url.substring(ApiClient.baseUrl.length),
        authenticated: true,
      );
      if (imgResponse.statusCode == 200) {
        return ProfilePhoto(bytes: imgResponse.bodyBytes);
      }
    }
    return photo;
  }
}

class ProfilePhoto {
  final String? url;
  final Uint8List? bytes;

  const ProfilePhoto({this.url, this.bytes});
}

/// Parses a GET /profile/photo response into a displayable URL or image bytes.
/// Handles: plain URL body, flat/nested JSON, data-URIs, raw base64, relative paths.
@visibleForTesting
ProfilePhoto? parseProfilePhoto(String body, {String baseUrl = ApiClient.baseUrl}) {
  final trimmed = body.trim();
  if (trimmed.isEmpty) return null;
  final Object? data;
  try {
    data = jsonDecode(trimmed);
  } catch (_) {
    return _photoFromString(trimmed, baseUrl);
  }
  if (data is String) return _photoFromString(data, baseUrl);
  if (data is Map) return _photoFromMap(data, baseUrl);
  return null;
}

ProfilePhoto? _photoFromMap(Map<dynamic, dynamic> data, String baseUrl) {
  for (final key in [
    'profileImageUrl', 'url', 'photoUrl', 'downloadUrl', 'secureUrl', 'fileUrl',
    'photo', 'profilePhoto', 'profileImage', 'avatar', 'image', 'data', 'path', 'base64',
  ]) {
    final v = data[key];
    if (v is String) {
      final photo = _photoFromString(v, baseUrl);
      if (photo != null) return photo;
    } else if (v is Map) {
      final photo = _photoFromMap(v, baseUrl);
      if (photo != null) return photo;
    }
  }
  return null;
}

ProfilePhoto? _photoFromString(String s, String baseUrl) {
  final t = s.trim();
  if (t.isEmpty) return null;
  if (t.startsWith('data:')) {
    final m = RegExp(r'^data:.*;base64,(.*)$', dotAll: true).firstMatch(t);
    if (m == null) return null;
    return ProfilePhoto(bytes: base64Decode(m.group(1)!));
  }
  if (_looksLikeBase64(t)) return ProfilePhoto(bytes: base64Decode(t));
  if (t.startsWith('http://') || t.startsWith('https://')) {
    return ProfilePhoto(url: t);
  }
  // Relative path — backend stores photos under /uploads (e.g. "profile/x.webp").
  final path = t.replaceFirst(RegExp(r'^/+'), '');
  final rel = path.startsWith('uploads/') ? path : 'uploads/$path';
  final normalizedBase = baseUrl.replaceFirst(RegExp(r'/+$'), '');
  return ProfilePhoto(url: '$normalizedBase/$rel');
}

bool _looksLikeBase64(String s) =>
    s.length > 100 && !s.contains(' ') && RegExp(r'^[A-Za-z0-9+/=]+$').hasMatch(s);
