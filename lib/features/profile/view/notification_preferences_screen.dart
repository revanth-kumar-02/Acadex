import 'package:acadex/core/theme/app_theme.dart';
import 'package:acadex/core/widgets/class_components.dart';
import 'package:acadex/features/profile/viewmodel/notification_prefs_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class NotificationPreferencesScreen extends ConsumerWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(notificationPrefsProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = theme.colorScheme.surface;
    final borderColor = isDark ? const Color(0xFF2D3831) : AppTheme.border;
    final titleColor = theme.colorScheme.onSurface;
    final secondaryColor = isDark
        ? const Color(0xFF9EABA2)
        : AppTheme.textSecondary;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ClassBackButton(onPressed: () => context.pop()),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Notification preferences',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: titleColor,
                          ),
                        ),
                        Text(
                          'Choose which class alerts you receive.',
                          style: TextStyle(
                            fontSize: 13,
                            color: secondaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  children: [
                    SwitchListTile(
                      value: prefs.allEnabled,
                      activeThumbColor: Colors.white,
                      activeTrackColor: AppTheme.forestDark,
                      title: const Text(
                        'All in-app notifications',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: const Text(
                        'Enable or pause all Class alerts',
                        style: TextStyle(fontSize: 12),
                      ),
                      onChanged: (v) => ref
                          .read(notificationPrefsProvider.notifier)
                          .setAll(v),
                    ),
                    Divider(height: 1, color: borderColor),
                    SwitchListTile(
                      value: prefs.assignmentsEnabled,
                      activeThumbColor: Colors.white,
                      activeTrackColor: AppTheme.forestDark,
                      title: const Text(
                        'Assignment updates',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: const Text(
                        'New tasks, deadline reminders, and edits',
                        style: TextStyle(fontSize: 12),
                      ),
                      onChanged: (v) => ref
                          .read(notificationPrefsProvider.notifier)
                          .setAssignments(v),
                    ),
                    Divider(height: 1, color: borderColor),
                    SwitchListTile(
                      value: prefs.notesEnabled,
                      activeThumbColor: Colors.white,
                      activeTrackColor: AppTheme.forestDark,
                      title: const Text(
                        'New notes uploaded',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: const Text(
                        'Study PDFs and unit materials shared',
                        style: TextStyle(fontSize: 12),
                      ),
                      onChanged: (v) => ref
                          .read(notificationPrefsProvider.notifier)
                          .setNotes(v),
                    ),
                    Divider(height: 1, color: borderColor),
                    SwitchListTile(
                      value: prefs.announcementsEnabled,
                      activeThumbColor: Colors.white,
                      activeTrackColor: AppTheme.forestDark,
                      title: const Text(
                        'Class announcements',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: const Text(
                        'Placement sessions, hackathons, updates',
                        style: TextStyle(fontSize: 12),
                      ),
                      onChanged: (v) => ref
                          .read(notificationPrefsProvider.notifier)
                          .setAnnouncements(v),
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
