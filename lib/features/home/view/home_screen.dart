import 'package:acadex/core/constants/app_constants.dart';
import 'package:acadex/features/home/viewmodel/home_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Home screen wired to Riverpod and go_router.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeViewModelProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            tooltip: 'Post Announcement',
            icon: const Icon(Icons.campaign_outlined),
            onPressed: () => context.push(AppConstants.postAnnouncementRoute),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.school_outlined,
                size: 56,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                state.title,
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                state.subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  FilledButton.tonalIcon(
                    onPressed: () =>
                        context.push(AppConstants.postAnnouncementRoute),
                    icon: const Icon(Icons.campaign_outlined),
                    label: const Text('Post Announcement'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () =>
                        context.push(AppConstants.createAssignmentRoute),
                    icon: const Icon(Icons.add_task),
                    label: const Text('New Assignment'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () =>
                        context.push(AppConstants.uploadNotesRoute),
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Upload Notes'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
