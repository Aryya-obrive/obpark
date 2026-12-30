import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  static const String baseUrl = String.fromEnvironment(
    'OBPARK_API_BASE_URL',
    defaultValue: 'https://api.obpark.in',
  );
  static const Duration _requestTimeout = Duration(seconds: 60);
  static const Duration _uploadTimeout = Duration(seconds: 60);
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  final http.Client _client;
  static Future<bool>? _refreshInFlight;

  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  Future<String?> getAccessToken() async {
    return _readToken('accessToken');
  }

  Future<String?> getRefreshToken() async {
    return _readToken('refreshToken');
  }

  Future<void> saveTokens({required String accessToken, String? refreshToken, String? userId}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await _secureStorage.write(key: 'accessToken', value: accessToken);
    if (refreshToken != null) {
      await _secureStorage.write(key: 'refreshToken', value: refreshToken);
    }
    if (userId != null) await prefs.setString('userId', userId);
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in const [
      'isLoggedIn',
      'userId',
      'cached_profile',
      'cached_profile_photo_path',
      'obpark_active_driver_trip_v1',
      'obpark_notifications_history_v1',
      'saved_store_location',
      'saved_store_addresses_list',
      'obpark_store_wishlist',
    ]) {
      await prefs.remove(key);
    }
    await Future.wait([
      _secureStorage.delete(key: 'accessToken'),
      _secureStorage.delete(key: 'refreshToken'),
    ]);
  }

  Future<http.Response> get(String path, {bool authenticated = true}) async {
    final headers = await _buildHeaders(authenticated: authenticated);
    final response = await _client
        .get(Uri.parse('$baseUrl$path'), headers: headers)
        .timeout(_requestTimeout);
    
    if (authenticated && response.statusCode == 401) {
      final refreshed = await refreshAccessToken();
      if (refreshed) {
        final retryHeaders = await _buildHeaders(authenticated: authenticated);
        return _client
            .get(Uri.parse('$baseUrl$path'), headers: retryHeaders)
            .timeout(_requestTimeout);
      }
    }
    return response;
  }

  Future<http.Response> post(String path, {Object? body, bool authenticated = true}) async {
    final headers = await _buildHeaders(authenticated: authenticated);
    final response = await _client
        .post(
          Uri.parse('$baseUrl$path'),
          headers: headers,
          body: body is Map ? jsonEncode(body) : body,
        )
        .timeout(_requestTimeout);

    if (authenticated && response.statusCode == 401) {
      final refreshed = await refreshAccessToken();
      if (refreshed) {
        final retryHeaders = await _buildHeaders(authenticated: authenticated);
        return _client
            .post(
              Uri.parse('$baseUrl$path'),
              headers: retryHeaders,
              body: body is Map ? jsonEncode(body) : body,
            )
            .timeout(_requestTimeout);
      }
    }
    return response;
  }

  Future<http.Response> patch(String path, {Object? body, bool authenticated = true}) async {
    final headers = await _buildHeaders(authenticated: authenticated);
    final response = await _client
        .patch(
          Uri.parse('$baseUrl$path'),
          headers: headers,
          body: body is Map ? jsonEncode(body) : body,
        )
        .timeout(_requestTimeout);

    if (authenticated && response.statusCode == 401) {
      final refreshed = await refreshAccessToken();
      if (refreshed) {
        final retryHeaders = await _buildHeaders(authenticated: authenticated);
        return _client
            .patch(
              Uri.parse('$baseUrl$path'),
              headers: retryHeaders,
              body: body is Map ? jsonEncode(body) : body,
            )
            .timeout(_requestTimeout);
      }
    }
    return response;
  }

  Future<http.Response> delete(String path, {bool authenticated = true}) async {
    final headers = await _buildHeaders(authenticated: authenticated);
    final response = await _client
        .delete(Uri.parse('$baseUrl$path'), headers: headers)
        .timeout(_requestTimeout);
    
    if (authenticated && response.statusCode == 401) {
      final refreshed = await refreshAccessToken();
      if (refreshed) {
        final retryHeaders = await _buildHeaders(authenticated: authenticated);
        return _client
            .delete(Uri.parse('$baseUrl$path'), headers: retryHeaders)
            .timeout(_requestTimeout);
      }
    }
    return response;
  }

  Future<http.Response> multipartPatch(
    String path, {
    required String filePath,
    required String fileField,
    bool authenticated = true,
    MediaType? mediaType,
  }) {
    return _multipartRequest(
      'PATCH',
      path,
      filePath: filePath,
      fileField: fileField,
      authenticated: authenticated,
      mediaType: mediaType,
    );
  }

  Future<http.Response> multipartPost(
    String path, {
    required String filePath,
    required String fileField,
    bool authenticated = true,
    MediaType? mediaType,
  }) {
    return _multipartRequest(
      'POST',
      path,
      filePath: filePath,
      fileField: fileField,
      authenticated: authenticated,
      mediaType: mediaType,
    );
  }

  Future<http.Response> _multipartRequest(
    String method,
    String path, {
    required String filePath,
    required String fileField,
    bool authenticated = true,
    MediaType? mediaType,
  }) async {
    final uri = Uri.parse('$baseUrl$path');

    Future<http.Response> sendMultipart() async {
      final file = File(filePath);
      final bytes = await file.readAsBytes();
      final fileName = file.uri.pathSegments.last;

      final request = http.MultipartRequest(method, uri);
      if (authenticated) {
        final token = await getAccessToken();
        if (token != null) {
          request.headers['Authorization'] = 'Bearer $token';
        }
      }
      request.headers['accept'] = '*/*';
      request.files.add(http.MultipartFile.fromBytes(
        fileField,
        bytes,
        filename: fileName,
        contentType: mediaType ?? MediaType('image', 'jpeg'),
      ));
      final streamed = await _client.send(request).timeout(_uploadTimeout);
      return http.Response.fromStream(streamed);
    }

    var response = await sendMultipart();

    if (authenticated && response.statusCode == 401) {
      final refreshed = await refreshAccessToken();
      if (refreshed) return sendMultipart();
    }
    return response;
  }

  Future<Map<String, String>> _buildHeaders({required bool authenticated}) async {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (authenticated) {
      final token = await getAccessToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  Future<bool> refreshAccessToken() async {
    final inFlight = _refreshInFlight;
    if (inFlight != null) return inFlight;

    final refresh = _refreshAccessToken();
    _refreshInFlight = refresh;
    return refresh.whenComplete(() {
      if (identical(_refreshInFlight, refresh)) {
        _refreshInFlight = null;
      }
    });
  }

  Future<bool> _refreshAccessToken() async {
    final refreshToken = await getRefreshToken();
    if (refreshToken == null) return false;

    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl/auth/refresh'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'refreshToken': refreshToken}),
          )
          .timeout(_requestTimeout);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final newAccessToken = data['accessToken'] ?? data['access-token'];
        final newRefreshToken = data['refreshToken'] ?? data['refresh-token'];

        if (newAccessToken != null) {
          await saveTokens(
            accessToken: newAccessToken.toString(),
            refreshToken: newRefreshToken?.toString() ?? refreshToken,
          );
          return true;
        }
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        await clearSession();
      }
    } catch (_) {}
    return false;
  }

  /// Reads tokens from secure storage and migrates tokens written by older
  /// releases that used SharedPreferences.
  Future<String?> _readToken(String key) async {
    final secureToken = await _secureStorage.read(key: key);
    if (secureToken != null && secureToken.isNotEmpty) return secureToken;

    final prefs = await SharedPreferences.getInstance();
    final legacyToken = prefs.getString(key);
    if (legacyToken != null && legacyToken.isNotEmpty) {
      await _secureStorage.write(key: key, value: legacyToken);
      await prefs.remove(key);
    }
    return legacyToken;
  }
}
