import 'dart:typed_data';

import 'package:acadex/core/config/supabase_config.dart';
import 'package:acadex/core/errors/app_exception.dart';
import 'package:acadex/features/notes/model/note_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class NotesRepository {
  Future<List<NoteModel>> fetchNotes({
    required String classId,
    int limit = 20,
    int offset = 0,
  });

  Future<NoteModel> uploadNote({
    required String classId,
    required String title,
    required String subject,
    required String fileName,
    required Uint8List fileBytes,
    String? description,
  });

  Future<void> updateNote({
    required String id,
    required String title,
    required String subject,
    String? description,
  });

  Future<void> deleteNote(NoteModel note);
  Future<String> getSignedNoteUrl(String storagePath);
  RealtimeChannel? subscribeToClass({
    required String classId,
    required void Function() onChange,
  });
}

class SupabaseNotesRepository implements NotesRepository {
  static const _bucket = 'class-notes';

  SupabaseClient get _client {
    if (!SupabaseConfig.isConfigured) {
      throw const AppException('Supabase is not configured yet.');
    }
    return Supabase.instance.client;
  }

  @override
  Future<List<NoteModel>> fetchNotes({
    required String classId,
    int limit = 20,
    int offset = 0,
  }) async {
    if (!SupabaseConfig.isConfigured || classId.isEmpty) return const [];
    try {
      final rows = await _client
          .from('notes')
          .select('*, profiles(full_name)')
          .eq('class_id', classId)
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);
      return rows.map(NoteModel.fromJson).toList();
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<NoteModel> uploadNote({
    required String classId,
    required String title,
    required String subject,
    required String fileName,
    required Uint8List fileBytes,
    String? description,
  }) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw const AppException('Please log in to upload notes.');
      }
      final safeName = '${DateTime.now().millisecondsSinceEpoch}_$fileName';
      final storagePath = '$classId/${user.id}/$safeName';
      final ext = fileName.split('.').last.toUpperCase();

      await _client.storage.from(_bucket).uploadBinary(storagePath, fileBytes);

      final inserted = await _client
          .from('notes')
          .insert({
            'class_id': classId,
            'title': title.trim(),
            'subject': subject.trim(),
            'description': description?.trim(),
            'file_url': storagePath,
            'file_name': fileName,
            'file_type': ext,
            'file_size_bytes': fileBytes.length,
            'uploaded_by': user.id,
          })
          .select('*, profiles(full_name)')
          .single();

      return NoteModel.fromJson(inserted);
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<void> updateNote({
    required String id,
    required String title,
    required String subject,
    String? description,
  }) async {
    try {
      await _client
          .from('notes')
          .update({
            'title': title.trim(),
            'subject': subject.trim(),
            'description': (description == null || description.trim().isEmpty)
                ? null
                : description.trim(),
          })
          .eq('id', id);
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<void> deleteNote(NoteModel note) async {
    try {
      await _client.storage.from(_bucket).remove([note.fileUrl]);
      await _client.from('notes').delete().eq('id', note.id);
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<String> getSignedNoteUrl(String storagePath) async {
    try {
      return await _client.storage
          .from(_bucket)
          .createSignedUrl(storagePath, 300);
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  RealtimeChannel? subscribeToClass({
    required String classId,
    required void Function() onChange,
  }) {
    if (!SupabaseConfig.isConfigured || classId.isEmpty) return null;
    final channel = _client.channel('notes_$classId');
    channel
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'notes',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'class_id',
            value: classId,
          ),
          callback: (_) => onChange(),
        )
        .subscribe();
    return channel;
  }
}
