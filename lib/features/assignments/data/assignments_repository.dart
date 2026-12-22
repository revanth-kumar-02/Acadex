import 'dart:typed_data';

import 'package:acadex/core/config/supabase_config.dart';
import 'package:acadex/core/errors/app_exception.dart';
import 'package:acadex/features/assignments/model/assignment_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class AssignmentsRepository {
  Future<List<AssignmentModel>> fetchAssignments({
    required String classId,
    int limit = 20,
    int offset = 0,
  });

  Future<AssignmentModel> createAssignment({
    required String classId,
    required String title,
    required String subject,
    required String description,
    required DateTime assignedDate,
    required DateTime deadline,
    Uint8List? attachmentBytes,
    String? attachmentName,
  });

  Future<void> updateAssignment({
    required String id,
    required String title,
    required String subject,
    required String description,
    required DateTime assignedDate,
    required DateTime deadline,
  });

  Future<void> deleteAssignment(String id);
  Future<String> getSignedAttachmentUrl(String storagePath);
  RealtimeChannel? subscribeToClass({
    required String classId,
    required void Function() onChange,
  });
}

class SupabaseAssignmentsRepository implements AssignmentsRepository {
  static const _bucket = 'assignment-attachments';

  SupabaseClient get _client {
    if (!SupabaseConfig.isConfigured) {
      throw const AppException('Supabase is not configured yet.');
    }
    return Supabase.instance.client;
  }

  @override
  Future<List<AssignmentModel>> fetchAssignments({
    required String classId,
    int limit = 20,
    int offset = 0,
  }) async {
    if (!SupabaseConfig.isConfigured || classId.isEmpty) return const [];
    try {
      final today = DateTime.now().toIso8601String().split('T').first;
      final rows = await _client
          .from('assignments')
          .select('*, profiles(full_name)')
          .eq('class_id', classId)
          .eq('status', 'active')
          .gte('deadline', today)
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);
      return rows.map(AssignmentModel.fromJson).toList();
    } catch (e) {
      throw AppException.from(e);
    }
  }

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
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw const AppException('Please log in to publish an assignment.');
      }

      String? storagePath;
      if (attachmentBytes != null && attachmentName != null) {
        final safeName =
            '${DateTime.now().millisecondsSinceEpoch}_$attachmentName';
        storagePath = '$classId/${user.id}/$safeName';
        await _client.storage
            .from(_bucket)
            .uploadBinary(storagePath, attachmentBytes);
      }

      final inserted = await _client
          .from('assignments')
          .insert({
            'class_id': classId,
            'title': title.trim(),
            'subject': subject.trim(),
            'description': description.trim(),
            'assigned_date': assignedDate.toIso8601String().split('T').first,
            'deadline': deadline.toIso8601String().split('T').first,
            'attachment_url': storagePath,
            'attachment_name': attachmentName,
            'created_by': user.id,
          })
          .select('*, profiles(full_name)')
          .single();

      return AssignmentModel.fromJson(inserted);
    } catch (e) {
      throw AppException.from(e);
    }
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
    try {
      await _client
          .from('assignments')
          .update({
            'title': title.trim(),
            'subject': subject.trim(),
            'description': description.trim(),
            'assigned_date': assignedDate.toIso8601String().split('T').first,
            'deadline': deadline.toIso8601String().split('T').first,
          })
          .eq('id', id);
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<void> deleteAssignment(String id) async {
    try {
      await _client.from('assignments').delete().eq('id', id);
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<String> getSignedAttachmentUrl(String storagePath) async {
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
    final channel = _client.channel('assignments_$classId');
    channel
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'assignments',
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
