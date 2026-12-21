import 'package:acadex/core/constants/app_constants.dart';
import 'package:acadex/core/theme/app_theme.dart';
import 'package:acadex/core/utils/validators.dart';
import 'package:acadex/core/widgets/class_components.dart';
import 'package:acadex/features/auth/data/auth_repository.dart';
import 'package:acadex/features/auth/viewmodel/auth_view_model.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _rollController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _agreedToTerms = false;
  bool _isSubmitting = false;
  bool _isResending = false;
  String? _validationError;
  String? _pendingVerificationEmail;
  String? _infoMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _rollController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final nameErr = Validators.requiredField(_nameController.text, 'Full name');
    final emailErr = Validators.email(_emailController.text);
    final rollErr = Validators.requiredField(
      _rollController.text,
      'Roll number',
    );
    final passErr = Validators.password(_passwordController.text);
    final confirmErr = Validators.confirmPassword(
      _confirmController.text,
      _passwordController.text,
    );
    final termsErr = _agreedToTerms
        ? null
        : 'Please accept the Terms of Service.';

    final err =
        nameErr ?? emailErr ?? rollErr ?? passErr ?? confirmErr ?? termsErr;
    if (err != null) {
      setState(() {
        _validationError = err;
        _infoMessage = null;
      });
      return;
    }
    setState(() {
      _validationError = null;
      _infoMessage = null;
      _isSubmitting = true;
    });

    try {
      final result = await ref
          .read(authViewModelProvider.notifier)
          .register(
            fullName: _nameController.text,
            email: _emailController.text,
            rollNumber: _rollController.text,
            password: _passwordController.text,
          );
      if (!mounted) return;
      switch (result) {
        case RegistrationSuccess():
          TextInput.finishAutofillContext();
          // appRouterProvider's refreshListenable automatically redirects
          // from /register to /home once authViewModelProvider emits AsyncData.
          break;
        case RegistrationEmailVerificationRequired(:final email):
          setState(() {
            _pendingVerificationEmail = email;
            _infoMessage =
                'Verification email sent to $email. Please verify your email before logging in.';
          });
        case RegistrationMembershipPending():
          setState(() {
            _infoMessage =
                'Account created, but your class membership is pending approval.';
          });
        case RegistrationProfilePending():
          setState(() {
            _validationError =
                'Account created, but profile setup is still pending. Please try logging in again shortly.';
          });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _validationError = e.toString());
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _resendVerification() async {
    final email = _pendingVerificationEmail;
    if (email == null || _isResending) return;
    setState(() {
      _isResending = true;
      _validationError = null;
    });
    final err = await ref
        .read(authViewModelProvider.notifier)
        .resendVerificationEmail(email);
    if (!mounted) return;
    setState(() {
      _isResending = false;
      if (err != null) {
        _validationError = err;
      } else {
        _infoMessage = 'Verification email resent to $email.';
      }
    });
  }

  (int bars, String label, Color color) _evaluatePasswordStrength(String pass) {
    if (pass.isEmpty) {
      return (0, 'Min 8 characters', AppTheme.border);
    }
    if (pass.length < 8) {
      return (1, 'Weak', const Color(0xFFDC2626));
    }
    final hasLetter = RegExp(r'[A-Za-z]').hasMatch(pass);
    final hasDigit = RegExp(r'\d').hasMatch(pass);
    final hasSpecial = RegExp(r'[^A-Za-z0-9]').hasMatch(pass);
    if (hasLetter && hasDigit && (hasSpecial || pass.length >= 10)) {
      return (3, 'Strong', AppTheme.forestDark);
    }
    if (hasLetter && hasDigit) {
      return (3, 'Strong', AppTheme.forestDark);
    }
    return (2, 'Fair', const Color(0xFFD97706));
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = _isSubmitting;
    final errorMessage = _validationError;
    final (strengthBars, strengthLabel, strengthColor) =
        _evaluatePasswordStrength(_passwordController.text);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: ClassBackButton(
                      onPressed: () => context.go(AppConstants.welcomeRoute),
                    ),
                  ),
                  const ClassBrandHeader(),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'Join your class.',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Create your account to get started.',
                style: TextStyle(fontSize: 15, color: AppTheme.textSecondary),
              ),
              if (_infoMessage != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEBF5EE),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _infoMessage!,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.forestDark,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
              if (_pendingVerificationEmail != null) ...[
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: _isResending ? null : _resendVerification,
                  child: Text(
                    _isResending ? 'Resending...' : 'Resend Verification Email',
                  ),
                ),
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: () => context.go(AppConstants.loginRoute),
                  child: const Text('Return to Login'),
                ),
              ],
              if (errorMessage != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFCEAEA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    errorMessage,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF991B1B),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ClassLabeledField(
                      label: 'Full Name',
                      hint: 'Enter your full name',
                      controller: _nameController,
                      autofillHints: const [AutofillHints.name],
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    ClassLabeledField(
                      label: 'College Email',
                      hint: 'Enter your college email',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    ClassLabeledField(
                      label: 'Roll Number',
                      hint: 'Enter your roll number',
                      controller: _rollController,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    ClassLabeledField(
                      label: 'Password',
                      hint: 'Create a password',
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      autofillHints: const [AutofillHints.newPassword],
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => setState(() {}),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: AppTheme.textSecondary,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: strengthBars >= 1
                            ? strengthColor
                            : AppTheme.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: strengthBars >= 2
                            ? strengthColor
                            : AppTheme.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: strengthBars >= 3
                            ? strengthColor
                            : AppTheme.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    strengthLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: strengthBars > 0
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: strengthBars > 0
                          ? strengthColor
                          : AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ClassLabeledField(
                label: 'Confirm Password',
                hint: 'Re-enter your password',
                controller: _confirmController,
                obscureText: _obscureConfirm,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureConfirm
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: AppTheme.textSecondary,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscureConfirm = !_obscureConfirm;
                    });
                  },
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: _agreedToTerms,
                      activeColor: AppTheme.forestDark,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _agreedToTerms = value ?? false;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        text: 'I agree to the ',
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: AppTheme.textSecondary,
                        ),
                        children: [
                          TextSpan(
                            text: 'Terms of Service',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                              decoration: TextDecoration.underline,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () =>
                                  context.push(AppConstants.termsRoute),
                          ),
                          const TextSpan(text: ' and '),
                          TextSpan(
                            text: 'Privacy Policy',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                              decoration: TextDecoration.underline,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () =>
                                  context.push(AppConstants.privacyRoute),
                          ),
                          const TextSpan(text: '.'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: isLoading ? null : _submit,
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Create Account'),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Already have an account? ',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => context.go(AppConstants.loginRoute),
                    child: const Text(
                      'Log in',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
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
