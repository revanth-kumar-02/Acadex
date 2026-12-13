import 'package:acadex/core/constants/app_constants.dart';
import 'package:acadex/core/theme/app_theme.dart';
import 'package:acadex/core/widgets/class_components.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _appearance = 'Light';
  bool _allNotifications = true;
  bool _assignmentUpdates = true;
  bool _newNotes = true;
  bool _classAnnouncements = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ClassBackButton(onPressed: () => context.pop()),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Settings',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          'Manage your Class experience.',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Appearance',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    _appearance,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  children: [
                    _AppearanceOption(
                      icon: Icons.wb_sunny_outlined,
                      title: 'Light',
                      subtitle: 'Crisp sage and paper surfaces',
                      selected: _appearance == 'Light',
                      onTap: () => setState(() => _appearance = 'Light'),
                    ),
                    const SizedBox(height: 8),
                    _AppearanceOption(
                      icon: Icons.dark_mode_outlined,
                      title: 'Dark',
                      subtitle: 'Deep forest surfaces for low light',
                      selected: _appearance == 'Dark',
                      onTap: () => setState(() => _appearance = 'Dark'),
                    ),
                    const SizedBox(height: 8),
                    _AppearanceOption(
                      icon: Icons.brightness_auto_outlined,
                      title: 'System default',
                      subtitle: 'Match your Android device setting',
                      selected: _appearance == 'System default',
                      onTap: () =>
                          setState(() => _appearance = 'System default'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Notification preferences',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    'In-app',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  children: [
                    SwitchListTile(
                      value: _allNotifications,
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
                      onChanged: (v) => setState(() => _allNotifications = v),
                    ),
                    const Divider(height: 1, color: AppTheme.border),
                    SwitchListTile(
                      value: _assignmentUpdates,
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
                      onChanged: (v) => setState(() => _assignmentUpdates = v),
                    ),
                    const Divider(height: 1, color: AppTheme.border),
                    SwitchListTile(
                      value: _newNotes,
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
                      onChanged: (v) => setState(() => _newNotes = v),
                    ),
                    const Divider(height: 1, color: AppTheme.border),
                    SwitchListTile(
                      value: _classAnnouncements,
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
                      onChanged: (v) => setState(() => _classAnnouncements = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'Account',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.border),
                ),
                child: ListTile(
                  onTap: () => context.go(AppConstants.welcomeRoute),
                  leading: const Icon(
                    Icons.logout_rounded,
                    color: Color(0xFFB91C1C),
                  ),
                  title: const Text(
                    'Sign out',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFB91C1C),
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppearanceOption extends StatelessWidget {
  const _AppearanceOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFE3EDE5) : AppTheme.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected ? AppTheme.forestDark : AppTheme.border,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(icon, color: AppTheme.textPrimary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: selected ? AppTheme.forestDark : AppTheme.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
