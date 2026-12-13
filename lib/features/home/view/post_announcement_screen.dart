import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class PostAnnouncementScreen extends StatelessWidget {
  const PostAnnouncementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Post Announcement')),
      body: Center(
        child: FilledButton(
          onPressed: () => context.pop(),
          child: const Text('Done'),
        ),
      ),
    );
  }
}
