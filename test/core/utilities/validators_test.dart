import 'package:customer_app/core/utilities/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators', () {
    test('validateFullName rejects empty and single-character names', () {
      expect(Validators.validateFullName(''), isNotNull);
      expect(Validators.validateFullName('  '), isNotNull);
      expect(Validators.validateFullName('A'), isNotNull);
      expect(Validators.validateFullName('Priya Nair'), isNull);
    });

    test('validateMobileNumber accepts valid numbers and rejects invalid ones', () {
      expect(Validators.validateMobileNumber(''), isNotNull);
      expect(Validators.validateMobileNumber('12345'), isNotNull);
      expect(Validators.validateMobileNumber('abc1234567'), isNotNull);
      expect(Validators.validateMobileNumber('+91 98765-43210'), isNull);
      expect(Validators.validateMobileNumber('9876543210'), isNull);
    });

    test('normalizeMobileNumber strips spaces, dashes, and parentheses', () {
      expect(
        Validators.normalizeMobileNumber(' +91 (987) 654-3210 '),
        '+919876543210',
      );
    });

    test('validateOptionalEmail allows empty and validates non-empty', () {
      expect(Validators.validateOptionalEmail(''), isNull);
      expect(Validators.validateOptionalEmail(null), isNull);
      expect(Validators.validateOptionalEmail('not-an-email'), isNotNull);
      expect(Validators.validateOptionalEmail('customer@example.com'), isNull);
    });

    test('validateOtpCode requires 6 numeric digits', () {
      expect(Validators.validateOtpCode(''), isNotNull);
      expect(Validators.validateOtpCode('12345'), isNotNull);
      expect(Validators.validateOtpCode('12345a'), isNotNull);
      expect(Validators.validateOtpCode('123456'), isNull);
    });
  });
}
