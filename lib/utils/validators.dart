/// Form field validation utilities
class Validators {
  Validators._();

  /// Validate Indian phone number (with/without country code)
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }
    final cleaned = value.trim().replaceAll(RegExp(r'\s+'), '');
    // Accept +91XXXXXXXXXX or 10-digit number
    final regex = RegExp(r'^(\+91)?[6-9]\d{9}$');
    if (!regex.hasMatch(cleaned)) {
      return 'Enter a valid 10-digit Indian phone number';
    }
    return null;
  }

  /// Validate OTP (6 digits)
  static String? otp(String? value) {
    if (value == null || value.trim().isEmpty) return 'OTP is required';
    if (value.trim().length != 6) return 'OTP must be 6 digits';
    if (!RegExp(r'^\d{6}$').hasMatch(value.trim())) return 'OTP must contain only digits';
    return null;
  }

  /// Validate required name field
  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) return 'Name is required';
    if (value.trim().length < 2) return 'Name is too short';
    if (value.trim().length > 50) return 'Name is too long';
    return null;
  }

  /// Validate relationship field
  static String? relationship(String? value) {
    if (value == null || value.trim().isEmpty) return 'Relationship is required';
    return null;
  }

  /// Format phone number with country code
  static String formatPhone(String phone) {
    final cleaned = phone.trim().replaceAll(RegExp(r'\s+'), '');
    if (cleaned.startsWith('+')) return cleaned;
    return '+91$cleaned';
  }
}
