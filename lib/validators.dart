// Lab L3 · validators. Pure Dart: each function returns an error message,
// or null when the value is valid (null is the Form's signal for "OK").
// Check in order: empty → type → range. Start every function with
//   final text = value?.trim() ?? '';
//
// The bodies below are placeholders (they accept everything) so that the
// project and the tests compile. Replace them as the lab slides say.

final _digits = RegExp(r'^\d+$');
final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Validates a student's name (non-empty, max 50 trimmed characters).
String? validateName(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Required';
  if (text.length > 50) return 'Max 50 characters';
  return null;
}

/// Validates a student ID (7–10 digits).
String? validateStudentId(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Required';
  if (!_digits.hasMatch(text)) return 'Digits only';
  if (text.length < 7 || text.length > 10) return 'Must be 7–10 digits';
  return null;
}

/// Validates an email address (`local@domain.tld`).
String? validateEmail(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Required';
  if (!_email.hasMatch(text)) return 'Invalid email';
  return null;
}

/// Validates a study year (integer from 1 to 8).
String? validateYear(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Required';
  final year = int.tryParse(text);
  if (year == null) return 'Numbers only';
  if (year < 1 || year > 8) return 'Must be 1–8';
  return null;
}
