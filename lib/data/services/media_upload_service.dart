import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http_parser/http_parser.dart';
import 'api_client.dart';

class MediaUploadException implements Exception {
  final String message;
  const MediaUploadException(this.message);

  @override
  String toString() => message;
}

class MediaUploadService {
  static const int _maxBytes = 15 * 1024 * 1024; // 15 MB per Phase 6 spec
  final ApiClient _apiClient;

  MediaUploadService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  MediaType _inferMediaType(String filePath) {
    final lower = filePath.toLowerCase();
    if (lower.endsWith('.png')) return MediaType('image', 'png');
    if (lower.endsWith('.webp')) return MediaType('image', 'webp');
    if (lower.endsWith('.gif')) return MediaType('image', 'gif');
    if (lower.endsWith('.svg')) return MediaType('image', 'svg+xml');
    return MediaType('image', 'jpeg');
  }

  /// Parses `POST /media/upload?folder=general` response into a full `publicUrl`.
  @visibleForTesting
  static String? extractPublicUrl(
    String responseBody, {
    String baseUrl = ApiClient.baseUrl,
  }) {
    final decoded = jsonDecode(responseBody);
    if (decoded is! Map<String, dynamic>) return null;
    final data = decoded['data'] is Map<String, dynamic>
        ? decoded['data'] as Map<String, dynamic>
        : decoded;
    final publicUrl = data['publicUrl']?.toString().trim();
    if (publicUrl != null && publicUrl.isNotEmpty) return publicUrl;

    final relUrl = (data['url'] ?? data['path'])?.toString().trim();
    if (relUrl == null || relUrl.isEmpty) return null;
    if (relUrl.startsWith('http://') || relUrl.startsWith('https://')) {
      return relUrl;
    }
    final cleanBase = baseUrl.replaceFirst(RegExp(r'/+$'), '');
    final normalizedPath = relUrl.startsWith('/') ? relUrl : '/uploads/$relUrl';
    return '$cleanBase$normalizedPath';
  }

  /// Uploads an image (`JPG`, `PNG`, `WebP`, `GIF`, `SVG`, <= 15 MB) to
  /// `POST /media/upload?folder=general` and returns its `publicUrl`.
  Future<String> uploadGeneralMedia(File file) async {
    if (!file.existsSync()) {
      throw const MediaUploadException('Selected image file was not found.');
    }
    final length = await file.length();
    if (length > _maxBytes) {
      throw const MediaUploadException('Image exceeds the 15 MB upload limit.');
    }

    final response = await _apiClient.multipartPost(
      '/media/upload?folder=general',
      filePath: file.path,
      fileField: 'file',
      authenticated: true,
      mediaType: _inferMediaType(file.path),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final url = extractPublicUrl(response.body);
      if (url != null && url.isNotEmpty) return url;
      throw const MediaUploadException('Upload succeeded but server did not return a URL.');
    }

    String err = 'Failed to upload image (${response.statusCode}).';
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic> && decoded['message'] != null) {
        final msg = decoded['message'];
        err = msg is List ? msg.join(', ') : msg.toString();
      }
    } catch (_) {}
    throw MediaUploadException(err);
  }
}
