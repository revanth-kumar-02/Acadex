import 'package:acadex/core/constants/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton(
              onPressed: () => context.go(AppConstants.homeRoute),
              child: const Text('Create Account & Continue'),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => context.go(AppConstants.loginRoute),
              child: const Text('Already have an account? Login'),
            ),
          ],
        ),
      ),
    );
  }
}
