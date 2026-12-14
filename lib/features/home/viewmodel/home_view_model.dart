import 'dart:typed_data';

import 'package:acadex/features/assignments/model/assignment_model.dart';
import 'package:acadex/features/assignments/viewmodel/assignments_view_model.dart';
import 'package:acadex/features/auth/viewmodel/auth_view_model.dart';
import 'package:acadex/features/home/data/announcements_repository.dart';
import 'package:acadex/features/home/model/announcement_model.dart';
import 'package:acadex/features/notes/model/note_model.dart';
import 'package:acadex/features/notes/viewmodel/notes_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final announcementsRepositoryProvider = Provider<AnnouncementsRepository>((
  ref,
) {
  return SupabaseAnnouncementsRepository();
});

/// Admin-managed subjects for the student's current class & semester.
final classSubjectsProvider = FutureProvider<List<String>>((ref) async {
  final profile = ref.watch(authViewModelProvider).value;
  if (profile == null) return const [];
  return ref
      .read(announcementsRepositoryProvider)
      .fetchSubjects(classId: profile.classId, semester: profile.semester);
});

class AnnouncementsViewModel extends AsyncNotifier<List<AnnouncementModel>> {
  RealtimeChannel? _channel;

  @override
  Future<List<AnnouncementModel>> build() async {
    final profile = ref.watch(authViewModelProvider).value;
    _channel?.unsubscribe();
    _channel = null;
    if (profile == null) return const [];

    final repo = ref.read(announcementsRepositoryProvider);
    _channel = repo.subscribeToClass(
      classId: profile.classId,
      onChange: () => refresh(),
    );
    ref.onDispose(() => _channel?.unsubscribe());

    return repo.fetchAnnouncements(classId: profile.classId);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(build);
  }

  Future<void> createAnnouncement({
    required String announcementType,
    required String title,
    required String description,
    DateTime? eventDate,
    String? location,
    Uint8List? attachmentBytes,
    String? attachmentName,
  }) async {
    final profile = ref.read(authViewModelProvider).value;
    if (profile == null) {
      throw StateError('User must be logged in to post announcements.');
    }
    await ref
        .read(announcementsRepositoryProvider)
        .createAnnouncement(
          classId: profile.classId,
          announcementType: announcementType,
          title: title,
          description: description,
          eventDate: eventDate,
          location: location,
          attachmentBytes: attachmentBytes,
          attachmentName: attachmentName,
        );
    await refresh();
  }

  Future<void> updateAnnouncement({
    required String id,
    required String announcementType,
    required String title,
    required String description,
    DateTime? eventDate,
    String? location,
  }) async {
    await ref
        .read(announcementsRepositoryProvider)
        .updateAnnouncement(
          id: id,
          announcementType: announcementType,
          title: title,
          description: description,
          eventDate: eventDate,
          location: location,
        );
    await refresh();
  }

  Future<void> deleteAnnouncement(String id) async {
    await ref.read(announcementsRepositoryProvider).deleteAnnouncement(id);
    await refresh();
  }
}

final announcementsViewModelProvider =
    AsyncNotifierProvider<AnnouncementsViewModel, List<AnnouncementModel>>(
      AnnouncementsViewModel.new,
    );

/// Combined chronological feed item for HomeScreen.
sealed class FeedEntry {
  const FeedEntry(this.createdAt);
  final DateTime createdAt;
}

class AssignmentFeedEntry extends FeedEntry {
  AssignmentFeedEntry(this.assignment) : super(assignment.createdAt);
  final AssignmentModel assignment;
}

class NoteFeedEntry extends FeedEntry {
  NoteFeedEntry(this.note) : super(note.createdAt);
  final NoteModel note;
}

class AnnouncementFeedEntry extends FeedEntry {
  AnnouncementFeedEntry(this.announcement) : super(announcement.createdAt);
  final AnnouncementModel announcement;
}

/// Combined Home feed provider sorted newest first.
final homeFeedProvider = Provider<AsyncValue<List<FeedEntry>>>((ref) {
  final assignments = ref.watch(assignmentsViewModelProvider);
  final notes = ref.watch(notesViewModelProvider);
  final announcements = ref.watch(announcementsViewModelProvider);

  if (assignments.isLoading || notes.isLoading || announcements.isLoading) {
    return const AsyncLoading();
  }
  if (assignments.hasError) {
    return AsyncError(assignments.error!, assignments.stackTrace!);
  }
  if (notes.hasError) {
    return AsyncError(notes.error!, notes.stackTrace!);
  }
  if (announcements.hasError) {
    return AsyncError(announcements.error!, announcements.stackTrace!);
  }

  final combined = <FeedEntry>[
    ...(assignments.value ?? const []).map(AssignmentFeedEntry.new),
    ...(notes.value ?? const []).map(NoteFeedEntry.new),
    ...(announcements.value ?? const []).map(AnnouncementFeedEntry.new),
  ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  return AsyncData(combined);
});
