import 'dart:typed_data';

import 'package:acadex/features/auth/viewmodel/auth_view_model.dart';
import 'package:acadex/features/notes/data/notes_repository.dart';
import 'package:acadex/features/notes/model/note_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final notesRepositoryProvider = Provider<NotesRepository>((ref) {
  return SupabaseNotesRepository();
});

class NotesViewModel extends AsyncNotifier<List<NoteModel>> {
  RealtimeChannel? _channel;
  bool hasMore = true;

  @override
  Future<List<NoteModel>> build() async {
    final profile = ref.watch(authViewModelProvider).value;
    _channel?.unsubscribe();
    _channel = null;
    if (profile == null) return const [];

    final repo = ref.read(notesRepositoryProvider);
    _channel = repo.subscribeToClass(
      classId: profile.classId,
      onChange: () => refresh(),
    );
    ref.onDispose(() => _channel?.unsubscribe());

    final items = await repo.fetchNotes(classId: profile.classId);
    hasMore = items.length >= 20;
    return items;
  }

  Future<void> loadMore() async {
    if (!hasMore || state.isLoading) return;
    final profile = ref.read(authViewModelProvider).value;
    if (profile == null) return;
    final current = state.value ?? const [];
    final next = await ref
        .read(notesRepositoryProvider)
        .fetchNotes(classId: profile.classId, offset: current.length);
    hasMore = next.length >= 20;
    state = AsyncData([...current, ...next]);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(build);
  }

  Future<void> uploadNote({
    required String title,
    required String subject,
    required String fileName,
    required Uint8List fileBytes,
    String? description,
  }) async {
    final profile = ref.read(authViewModelProvider).value;
    if (profile == null) {
      throw StateError('User must be logged in to upload notes.');
    }
    await ref
        .read(notesRepositoryProvider)
        .uploadNote(
          classId: profile.classId,
          title: title,
          subject: subject,
          fileName: fileName,
          fileBytes: fileBytes,
          description: description,
        );
    await refresh();
  }

  Future<void> updateNote({
    required String id,
    required String title,
    required String subject,
    String? description,
  }) async {
    await ref
        .read(notesRepositoryProvider)
        .updateNote(
          id: id,
          title: title,
          subject: subject,
          description: description,
        );
    await refresh();
  }

  Future<void> deleteNote(NoteModel note) async {
    await ref.read(notesRepositoryProvider).deleteNote(note);
    await refresh();
  }
}

final notesViewModelProvider =
    AsyncNotifierProvider<NotesViewModel, List<NoteModel>>(NotesViewModel.new);
