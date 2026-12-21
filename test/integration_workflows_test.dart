import 'dart:typed_data';

import 'package:acadex/core/errors/app_exception.dart';
import 'package:acadex/features/assignments/data/assignments_repository.dart';
import 'package:acadex/features/assignments/model/assignment_model.dart';
import 'package:acadex/features/assignments/viewmodel/assignments_view_model.dart';
import 'package:acadex/features/auth/data/auth_repository.dart';
import 'package:acadex/features/auth/model/student_profile.dart';
import 'package:acadex/features/auth/viewmodel/auth_view_model.dart';
import 'package:acadex/features/home/data/announcements_repository.dart';
import 'package:acadex/features/home/model/announcement_model.dart';
import 'package:acadex/features/home/viewmodel/home_view_model.dart';
import 'package:acadex/features/notes/data/notes_repository.dart';
import 'package:acadex/features/notes/model/note_model.dart';
import 'package:acadex/features/notes/viewmodel/notes_view_model.dart';
import 'package:acadex/features/notifications/data/notifications_repository.dart';
import 'package:acadex/features/notifications/model/notification_model.dart';
import 'package:acadex/features/notifications/viewmodel/notifications_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuthRepo implements AuthRepository {
  StudentProfile? _current;

  @override
  Future<StudentProfile?> getCurrentProfile() async => _current;

  @override
  Future<RegistrationResult> register({
    required String fullName,
    required String email,
    required String rollNumber,
    required String password,
  }) async {
    if (!email.endsWith('@college.edu')) {
      throw const AppException(
        'Your email or roll number is not on the approved 2nd-year class list.',
      );
    }
    _current = StudentProfile(
      id: 'user-1',
      classId: 'class-2nd-cse',
      className: '2nd Year CSE',
      semester: 3,
      fullName: fullName,
      email: email,
      rollNumber: rollNumber,
    );
    return RegistrationSuccess(_current!);
  }

  @override
  Future<void> resendVerificationEmail(String email) async {}

  @override
  Future<StudentProfile> signIn({
    required String email,
    required String password,
  }) async {
    return _current!;
  }

  @override
  Future<void> sendPasswordReset(String email) async {}

  @override
  Future<void> signOut() async => _current = null;

  @override
  Future<StudentProfile> updateProfileName(String fullName) async {
    _current = _current!.copyWith(fullName: fullName);
    return _current!;
  }

  @override
  Future<StudentProfile> uploadAvatar({
    required Uint8List bytes,
    required String fileName,
  }) async => _current!;

  @override
  Future<StudentProfile> removeAvatar() async {
    _current = _current!.copyWith(clearAvatarUrl: true);
    return _current!;
  }
}

class _FakeAssignmentsRepo implements AssignmentsRepository {
  final List<AssignmentModel> _items = [];

  @override
  Future<List<AssignmentModel>> fetchAssignments({
    required String classId,
    int limit = 20,
    int offset = 0,
  }) async => _items.skip(offset).take(limit).toList();

  @override
  Future<AssignmentModel> createAssignment({
    required String classId,
    required String title,
    required String subject,
    required String description,
    required DateTime assignedDate,
    required DateTime deadline,
    Uint8List? attachmentBytes,
    String? attachmentName,
  }) async {
    final item = AssignmentModel(
      id: 'assign-${_items.length + 1}',
      classId: classId,
      title: title,
      subject: subject,
      description: description,
      assignedDate: assignedDate,
      deadline: deadline,
      createdBy: 'user-1',
      createdAt: DateTime(2026, 6, 20, 10),
      authorName: 'Revanth',
    );
    _items.insert(0, item);
    return item;
  }

  @override
  Future<void> updateAssignment({
    required String id,
    required String title,
    required String subject,
    required String description,
    required DateTime assignedDate,
    required DateTime deadline,
  }) async {
    final idx = _items.indexWhere((a) => a.id == id);
    if (idx != -1) {
      final old = _items[idx];
      _items[idx] = AssignmentModel(
        id: old.id,
        classId: old.classId,
        title: title,
        subject: subject,
        description: description,
        assignedDate: assignedDate,
        deadline: deadline,
        createdBy: old.createdBy,
        createdAt: old.createdAt,
        authorName: old.authorName,
      );
    }
  }

  @override
  Future<void> deleteAssignment(String id) async {
    _items.removeWhere((a) => a.id == id);
  }

