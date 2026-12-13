import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CreateAssignmentScreen extends StatelessWidget {
  const CreateAssignmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Assignment')),
      body: Center(
        child: FilledButton(
          onPressed: () => context.pop(),
          child: const Text('Done'),
        ),
      ),
    );
  }
}
