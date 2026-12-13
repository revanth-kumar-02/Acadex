import 'package:acadex/core/constants/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AssignmentsScreen extends StatelessWidget {
  const AssignmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Assignments')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppConstants.createAssignmentRoute),
        child: const Icon(Icons.add),
      ),
      body: Center(
        child: FilledButton.tonal(
          onPressed: () => context.push(AppConstants.assignmentDetailsRoute),
          child: const Text('Open Assignment Details'),
        ),
      ),
    );
  }
}
