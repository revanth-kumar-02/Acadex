import 'package:acadex/core/errors/app_exception.dart';
import 'package:acadex/core/utils/validators.dart';
import 'package:acadex/features/profile/viewmodel/notification_prefs_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('Validators', () {
    test('validates college email format', () {
      expect(Validators.email(''), 'Email address is required.');
      expect(
        Validators.email('invalid-email'),
        'Enter a valid college email address.',
      );
      expect(Validators.email('revanth@college.edu'), isNull);
    });

    test('validates password length and confirmation', () {
      expect(
        Validators.password('1234567'),
        'Password must be at least 8 characters.',
      );
      expect(Validators.password('12345678'), isNull);
      expect(
        Validators.confirmPassword('12345678', '87654321'),
        'Passwords do not match.',
      );
      expect(Validators.confirmPassword('12345678', '12345678'), isNull);
    });

    test('validates deadline is not before assigned date', () {
      final assigned = DateTime(2026, 6, 20);
      final earlier = DateTime(2026, 6, 19);
      final sameDay = DateTime(2026, 6, 20);
      final later = DateTime(2026, 6, 27);

      expect(
        Validators.deadlineAfterAssigned(assigned, earlier),
        'Deadline must not be earlier than the assigned date.',
      );
      expect(Validators.deadlineAfterAssigned(assigned, sameDay), isNull);
      expect(Validators.deadlineAfterAssigned(assigned, later), isNull);
    });

    test('validates file extension and 10 MB size limit', () {
      expect(
        Validators.validateFile(
          fileName: 'malware.exe',
          sizeBytes: 1024,
          allowedExtensions: Validators.allowedNoteExtensions,
        ),
        contains('Unsupported file type'),
      );
      expect(
        Validators.validateFile(
          fileName: 'huge.pdf',
          sizeBytes: 11 * 1024 * 1024,
          allowedExtensions: Validators.allowedNoteExtensions,
        ),
        'File exceeds the 10 MB size limit.',
      );
      expect(
        Validators.validateFile(
          fileName: 'unit3.pdf',
          sizeBytes: 2 * 1024 * 1024,
          allowedExtensions: Validators.allowedNoteExtensions,
        ),
        isNull,
      );
    });
  });

  group('AppException', () {
    test('maps allowlist auth error to safe user message', () {
      final ex = AppException.from(
        const AuthException('not_in_allowlist: denied'),
      );
      expect(
        ex.message,
        'Your email or roll number is not on the approved 2nd-year class list.',
      );
    });
  });

  group('NotificationPrefsState', () {
    test('respects master and per-category alert toggles', () {
      const allOn = NotificationPrefsState();
      expect(allOn.shouldShowLocalAlert('assignment'), isTrue);
      expect(allOn.shouldShowLocalAlert('note'), isTrue);
      expect(allOn.shouldShowLocalAlert('announcement'), isTrue);

      const mutedAll = NotificationPrefsState(allEnabled: false);
      expect(mutedAll.shouldShowLocalAlert('assignment'), isFalse);
      expect(mutedAll.shouldShowLocalAlert('note'), isFalse);

      const notesOff = NotificationPrefsState(notesEnabled: false);
      expect(notesOff.shouldShowLocalAlert('assignment'), isTrue);
      expect(notesOff.shouldShowLocalAlert('note'), isFalse);
    });
  });
}
