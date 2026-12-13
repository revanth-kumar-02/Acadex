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
  });

  Future<void> deleteAnnouncement(String id);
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
  }) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw const AppException('Please log in to publish an announcement.');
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
  Future<void> deleteAnnouncement(String id) async {
    try {
      await _client.from('announcements').delete().eq('id', id);
    } catch (e) {
      throw AppException.from(e);
    }
  }
}
