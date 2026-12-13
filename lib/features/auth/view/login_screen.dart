import 'package:acadex/core/constants/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton(
              onPressed: () => context.go(AppConstants.homeRoute),
              child: const Text('Continue to Home'),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => context.push(AppConstants.forgotPasswordRoute),
              child: const Text('Forgot Password?'),
            ),
            TextButton(
              onPressed: () => context.go(AppConstants.registerRoute),
              child: const Text('Need an account? Register'),
            ),
          ],
        ),
      ),
    );
  }
}
