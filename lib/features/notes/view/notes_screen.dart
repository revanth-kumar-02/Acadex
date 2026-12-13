import 'package:acadex/core/constants/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppConstants.uploadNotesRoute),
        child: const Icon(Icons.upload_file),
      ),
      body: Center(
        child: FilledButton.tonal(
          onPressed: () => context.push(AppConstants.noteDetailsRoute),
          child: const Text('Open Note Details'),
        ),
      ),
    );
  }
}
