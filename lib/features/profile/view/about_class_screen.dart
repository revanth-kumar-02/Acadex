import 'package:acadex/core/theme/app_theme.dart';
import 'package:acadex/core/widgets/class_components.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AboutClassScreen extends StatelessWidget {
  const AboutClassScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                          'About Class',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: titleColor,
                          ),
                        ),
                        Text(
                          'Academic hub for our 2nd-year class.',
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
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ClassBrandHeader(),
                    const SizedBox(height: 14),
                    Text(
                      'Class',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Version 1.0.0 (Build 1)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: secondaryColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Class is an academic productivity platform built specifically for our 2nd-year class to keep assignments, study notes, announcements, and notifications in one place.',
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: titleColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Core features',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  children: [
                    _FeatureRow(
                      icon: Icons.assignment_outlined,
                      title: 'Assignments',
                      subtitle: 'Track deadlines, details, and attachments.',
                      titleColor: titleColor,
                      subtitleColor: secondaryColor,
                    ),
                    Divider(height: 1, color: borderColor),
                    _FeatureRow(
                      icon: Icons.menu_book_outlined,
                      title: 'Notes',
                      subtitle: 'Access shared unit materials and study PDFs.',
                      titleColor: titleColor,
                      subtitleColor: secondaryColor,
                    ),
                    Divider(height: 1, color: borderColor),
                    _FeatureRow(
                      icon: Icons.campaign_outlined,
                      title: 'Announcements',
                      subtitle: 'Stay updated with important class notices.',
                      titleColor: titleColor,
                      subtitleColor: secondaryColor,
                    ),
                    Divider(height: 1, color: borderColor),
                    _FeatureRow(
                      icon: Icons.notifications_none_rounded,
                      title: 'Notifications',
                      subtitle: 'In-app alerts for new class activity.',
                      titleColor: titleColor,
                      subtitleColor: secondaryColor,
                    ),
                    Divider(height: 1, color: borderColor),
                    _FeatureRow(
                      icon: Icons.person_outline_rounded,
                      title: 'Student profiles',
                      subtitle: 'Verified class membership and profile avatars.',
                      titleColor: titleColor,
                      subtitleColor: secondaryColor,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Support & troubleshooting',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'If you run into trouble signing in or seeing class updates:',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '• Verify your internet connection and reopen the app.\n'
                      '• Make sure your register number and name match the approved class list.\n'
                      '• Contact your class admin if your account needs approval or a profile update.',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.55,
                        color: secondaryColor,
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

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.titleColor,
    required this.subtitleColor,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color titleColor;
  final Color subtitleColor;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppTheme.softSage,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: AppTheme.textPrimary),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: titleColor,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 12, color: subtitleColor),
      ),
    );
  }
}
