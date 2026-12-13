/// Input and domain validation helpers for Class.
abstract final class Validators {
  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static const int maxAttachmentBytes = 10 * 1024 * 1024; // 10 MB
  static const Set<String> allowedNoteExtensions = {'pdf', 'docx', 'pptx'};
  static const Set<String> allowedAssignmentExtensions = {'pdf', 'docx'};

  static String? requiredField(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    return null;
  }

  static String? email(String? value) {
    final req = requiredField(value, 'Email address');
    if (req != null) return req;
    if (!_emailRegex.hasMatch(value!.trim())) {
      return 'Enter a valid college email address.';
    }
    return null;
  }

  static String? password(String? value) {
    final req = requiredField(value, 'Password');
    if (req != null) return req;
    if (value!.length < 8) {
      return 'Password must be at least 8 characters.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    final req = requiredField(value, 'Confirm password');
    if (req != null) return req;
    if (value != original) {
      return 'Passwords do not match.';
    }
    return null;
  }

  static String? deadlineAfterAssigned(DateTime assigned, DateTime deadline) {
    final a = DateTime(assigned.year, assigned.month, assigned.day);
    final d = DateTime(deadline.year, deadline.month, deadline.day);
    if (d.isBefore(a)) {
      return 'Deadline must not be earlier than the assigned date.';
    }
    return null;
  }

  static String? validateFile({
    required String fileName,
    required int sizeBytes,
    required Set<String> allowedExtensions,
  }) {
    final ext = fileName.split('.').last.toLowerCase();
    if (!allowedExtensions.contains(ext)) {
      return 'Unsupported file type .$ext. Allowed: ${allowedExtensions.join(', ')}.';
    }
    if (sizeBytes > maxAttachmentBytes) {
      return 'File exceeds the 10 MB size limit.';
    }
    return null;
  }
}
