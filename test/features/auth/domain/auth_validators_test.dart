import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/auth/domain/auth_validators.dart';

void main() {
  group('name', () {
    test('accepts 2 to 40 characters after trimming', () {
      expect(AuthValidators.name('Al'), isNull);
      expect(AuthValidators.name('  ${'a' * 40}  '), isNull);
    });

    test('rejects fewer than 2 or more than 40 characters', () {
      expect(AuthValidators.name(' A '), isNotNull);
      expect(AuthValidators.name('a' * 41), isNotNull);
    });
  });

  group('email', () {
    test('accepts a valid email with surrounding spaces', () {
      expect(AuthValidators.email('  student@uni.tn '), isNull);
    });

    test('rejects an invalid email', () {
      expect(AuthValidators.email(''), isNotNull);
      expect(AuthValidators.email('student@uni'), isNotNull);
      expect(AuthValidators.email('student uni.tn'), isNotNull);
    });
  });

  group('password', () {
    test('accepts 8 characters or more', () {
      expect(AuthValidators.password('12345678'), isNull);
    });

    test('rejects fewer than 8 characters', () {
      expect(AuthValidators.password('1234567'), isNotNull);
    });
  });

  group('confirmPassword', () {
    test('accepts a matching confirmation', () {
      expect(AuthValidators.confirmPassword('abcdefgh', 'abcdefgh'), isNull);
    });

    test('rejects a different confirmation', () {
      expect(AuthValidators.confirmPassword('abcdefgh', 'abcdefgx'), isNotNull);
    });
  });

  test('normalizeEmail trims and lowercases', () {
    expect(
        AuthValidators.normalizeEmail('  Student@UNI.tn '), 'student@uni.tn');
  });
}
