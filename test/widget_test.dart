import 'package:flutter_test/flutter_test.dart';
import 'package:ob_park/domain/entities/user_entity.dart';
import 'package:ob_park/data/models/user_dto.dart';

void main() {
  group('Clean Architecture Domain & Data Tests', () {
    test('UserEntity default fullName returns fallback name when empty', () {
      const user = UserEntity(id: '123');
      expect(user.fullName, equals(''));
    });

    test('UserEntity returns combined fullName when firstName and lastName provided', () {
      const user = UserEntity(
        id: '123',
        firstName: 'John',
        lastName: 'Doe',
        email: 'john@example.com',
        phone: '1234567890',
      );
      expect(user.fullName, equals('John Doe'));
    });

    test('UserDto converts correctly to UserEntity', () {
      final dto = UserDto(
        id: '456',
        firstName: 'Alice',
        lastName: 'Smith',
        email: 'alice@example.com',
        phone: '9876543210',
      );
      final entity = dto.toDomain();

      expect(entity.id, equals('456'));
      expect(entity.firstName, equals('Alice'));
      expect(entity.lastName, equals('Smith'));
      expect(entity.fullName, equals('Alice Smith'));
    });
  });
}
