import 'package:acadex/core/constants/app_constants.dart';
import 'package:acadex/core/theme/app_theme.dart';
import 'package:acadex/core/widgets/class_components.dart';
import 'package:acadex/features/assignments/viewmodel/assignments_view_model.dart';
import 'package:acadex/features/auth/viewmodel/auth_view_model.dart';
import 'package:acadex/features/home/model/announcement_model.dart';
import 'package:acadex/features/home/viewmodel/home_view_model.dart';
import 'package:acadex/features/notes/viewmodel/notes_view_model.dart';
import 'package:acadex/features/notifications/viewmodel/notifications_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(authViewModelProvider).value;
    final assignments =
        ref.watch(assignmentsViewModelProvider).value ?? const [];
    final notes = ref.watch(notesViewModelProvider).value ?? const [];
    final announcements =
        ref.watch(announcementsViewModelProvider).value ?? const [];
    final feed = ref.watch(homeFeedProvider);
    final unreadCount = ref.watch(unreadNotificationsCountProvider);

    final latestAnnouncement = announcements.isNotEmpty
        ? announcements.first
        : null;
    final className = profile?.className ?? '2nd Year CSE';

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await Future.wait([
              ref.read(assignmentsViewModelProvider.notifier).refresh(),
              ref.read(notesViewModelProvider.notifier).refresh(),
              ref.read(announcementsViewModelProvider.notifier).refresh(),
            ]);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: ClassBrandHeader(
                        subtitle: 'Your class, connected.',
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => _showCreateSheet(context),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 40),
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
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Create'),
                    ),
                    const SizedBox(width: 10),
                    Stack(
                      children: [
                        Material(
                          color: Colors.white,
                          shape: const CircleBorder(
                            side: BorderSide(color: AppTheme.border),
                          ),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () =>
                                context.go(AppConstants.notificationsRoute),
                            child: const SizedBox(
                              width: 42,
                              height: 42,
                              child: Icon(
                                Icons.notifications_none_rounded,
                                color: AppTheme.textPrimary,
                                size: 22,
                              ),
                            ),
                          ),
                        ),
                        if (unreadCount > 0)
                          Positioned(
                            top: 9,
                            right: 10,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Color(0xFFD97706),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Good morning!',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.softSage,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        className,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _SummaryStatCard(
                        backgroundColor: const Color(0xFFE3EDE5),
                        icon: Icons.assignment_outlined,
                        tag: 'Active',
                        count: assignments.length.toString().padLeft(2, '0'),
                        label: 'Class assignments',
                        onTap: () => context.go(AppConstants.assignmentsRoute),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SummaryStatCard(
                        backgroundColor: const Color(0xFFF3EFE9),
                        icon: Icons.description_outlined,
                        tag: 'Shared',
                        count: notes.length.toString().padLeft(2, '0'),
                        label: 'Study notes',
                        onTap: () => context.go(AppConstants.notesRoute),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const _SectionHeader(
                  title: 'Class updates',
                  trailing: 'Pinned',
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppTheme.forestDark,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEAB308),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.campaign_rounded,
                                  size: 14,
                                  color: AppTheme.forestDark,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  latestAnnouncement?.announcementType ??
                                      'Announcement',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.forestDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            latestAnnouncement != null
                                ? 'Latest'
                                : 'No updates',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        latestAnnouncement?.title ??
                            'No class announcements yet',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        latestAnnouncement?.description ?? 'Announcements posted by classmates will appear here.',
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.4,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                      if (latestAnnouncement != null) ...[
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              latestAnnouncement.authorName,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                            ),
                            if (latestAnnouncement.location != null)
                              Text(
                                latestAnnouncement.location!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFEAB308),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _SectionHeader(
                  title: 'Academic feed',
                  trailing: 'Chronological',
                  onTrailingTap: () =>
                      context.go(AppConstants.assignmentsRoute),
                ),
                const SizedBox(height: 12),
                feed.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (err, _) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      err.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFF991B1B)),
                    ),
                  ),
                  data: (entries) {
                    if (entries.isEmpty) {
                      return Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: const Text(
                          'No academic activity yet. Use + Create to post an assignment, note, or announcement.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      );
                    }
                    return Column(
                      children: entries.take(15).map((entry) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: switch (entry) {
                            AssignmentFeedEntry(:final assignment) =>
                              _FeedItemCard(
                                icon: Icons.assignment_outlined,
                                iconBg: AppTheme.softSage,
                                iconColor: AppTheme.forestDark,
                                category: 'Assignment · ${assignment.subject}',
                                title: assignment.title,
                                subtitle: 'Posted by ${assignment.authorName}',
                                onTap: () => context.push(
                                  AppConstants.assignmentDetailsPath(
                                    assignment.id,
                                  ),
                                ),
                              ),
                            NoteFeedEntry(:final note) => _FeedItemCard(
                              icon: Icons.picture_as_pdf_outlined,
                              iconBg: const Color(0xFFF3EFE9),
                              iconColor: AppTheme.textPrimary,
                              category: 'Note · ${note.subject}',
                              title: note.title,
                              subtitle:
                                  '${note.fileType} · ${note.formattedSize}',
                              onTap: () => context.push(
                                AppConstants.noteDetailsPath(note.id),
                              ),
                            ),
                            AnnouncementFeedEntry(:final announcement) =>
                              _FeedItemCard(
                                icon: Icons.campaign_outlined,
                                iconBg: const Color(0xFFFDF3E7),
                                iconColor: const Color(0xFFD97706),
                                category: announcement.announcementType,
                                title: announcement.title,
                                subtitle:
                                    'Posted by ${announcement.authorName}',
                                onTap: () => _showAnnouncementSheet(
                                  context,
                                  ref,
                                  announcement,
                                  profile?.id == announcement.createdBy,
                                ),
                              ),
                          },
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

  void _showAnnouncementSheet(
    BuildContext context,
    WidgetRef ref,
    AnnouncementModel announcement,
    bool isOwner,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.softSage,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      announcement.announcementType,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  if (isOwner)
                    Row(
                      children: [
                        IconButton(
                          tooltip: 'Edit',
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          onPressed: () async {
                            Navigator.pop(sheetContext);
                            await _showEditAnnouncementDialog(
                              context,
                              ref,
                              announcement,
                            );
                          },
                        ),
                        IconButton(
                          tooltip: 'Delete',
                          icon: const Icon(
                            Icons.delete_outline,
                            size: 20,
                            color: Color(0xFFB91C1C),
                          ),
                          onPressed: () async {
                            Navigator.pop(sheetContext);
                            await ref
                                .read(announcementsViewModelProvider.notifier)
                                .deleteAnnouncement(announcement.id);
                          },
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                announcement.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Posted by ${announcement.authorName}',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                announcement.description,
                style: const TextStyle(fontSize: 14, height: 1.5),
              ),
              if (announcement.location != null) ...[
                const SizedBox(height: 12),
                Text(
                  'Location: ${announcement.location}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (announcement.attachmentUrl != null) ...[
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () async {
                    final url = await ref
                        .read(announcementsRepositoryProvider)
                        .getSignedAttachmentUrl(announcement.attachmentUrl!);
                    await launchUrl(
                      Uri.parse(url),
                      mode: LaunchMode.externalApplication,
                    );
                  },
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: const Text('Open Attachment'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showEditAnnouncementDialog(
    BuildContext context,
    WidgetRef ref,
    AnnouncementModel announcement,
  ) async {
    final titleCtrl = TextEditingController(text: announcement.title);
    final descCtrl = TextEditingController(text: announcement.description);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Announcement'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              await ref
                  .read(announcementsViewModelProvider.notifier)
                  .updateAnnouncement(
                    id: announcement.id,
                    announcementType: announcement.announcementType,
                    title: titleCtrl.text,
                    description: descCtrl.text,
                    eventDate: announcement.eventDate,
                    location: announcement.location,
                  );
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    titleCtrl.dispose();
    descCtrl.dispose();
  }

  void _showCreateSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Create',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.campaign_outlined),
                  title: const Text('Post Announcement'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.push(AppConstants.postAnnouncementRoute);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.add_task),
                  title: const Text('Create Assignment'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.push(AppConstants.createAssignmentRoute);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.upload_file),
                  title: const Text('Upload Notes'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.push(AppConstants.uploadNotesRoute);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SummaryStatCard extends StatelessWidget {
  const _SummaryStatCard({
    required this.backgroundColor,
    required this.icon,
    required this.tag,
    required this.count,
    required this.label,
    required this.onTap,
  });

  final Color backgroundColor;
  final IconData icon;
  final String tag;
  final String count;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, size: 18, color: AppTheme.textPrimary),
                  ),
                  Text(
                    tag,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                count,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.trailing,
    this.onTrailingTap,
  });

  final String title;
  final String trailing;
  final VoidCallback? onTrailingTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
        GestureDetector(
          onTap: onTrailingTap,
          child: Text(
            trailing,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _FeedItemCard extends StatelessWidget {
  const _FeedItemCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.category,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String category;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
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
            ],
          ),
        ),
      ),
    );
  }
}
