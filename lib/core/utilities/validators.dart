/// Form validation helpers for customer inputs.
abstract final class Validators {
  static final RegExp _digitsOnly = RegExp(r'^\d+$');
  static final RegExp _emailPattern = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  static String? validateFullName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your full name.';
    }
    if (trimmed.length < 2) {
      return 'Name must be at least 2 characters.';
    }
    return null;
  }

  /// Validates a local or international mobile number (7–15 digits after
  /// stripping spaces, dashes, and an optional leading `+`).
  static String? validateMobileNumber(String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) {
      return 'Please enter your mobile number.';
    }
    final normalized = normalizeMobileNumber(raw);
    final digits = normalized.startsWith('+') ? normalized.substring(1) : normalized;
    if (!_digitsOnly.hasMatch(digits) || digits.length < 7 || digits.length > 15) {
      return 'Enter a valid mobile number (7 to 15 digits).';
    }
    return null;
  }

  /// Normalizes a mobile number by removing spaces, hyphens, and parentheses.
  static String normalizeMobileNumber(String input) {
    return input.trim().replaceAll(RegExp(r'[\s\-\(\)]'), '');
  }

  static String? validateOptionalEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    if (!_emailPattern.hasMatch(trimmed)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? validateOtpCode(String? value, {int expectedLength = 6}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter the verification code.';
    }
    if (!_digitsOnly.hasMatch(trimmed) || trimmed.length != expectedLength) {
      return 'Enter the $expectedLength-digit verification code.';
    }
    return null;
  }
}
