class Validators {
  static String? required(String? v, [String field = 'Field']) =>
      (v == null || v.trim().isEmpty) ? '$field is required' : null;

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email is required';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
    return ok ? null : 'Enter a valid email';
  }

  /// Pakistan format: +923001234567
  static String? phone(String? v) {
    if (v == null || v.trim().isEmpty) return 'Phone is required';
    final ok = RegExp(r'^\+923\d{9}$').hasMatch(v.trim());
    return ok ? null : 'Use format +923001234567';
  }

  static String? password(String? v) {
    if (v == null || v.length < 6) return 'Minimum 6 characters';
    return null;
  }

  static String? otp(String? v) =>
      (v == null || v.length != 6) ? 'Enter 6 digit code' : null;
}