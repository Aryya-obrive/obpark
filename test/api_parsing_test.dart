import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:ob_park/data/models/user_dto.dart';
import 'package:ob_park/data/services/user_remote_service.dart';

void main() {
  test('UserDto parses combined name correctly', () {
    final json = {
      'id': '123',
      'name': 'Vivek Singh',
      'email': 'test@example.com'
    };

    final dto = UserDto.fromJson(json);
    expect(dto.firstName, 'Vivek');
    expect(dto.lastName, 'Singh');
    
    final entity = dto.toDomain();
    expect(entity.fullName, 'Vivek Singh');
  });

  test('UserDto parses firstName and lastName correctly', () {
    final json = {
      'id': '123',
      'firstName': 'John',
      'lastName': 'Doe',
    };

    final dto = UserDto.fromJson(json);
    expect(dto.firstName, 'John');
    expect(dto.lastName, 'Doe');
  });

  test('parseProfilePhoto handles all response shapes', () {
    // Plain URL body
    expect(parseProfilePhoto('https://cdn.example.com/a.jpg')?.url,
        'https://cdn.example.com/a.jpg');
    // Flat JSON
    expect(parseProfilePhoto('{"url": "https://cdn.example.com/a.jpg"}')?.url,
        'https://cdn.example.com/a.jpg');
    expect(parseProfilePhoto('{"photo": "https://cdn.example.com/a.jpg", "size": 123}')?.url,
        'https://cdn.example.com/a.jpg');
    // Nested JSON
    expect(
        parseProfilePhoto('{"photo": {"url": "https://cdn.example.com/a.jpg"}}')?.url,
        'https://cdn.example.com/a.jpg');
    // Real backend shape: {"profileImage": "profile/<uuid>.webp"}
    expect(
        parseProfilePhoto('{"profileImage": "profile/ba2097e2-fe8b-4279-b6b8-758144f70a8b.webp"}')?.url,
        'https://ob-park-backend.onrender.com/uploads/profile/ba2097e2-fe8b-4279-b6b8-758144f70a8b.webp');
    // Relative path -> prefixed with base URL
    expect(parseProfilePhoto('/uploads/a.jpg')?.url,
        'https://ob-park-backend.onrender.com/uploads/a.jpg');
    expect(parseProfilePhoto('profile/a.jpg')?.url,
        'https://ob-park-backend.onrender.com/uploads/profile/a.jpg');
    // Data URI -> bytes
    expect(parseProfilePhoto('data:image/png;base64,AAAA')?.bytes, isNotNull);
    // Raw base64 -> bytes
    expect(
        parseProfilePhoto(base64Encode(List<int>.filled(200, 1)))?.bytes,
        isNotNull);
    // No photo
    expect(parseProfilePhoto(''), isNull);
    expect(parseProfilePhoto('{}'), isNull);
    expect(parseProfilePhoto('{"photo": null}'), isNull);
  });
}
