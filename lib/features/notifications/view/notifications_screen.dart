import 'package:acadex/core/constants/app_constants.dart';
import 'package:acadex/core/theme/app_theme.dart';
import 'package:acadex/core/widgets/class_components.dart';
import 'package:acadex/features/notifications/model/notification_model.dart';
import 'package:acadex/features/notifications/viewmodel/notifications_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final asyncItems = ref.watch(notificationsViewModelProvider);
    final unreadCount = ref.watch(unreadNotificationsCountProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () =>
              ref.read(notificationsViewModelProvider.notifier).refresh(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(child: ClassBrandHeader()),
                    FilledButton.tonalIcon(
                      onPressed: unreadCount == 0
                          ? null
                          : () => ref
                                .read(notificationsViewModelProvider.notifier)
                                .markAllAsRead(),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.softSage,
                        foregroundColor: AppTheme.textPrimary,
                        minimumSize: const Size(0, 38),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        shape: const StadiumBorder(),
                        textStyle: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      icon: const Icon(Icons.done_all_rounded, size: 16),
                      label: const Text('Mark all read'),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    const Text(
                      'Notifications',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFDE6B8),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        '${unreadCount.toString().padLeft(2, '0')} unread',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF92400E),
                        ),
                      ),
                    ),
                    const Spacer(),
                    const Text(
                      '2nd Year CSE',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Stay updated with your class',
                  style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  children: ['All', 'Unread'].map((label) {
                    final selected = _filter == label;
                    return ChoiceChip(
                      label: Text(label),
                      selected: selected,
                      selectedColor: AppTheme.forestDark,
                      backgroundColor: AppTheme.surface,
                      labelStyle: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: selected ? Colors.white : AppTheme.textPrimary,
                      ),
                      shape: StadiumBorder(
                        side: BorderSide(
                          color: selected
                              ? AppTheme.forestDark
                              : AppTheme.border,
                        ),
                      ),
                      onSelected: (_) => setState(() => _filter = label),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                asyncItems.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (err, _) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Text(
                      err.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFF991B1B)),
                    ),
                  ),
                  data: (items) {
                    final visible = _filter == 'Unread'
                        ? items.where((i) => !i.isRead).toList()
                        : items;

                    if (visible.isEmpty) {
                      return Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: const Column(
                          children: [
                            Icon(
                              Icons.notifications_none_rounded,
                              size: 36,
                              color: AppTheme.textSecondary,
                            ),
                            SizedBox(height: 10),
                            Text(
                              'You are all caught up',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'New assignments, notes, and announcements will appear here.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return Column(
                      children: visible.map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _NotificationCard(
                            item: item,
                            onTap: () async {
                              if (!item.isRead) {
                                await ref
                                    .read(
                                      notificationsViewModelProvider.notifier,
                                    )
                                    .markAsRead(item.id);
                              }
                              if (!context.mounted) return;
                              switch (item.referenceType) {
                                case 'assignment':
                                  context.push(
                                    AppConstants.assignmentDetailsPath(
                                      item.referenceId,
                                    ),
                                  );
                                case 'note':
                                  context.push(
                                    AppConstants.noteDetailsPath(
                                      item.referenceId,
                                    ),
                                  );
                                default:
                                  context.go(AppConstants.homeRoute);
                              }
                            },
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.item, required this.onTap});

  final UserNotificationModel item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, iconBg) = switch (item.eventType) {
      'assignment' => (Icons.assignment_outlined, AppTheme.softSage),
      'note' => (Icons.picture_as_pdf_outlined, const Color(0xFFF3EFE9)),
      _ => (Icons.campaign_outlined, const Color(0xFFFDF3E7)),
    };

    return Material(
      color: AppTheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppTheme.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: AppTheme.textPrimary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          item.eventType.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const Spacer(),
                        if (!item.isRead)
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: Color(0xFFD97706),
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.message,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
