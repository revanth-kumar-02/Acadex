import 'dart:typed_data';

import 'package:acadex/features/auth/viewmodel/auth_view_model.dart';
import 'package:acadex/features/notes/data/notes_repository.dart';
import 'package:acadex/features/notes/model/note_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final notesRepositoryProvider = Provider<NotesRepository>((ref) {
  return SupabaseNotesRepository();
});

class NotesViewModel extends AsyncNotifier<List<NoteModel>> {
  @override
  Future<List<NoteModel>> build() async {
    final profile = ref.watch(authViewModelProvider).value;
    if (profile == null) return const [];
    return ref
        .read(notesRepositoryProvider)
        .fetchNotes(classId: profile.classId);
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

  Future<void> deleteNote(NoteModel note) async {
    await ref.read(notesRepositoryProvider).deleteNote(note);
    await refresh();
  }
}

final notesViewModelProvider =
    AsyncNotifierProvider<NotesViewModel, List<NoteModel>>(NotesViewModel.new);