  @override
  Future<String> getSignedAttachmentUrl(String storagePath) async =>
      'https://signed.example/$storagePath';

  @override
  RealtimeChannel? subscribeToClass({
    required String classId,
    required void Function() onChange,
  }) => null;
}

class _FakeNotesRepo implements NotesRepository {
  final List<NoteModel> _items = [];

  @override
  Future<List<NoteModel>> fetchNotes({
    required String classId,
    int limit = 20,
    int offset = 0,
  }) async => _items.skip(offset).take(limit).toList();

  @override
  Future<NoteModel> uploadNote({
    required String classId,
    required String title,
    required String subject,
    required String fileName,
    required Uint8List fileBytes,
    String? description,
  }) async {
    final note = NoteModel(
      id: 'note-${_items.length + 1}',
      classId: classId,
      title: title,
      subject: subject,
      fileUrl: '$classId/user-1/$fileName',
      fileName: fileName,
      fileType: 'PDF',
      fileSizeBytes: fileBytes.length,
      uploadedBy: 'user-1',
      createdAt: DateTime(2026, 6, 20, 11),
      description: description,
    );
    _items.insert(0, note);
    return note;
  }

  @override
  Future<void> updateNote({
    required String id,
    required String title,
    required String subject,
    String? description,
  }) async {
    final idx = _items.indexWhere((n) => n.id == id);
    if (idx != -1) {
      final old = _items[idx];
      _items[idx] = NoteModel(
        id: old.id,
        classId: old.classId,
        title: title,
        subject: subject,
        fileUrl: old.fileUrl,
        fileName: old.fileName,
        fileType: old.fileType,
        fileSizeBytes: old.fileSizeBytes,
        uploadedBy: old.uploadedBy,
        createdAt: old.createdAt,
        description: description,
      );
    }
  }

  @override
  Future<void> deleteNote(NoteModel note) async {
    _items.removeWhere((n) => n.id == note.id);
  }

  @override
  Future<String> getSignedNoteUrl(String storagePath) async =>
      'https://signed.example/$storagePath';

  @override
  RealtimeChannel? subscribeToClass({
    required String classId,
    required void Function() onChange,
  }) => null;
}

class _FakeAnnouncementsRepo implements AnnouncementsRepository {
  final List<AnnouncementModel> _items = [];

  @override
  Future<List<AnnouncementModel>> fetchAnnouncements({
    required String classId,
    int limit = 20,
    int offset = 0,
  }) async => _items.skip(offset).take(limit).toList();

  @override
  Future<List<String>> fetchSubjects({
    required String classId,
    required int semester,
  }) async => const ['Computer Networks', 'Operating Systems'];

  @override
  Future<AnnouncementModel> createAnnouncement({
    required String classId,
    required String announcementType,
    required String title,
    required String description,
    DateTime? eventDate,
    String? location,
    Uint8List? attachmentBytes,
    String? attachmentName,
  }) async {
    final item = AnnouncementModel(
      id: 'ann-${_items.length + 1}',
      classId: classId,
      announcementType: announcementType,
      title: title,
      description: description,
      createdBy: 'user-1',
      createdAt: DateTime(2026, 6, 20, 12),
      location: location,
    );
    _items.insert(0, item);
    return item;
  }

  @override
  Future<void> updateAnnouncement({
    required String id,
    required String announcementType,
    required String title,
    required String description,
    DateTime? eventDate,
    String? location,
  }) async {}

  @override
  Future<void> deleteAnnouncement(String id) async {
    _items.removeWhere((a) => a.id == id);
  }

  @override
  Future<String> getSignedAttachmentUrl(String storagePath) async =>
      'https://signed.example/$storagePath';

  @override
  RealtimeChannel? subscribeToClass({
    required String classId,
    required void Function() onChange,
  }) => null;
}

class _FakeNotificationsRepo implements NotificationsRepository {
  final List<UserNotificationModel> _items = [
    UserNotificationModel(
      id: 'un-1',
      notificationId: 'ne-1',
      userId: 'user-1',
      eventType: 'assignment',
      title: 'New assignment posted',
      message: 'CN Lab',
      referenceType: 'assignment',
      referenceId: 'assign-1',
      isRead: false,
      createdAt: DateTime(2026, 6, 20, 10),
    ),
    UserNotificationModel(
      id: 'un-2',
      notificationId: 'ne-2',
      userId: 'user-1',
      eventType: 'note',
      title: 'New study material uploaded',
      message: 'Unit 3',
      referenceType: 'note',
      referenceId: 'note-1',
      isRead: false,
      createdAt: DateTime(2026, 6, 20, 11),
    ),
  ];

