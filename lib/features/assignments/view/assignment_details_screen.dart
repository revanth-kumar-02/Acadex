import 'package:acadex/core/theme/app_theme.dart';
import 'package:acadex/core/widgets/class_components.dart';
import 'package:acadex/features/assignments/data/class_ai_service.dart';
import 'package:acadex/features/assignments/model/assignment_model.dart';
import 'package:acadex/features/assignments/view/class_ai_sheet.dart';
import 'package:acadex/features/assignments/viewmodel/assignments_view_model.dart';
import 'package:acadex/features/auth/viewmodel/auth_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class AssignmentDetailsScreen extends ConsumerWidget {
  const AssignmentDetailsScreen({super.key, required this.assignmentId});

  final String assignmentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assignments =
        ref.watch(assignmentsViewModelProvider).value ?? const [];
    final profile = ref.watch(authViewModelProvider).value;
    final assignment = assignments.cast<AssignmentModel?>().firstWhere(
      (a) => a?.id == assignmentId,
      orElse: () => null,
    );

    if (assignment == null) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClassBackButton(onPressed: () => context.pop()),
                const Expanded(
                  child: Center(
                    child: Text('Assignment not found or deleted.'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final isOwner = profile?.id == assignment.createdBy;
    final overdue = assignment.isOverdue;
    final assignedStr =
        '${assignment.assignedDate.day}/${assignment.assignedDate.month}/${assignment.assignedDate.year}';
    final deadlineStr =
        '${assignment.deadline.day}/${assignment.deadline.month}/${assignment.deadline.year}';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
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
                          child: Text(
                            'Assignment Details',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (isOwner)
                          PopupMenuButton<String>(
                            onSelected: (value) async {
                              if (value == 'edit') {
                                await _showEditDialog(context, ref, assignment);
                              } else if (value == 'delete') {
                                await _confirmDelete(
                                  context,
                                  ref,
                                  assignment.id,
                                );
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(value: 'edit', child: Text('Edit')),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete'),
                              ),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.softSage,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            assignment.subject.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: overdue
                                ? const Color(0xFFFCEAEA)
                                : const Color(0xFFFDF3E7),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            overdue ? '● Overdue' : '● Upcoming',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: overdue
                                  ? const Color(0xFF991B1B)
                                  : const Color(0xFFB45309),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      assignment.title,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.person_outline,
                          size: 16,
                          color: AppTheme.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Posted by ${assignment.authorName} · $assignedStr',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3EDE5),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.calendar_today_outlined,
                              color: AppTheme.forestDark,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Deadline',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                Text(
                                  deadlineStr,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              overdue
                                  ? 'Overdue'
                                  : '${assignment.daysRemaining} days left',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Text(
                        assignment.description,
                        style: const TextStyle(fontSize: 14, height: 1.5),
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Ask Class AI',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final action in ClassAiAction.values)
                          ActionChip(
                            avatar: const Icon(
                              Icons.auto_awesome_rounded,
                              size: 16,
                              color: AppTheme.forestDark,
                            ),
                            label: Text(action.label),
                            onPressed: () => showClassAiSheet(
                              context: context,
                              assignmentId: assignment.id,
                              action: action,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Assignment information',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Column(
                        children: [
                          _InfoRow(label: 'Subject', value: assignment.subject),
                          const Divider(height: 1, color: AppTheme.border),
                          _InfoRow(label: 'Assigned date', value: assignedStr),
                          const Divider(height: 1, color: AppTheme.border),
                          _InfoRow(label: 'Deadline', value: deadlineStr),
                          const Divider(height: 1, color: AppTheme.border),
                          _InfoRow(
                            label: 'Posted by',
                            value: assignment.authorName,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (assignment.attachmentUrl != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: FilledButton.icon(
                  onPressed: () =>
                      _openAttachment(context, ref, assignment.attachmentUrl!),
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: Text(
                    assignment.attachmentName ?? 'Download Attachment',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openAttachment(
    BuildContext context,
    WidgetRef ref,
    String storagePath,
  ) async {
    try {
      final url = await ref
          .read(assignmentsRepositoryProvider)
          .getSignedAttachmentUrl(storagePath);
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _showEditDialog(
    BuildContext context,
    WidgetRef ref,
    AssignmentModel assignment,
  ) async {
    final titleCtrl = TextEditingController(text: assignment.title);
    final descCtrl = TextEditingController(text: assignment.description);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Assignment'),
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
                  .read(assignmentsViewModelProvider.notifier)
                  .updateAssignment(
                    id: assignment.id,
                    title: titleCtrl.text,
                    subject: assignment.subject,
                    description: descCtrl.text,
                    assignedDate: assignment.assignedDate,
                    deadline: assignment.deadline,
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

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Assignment?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref
          .read(assignmentsViewModelProvider.notifier)
          .deleteAssignment(id);
      if (context.mounted) context.pop();
    }
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
