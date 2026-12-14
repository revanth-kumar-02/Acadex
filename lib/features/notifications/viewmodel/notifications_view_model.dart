import 'package:acadex/core/services/local_notification_service.dart';
import 'package:acadex/features/auth/viewmodel/auth_view_model.dart';
import 'package:acadex/features/notifications/data/notifications_repository.dart';
import 'package:acadex/features/notifications/model/notification_model.dart';
import 'package:acadex/features/profile/viewmodel/notification_prefs_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final notificationsRepositoryProvider = Provider<NotificationsRepository>((
  ref,
) {
  return SupabaseNotificationsRepository();
});

class NotificationsViewModel
    extends AsyncNotifier<List<UserNotificationModel>> {
  RealtimeChannel? _channel;

  @override
  Future<List<UserNotificationModel>> build() async {
    final profile = ref.watch(authViewModelProvider).value;
    _channel?.unsubscribe();
    _channel = null;

    if (profile == null) return const [];

    final repo = ref.read(notificationsRepositoryProvider);
    _channel = repo.subscribeToUserNotifications(
      userId: profile.id,
      onChange: () async {
        final previousIds = (state.value ?? const []).map((n) => n.id).toSet();
        await refresh();
        final latestList = state.value ?? const [];
        for (final item in latestList) {
          if (!item.isRead && !previousIds.contains(item.id)) {
            final prefs = ref.read(notificationPrefsProvider);
            if (prefs.shouldShowLocalAlert(item.eventType)) {
              await LocalNotificationService.instance.show(
                id: item.id.hashCode,
                title: item.title,
                body: item.message,
              );
            }
            break;
          }
        }
      },
    );

    ref.onDispose(() {
      _channel?.unsubscribe();
    });

    return repo.fetchNotifications(userId: profile.id);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(build);
  }

  Future<void> markAsRead(String id) async {
    await ref.read(notificationsRepositoryProvider).markAsRead(id);
    final current = state.value ?? const [];
    state = AsyncData([
      for (final item in current)
        if (item.id == id)
          item.copyWith(isRead: true, readAt: DateTime.now())
        else
          item,
    ]);
  }

  Future<void> markAllAsRead() async {
    final profile = ref.read(authViewModelProvider).value;
    if (profile == null) return;
    await ref.read(notificationsRepositoryProvider).markAllAsRead(profile.id);
    final current = state.value ?? const [];
    state = AsyncData([
      for (final item in current)
        item.copyWith(isRead: true, readAt: DateTime.now()),
    ]);
  }
}

final notificationsViewModelProvider =
    AsyncNotifierProvider<NotificationsViewModel, List<UserNotificationModel>>(
      NotificationsViewModel.new,
    );

final unreadNotificationsCountProvider = Provider<int>((ref) {
  final list = ref.watch(notificationsViewModelProvider).value ?? const [];
  return list.where((n) => !n.isRead).length;
});
