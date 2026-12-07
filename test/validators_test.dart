import 'package:flutter_test/flutter_test.dart';
import 'package:mitra_care/core/utils/validators.dart';

void main() {
  group('Validators Tests', () {
    test('Email validation returns error for invalid or empty email', () {
      expect(Validators.validateEmail(''), isNotNull);
      expect(Validators.validateEmail('invalid-email'), isNotNull);
      expect(Validators.validateEmail('test@example.com'), isNull);
    });

    test('Password validation and confirmation', () {
      expect(Validators.validatePassword(''), isNotNull);
      expect(Validators.validatePassword('12345'), isNotNull);
      expect(Validators.validatePassword('password123'), isNull);
      expect(
        Validators.validateConfirmPassword('abc', 'password123'),
        isNotNull,
      );
      expect(
        Validators.validateConfirmPassword('password123', 'password123'),
        isNull,
      );
    });

    test('Password strength evaluates weak through strong', () {
      expect(Validators.evaluatePasswordStrength('12345').label, 'Weak');
      expect(Validators.evaluatePasswordStrength('abc123').label, 'Fair');
      expect(
        Validators.evaluatePasswordStrength('Abcdef1234').level >= 2,
        isTrue,
      );
      expect(
        Validators.evaluatePasswordStrength('Str0ng!Pass#2026').label,
        'Strong',
      );
    });

    test('Phone and age validation', () {
      expect(Validators.validatePhone(''), isNotNull);
      expect(Validators.validatePhone('12345'), isNotNull);
      expect(Validators.validatePhone('9876543210'), isNull);
      expect(Validators.validatePhone('+919876543210'), isNull);

      expect(Validators.validateAge('12'), isNotNull);
      expect(Validators.validateAge('75'), isNull);
    });
  });
}
