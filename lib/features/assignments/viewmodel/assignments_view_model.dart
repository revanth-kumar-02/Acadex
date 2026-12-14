import 'dart:typed_data';

import 'package:acadex/features/assignments/data/assignments_repository.dart';
import 'package:acadex/features/assignments/model/assignment_model.dart';
import 'package:acadex/features/auth/viewmodel/auth_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final assignmentsRepositoryProvider = Provider<AssignmentsRepository>((ref) {
  return SupabaseAssignmentsRepository();
});

class AssignmentsViewModel extends AsyncNotifier<List<AssignmentModel>> {
  @override
  Future<List<AssignmentModel>> build() async {
    final profile = ref.watch(authViewModelProvider).value;
    if (profile == null) return const [];
    return ref
        .read(assignmentsRepositoryProvider)
        .fetchAssignments(classId: profile.classId);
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
