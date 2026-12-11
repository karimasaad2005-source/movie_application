class Validators {
  Validators._();

  static final RegExp _emailRegex =
  RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
  static final RegExp _strongPasswordRegex = RegExp(
    r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).{8,}$',
  );
  static final RegExp _phoneRegex = RegExp(r'^\+?\d{10,15}$');

  static String? name(String? value) {
    if (value == null || value.trim().length < 3) {
      return 'Name must be at least 3 characters';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    if (!_emailRegex.hasMatch(value.trim())) return 'Enter a valid email';
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }
    if (!_phoneRegex.hasMatch(value.trim())) {
      return 'Enter a valid phone number, e.g. +201141209334';
    }
    return null;
  }

  /// Required only (used for login, where we don't judge the password).
  static String? requiredPassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    return null;
  }

  /// Strong password (used for register and new password).
  static String? strongPassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (!_strongPasswordRegex.hasMatch(value)) {
      return 'At least 8 characters with upper, lower, number and symbol';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    if (value != original) return 'Passwords do not match';
    return null;
  }
}