  @override
  Future<List<UserNotificationModel>> fetchNotifications({
    required String userId,
    int limit = 30,
    int offset = 0,
  }) async => _items;

  @override
  Future<void> markAsRead(String userNotificationId) async {
    final idx = _items.indexWhere((i) => i.id == userNotificationId);
    if (idx != -1) {
      _items[idx] = _items[idx].copyWith(isRead: true);
    }
  }

  @override
  Future<void> markAllAsRead(String userId) async {
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(isRead: true);
    }
  }

  @override
  RealtimeChannel? subscribeToUserNotifications({
    required String userId,
    required void Function() onChange,
  }) => null;
}

void main() {
  test(
    'Workflows A-F: auth, assignments, notes, announcements, notifications',
    () async {
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(_FakeAuthRepo()),
          assignmentsRepositoryProvider.overrideWithValue(
            _FakeAssignmentsRepo(),
          ),
          notesRepositoryProvider.overrideWithValue(_FakeNotesRepo()),
          announcementsRepositoryProvider.overrideWithValue(
            _FakeAnnouncementsRepo(),
          ),
          notificationsRepositoryProvider.overrideWithValue(
            _FakeNotificationsRepo(),
          ),
        ],
      );
      addTearDown(container.dispose);

      // Workflow B: unapproved email rejected
      final badReg = await container
          .read(authViewModelProvider.notifier)
          .register(
            fullName: 'Outsider',
            email: 'outsider@gmail.com',
            rollNumber: '99XX',
            password: 'password123',
          );
      expect(badReg, isFalse);

      // Workflow A: allowlisted student registers & logs in
      final okReg = await container
          .read(authViewModelProvider.notifier)
          .register(
            fullName: 'Revanth Kumar',
            email: 'revanth@college.edu',
            rollNumber: '24CS001',
            password: 'password123',
          );
      expect(okReg, isTrue);
      expect(
        container.read(authViewModelProvider).value?.className,
        '2nd Year CSE',
      );

      // Workflow C: Assignments create & update
      await container
          .read(assignmentsViewModelProvider.notifier)
          .createAssignment(
            title: 'CN Lab 1',
            subject: 'Computer Networks',
            description: 'Socket programming',
            assignedDate: DateTime(2026, 6, 20),
            deadline: DateTime(2026, 6, 27),
          );
      final assignments = await container.read(
        assignmentsViewModelProvider.future,
      );
      expect(assignments.length, 1);
      await container
          .read(assignmentsViewModelProvider.notifier)
          .updateAssignment(
            id: assignments.first.id,
            title: 'CN Lab 1 Updated',
            subject: 'Computer Networks',
            description: 'Updated',
            assignedDate: DateTime(2026, 6, 20),
            deadline: DateTime(2026, 6, 28),
          );
      expect(
        container.read(assignmentsViewModelProvider).value?.first.title,
        'CN Lab 1 Updated',
      );

      // Workflow D: Notes upload & metadata edit
      await container
          .read(notesViewModelProvider.notifier)
          .uploadNote(
            title: 'Unit 3',
            subject: 'Computer Networks',
            fileName: 'unit3.pdf',
            fileBytes: Uint8List.fromList([1, 2, 3]),
          );
      final notes = await container.read(notesViewModelProvider.future);
      expect(notes.length, 1);

      // Workflow E: Announcement & combined Home feed (newest first)
      await container
          .read(announcementsViewModelProvider.notifier)
          .createAnnouncement(
            announcementType: 'Training Session',
            title: 'Seminar Hall 2',
            description: 'Tomorrow 10 AM',
          );
      await container.read(announcementsViewModelProvider.future);
      final feed = container.read(homeFeedProvider).value ?? const [];
      expect(feed.length, 3);
      expect(feed.first, isA<AnnouncementFeedEntry>());

      // Workflow F: Per-user notification read states
      await container.read(notificationsViewModelProvider.future);
      expect(container.read(unreadNotificationsCountProvider), 2);
      await container
          .read(notificationsViewModelProvider.notifier)
          .markAsRead('un-1');
      expect(container.read(unreadNotificationsCountProvider), 1);
      await container
          .read(notificationsViewModelProvider.notifier)
          .markAllAsRead();
      expect(container.read(unreadNotificationsCountProvider), 0);
    },
  );
}
