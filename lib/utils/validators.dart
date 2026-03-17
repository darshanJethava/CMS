/// Custom validation logic for form fields.
/// Each function returns an error string or null if valid.
class AppValidators {
  /// Validates that an email follows standard format like user@domain.com
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email address is required';
    }
    final trimmed = value.trim();
    // Check for basic email structure: local@domain.tld
    final parts = trimmed.split('@');
    if (parts.length != 2) return 'Enter a valid email address';
    final local = parts[0];
    final domainParts = parts[1].split('.');
    if (local.isEmpty) return 'Email cannot start with @';
    if (domainParts.length < 2) return 'Email domain is incomplete';
    if (domainParts.any((p) => p.isEmpty)) return 'Enter a valid email address';
    return null;
  }

  /// Validates that a password is non-empty and meets minimum length
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  /// Validates a required text field by name
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName cannot be empty';
    }
    return null;
  }

  /// Validates a phone number (10 digits)
  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  /// Validates a date string in YYYY-MM-DD format
  static String? validateDate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Date is required';
    }
    try {
      DateTime.parse(value.trim());
      return null;
    } catch (_) {
      return 'Enter date in YYYY-MM-DD format';
    }
  }
}

