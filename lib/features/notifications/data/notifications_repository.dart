import 'package:acadex/core/config/supabase_config.dart';
import 'package:acadex/core/errors/app_exception.dart';
import 'package:acadex/features/notifications/model/notification_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class NotificationsRepository {
  Future<List<UserNotificationModel>> fetchNotifications({
    required String userId,
    int limit = 30,
    int offset = 0,
  });

  Future<void> markAsRead(String userNotificationId);
  Future<void> markAllAsRead(String userId);
  RealtimeChannel? subscribeToUserNotifications({
    required String userId,
    required void Function() onChange,
  });
}

class SupabaseNotificationsRepository implements NotificationsRepository {
  SupabaseClient get _client {
    if (!SupabaseConfig.isConfigured) {
      throw const AppException('Supabase is not configured yet.');
    }
    return Supabase.instance.client;
  }

  @override
  Future<List<UserNotificationModel>> fetchNotifications({
    required String userId,
    int limit = 30,
    int offset = 0,
  }) async {
    if (!SupabaseConfig.isConfigured || userId.isEmpty) return const [];
    try {
      final rows = await _client
          .from('user_notifications')
          .select('*, notification_events(*)')
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);
      return rows.map(UserNotificationModel.fromJson).toList();
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<void> markAsRead(String userNotificationId) async {
    try {
      await _client
          .from('user_notifications')
          .update({
            'is_read': true,
            'read_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', userNotificationId);
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<void> markAllAsRead(String userId) async {
    try {
      await _client
          .from('user_notifications')
          .update({
            'is_read': true,
            'read_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('user_id', userId)
          .eq('is_read', false);
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  RealtimeChannel? subscribeToUserNotifications({
    required String userId,
    required void Function() onChange,
  }) {
    if (!SupabaseConfig.isConfigured || userId.isEmpty) return null;
    final channel = _client.channel('user_notifications_$userId');
    channel
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'user_notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
          callback: (_) => onChange(),
        )
        .subscribe();
    return channel;
  }
}
