/// Reusable form and input validation helpers.
final class Validators {
  const Validators._();

  static final RegExp _emailPattern = RegExp(
    r'^[\w\.\-+]+@([\w\-]+\.)+[\w\-]{2,}$',
  );

  static String? requiredField(String? value, {String label = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    return null;
  }

  static String? email(String? value) {
    final requiredError = requiredField(value, label: 'Email');
    if (requiredError != null) return requiredError;
    if (!_emailPattern.hasMatch(value!.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? minLength(
    String? value,
    int length, {
    String label = 'This field',
  }) {
    final requiredError = requiredField(value, label: label);
    if (requiredError != null) return requiredError;
    if (value!.trim().length < length) {
      return '$label must be at least $length characters';
    }
    return null;
  }
}
