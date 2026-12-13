import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class UploadNotesScreen extends StatelessWidget {
  const UploadNotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload Notes')),
      body: Center(
        child: FilledButton(
          onPressed: () => context.pop(),
          child: const Text('Done'),
        ),
      ),
    );
  }
}
