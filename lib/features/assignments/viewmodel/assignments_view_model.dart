import 'dart:typed_data';

import 'package:acadex/features/assignments/data/assignments_repository.dart';
import 'package:acadex/features/assignments/model/assignment_model.dart';
import 'package:acadex/features/auth/viewmodel/auth_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final assignmentsRepositoryProvider = Provider<AssignmentsRepository>((ref) {
  return SupabaseAssignmentsRepository();
});

class AssignmentsViewModel extends AsyncNotifier<List<AssignmentModel>> {
  RealtimeChannel? _channel;
  bool hasMore = true;

  @override
  Future<List<AssignmentModel>> build() async {
    final profile = ref.watch(authViewModelProvider).value;
    _channel?.unsubscribe();
    _channel = null;
    if (profile == null) return const [];

    final repo = ref.read(assignmentsRepositoryProvider);
    _channel = repo.subscribeToClass(
      classId: profile.classId,
      onChange: () => refresh(),
    );
    ref.onDispose(() => _channel?.unsubscribe());

    final items = await repo.fetchAssignments(classId: profile.classId);
    hasMore = items.length >= 20;
    return items;
  }

  Future<void> loadMore() async {
    if (!hasMore || state.isLoading) return;
    final profile = ref.read(authViewModelProvider).value;
    if (profile == null) return;
    final current = state.value ?? const [];
    final next = await ref
        .read(assignmentsRepositoryProvider)
        .fetchAssignments(classId: profile.classId, offset: current.length);
    hasMore = next.length >= 20;
    state = AsyncData([...current, ...next]);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(build);
  }

  Future<void> createAssignment({
    required String title,
    required String subject,
    required String description,
    required DateTime assignedDate,
    required DateTime deadline,
    Uint8List? attachmentBytes,
    String? attachmentName,
  }) async {
    final profile = ref.read(authViewModelProvider).value;
    if (profile == null) {
      throw StateError('User must be logged in to create assignments.');
    }
    await ref
        .read(assignmentsRepositoryProvider)
        .createAssignment(
          classId: profile.classId,
          title: title,
          subject: subject,
          description: description,
          assignedDate: assignedDate,
          deadline: deadline,
          attachmentBytes: attachmentBytes,
          attachmentName: attachmentName,
        );
    await refresh();
  }

  Future<void> updateAssignment({
    required String id,
    required String title,
    required String subject,
    required String description,
    required DateTime assignedDate,
    required DateTime deadline,
  }) async {
    await ref
        .read(assignmentsRepositoryProvider)
        .updateAssignment(
          id: id,
          title: title,
          subject: subject,
          description: description,
          assignedDate: assignedDate,
          deadline: deadline,
        );
    await refresh();
  }

  Future<void> deleteAssignment(String id) async {
    await ref.read(assignmentsRepositoryProvider).deleteAssignment(id);
    await refresh();
  }
}

final assignmentsViewModelProvider =
    AsyncNotifierProvider<AssignmentsViewModel, List<AssignmentModel>>(
      AssignmentsViewModel.new,
    );
