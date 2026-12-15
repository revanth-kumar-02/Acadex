import 'package:supabase_flutter/supabase_flutter.dart';

/// User-safe application exception that never leaks raw SQL or tokens.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  factory AppException.from(Object error) {
    if (error is AppException) return error;
    if (error is AuthException) {
      final msg = error.message.toLowerCase();
      if (msg.contains('invalid login credentials')) {
        return const AppException('Invalid email or password.');
      }
      if (msg.contains('already registered') ||
          msg.contains('already exists')) {
        return const AppException('An account with this email already exists.');
      }
      if (msg.contains('not_in_allowlist') ||
          msg.contains('allowlist') ||
          msg.contains('database error saving new user')) {
        return const AppException(
          'Your email or roll number is not on the approved 2nd-year class list.',
        );
      }
      return AppException(error.message);
    }
    if (error is PostgrestException) {
      if (error.message.toLowerCase().contains('allowlist')) {
        return const AppException(
          'Your email or roll number is not on the approved 2nd-year class list.',
        );
      }
      if (error.code == '42501') {
        return const AppException(
          'You do not have permission for this action.',
        );
      }
      return const AppException(
        'Unable to complete request. Please try again.',
      );
    }
    if (error is StorageException) {
      return const AppException('File operation failed. Please try again.');
    }
    return const AppException('Something went wrong. Please try again.');
  }

  @override
  String toString() => message;
}
