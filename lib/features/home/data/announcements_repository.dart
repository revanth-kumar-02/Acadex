import 'dart:typed_data';

import 'package:acadex/core/config/supabase_config.dart';
import 'package:acadex/core/errors/app_exception.dart';
import 'package:acadex/features/home/model/announcement_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class AnnouncementsRepository {
  Future<List<AnnouncementModel>> fetchAnnouncements({
    required String classId,
    int limit = 20,
    int offset = 0,
  });

  Future<List<String>> fetchSubjects({
    required String classId,
    required int semester,
  });

  Future<AnnouncementModel> createAnnouncement({
    required String classId,
    required String announcementType,
    required String title,
    required String description,
    DateTime? eventDate,
    String? location,
    Uint8List? attachmentBytes,
    String? attachmentName,
  });

  Future<String> getSignedAttachmentUrl(String storagePath);

  Future<void> updateAnnouncement({
    required String id,
    required String announcementType,
    required String title,
    required String description,
    DateTime? eventDate,
    String? location,
  });

  Future<void> deleteAnnouncement(String id);
  RealtimeChannel? subscribeToClass({
    required String classId,
    required void Function() onChange,
  });
}

class SupabaseAnnouncementsRepository implements AnnouncementsRepository {
  SupabaseClient get _client {
    if (!SupabaseConfig.isConfigured) {
      throw const AppException('Supabase is not configured yet.');
    }
    return Supabase.instance.client;
  }

  @override
  Future<List<AnnouncementModel>> fetchAnnouncements({
    required String classId,
    int limit = 20,
    int offset = 0,
  }) async {
    if (!SupabaseConfig.isConfigured || classId.isEmpty) return const [];
    try {
      final rows = await _client
          .from('announcements')
          .select('*, profiles(full_name)')
          .eq('class_id', classId)
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);
      return rows.map(AnnouncementModel.fromJson).toList();
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<List<String>> fetchSubjects({
    required String classId,
    required int semester,
  }) async {
    if (!SupabaseConfig.isConfigured || classId.isEmpty) return const [];
    try {
      final rows = await _client
          .from('class_subjects')
          .select('name')
          .eq('class_id', classId)
          .eq('semester', semester)
          .eq('is_active', true)
          .order('name');
      return rows.map((r) => r['name'] as String).toList();
    } catch (e) {
      throw AppException.from(e);
    }
  }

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
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw const AppException('Please log in to publish an announcement.');
      }

      String? storagePath;
      if (attachmentBytes != null && attachmentName != null) {
        final safeName =
            '${DateTime.now().millisecondsSinceEpoch}_$attachmentName';
        storagePath = '$classId/${user.id}/$safeName';
        await _client.storage
            .from('assignment-attachments')
            .uploadBinary(storagePath, attachmentBytes);
      }

      final inserted = await _client
          .from('announcements')
          .insert({
            'class_id': classId,
            'announcement_type': announcementType,
            'title': title.trim(),
            'description': description.trim(),
            'event_date': eventDate?.toIso8601String().split('T').first,
            'location': (location == null || location.trim().isEmpty)
                ? null
                : location.trim(),
            'attachment_url': storagePath,
            'created_by': user.id,
          })
          .select('*, profiles(full_name)')
          .single();

      return AnnouncementModel.fromJson(inserted);
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<String> getSignedAttachmentUrl(String storagePath) async {
    try {
      return await _client.storage
          .from('assignment-attachments')
          .createSignedUrl(storagePath, 300);
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<void> updateAnnouncement({
    required String id,
    required String announcementType,
    required String title,
    required String description,
    DateTime? eventDate,
    String? location,
  }) async {
    try {
      await _client
          .from('announcements')
          .update({
            'announcement_type': announcementType,
            'title': title.trim(),
            'description': description.trim(),
            'event_date': eventDate?.toIso8601String().split('T').first,
            'location': (location == null || location.trim().isEmpty)
                ? null
                : location.trim(),
          })
          .eq('id', id);
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<void> deleteAnnouncement(String id) async {
    try {
      await _client.from('announcements').delete().eq('id', id);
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
    final channel = _client.channel('announcements_$classId');
    channel
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'announcements',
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
