import 'dart:typed_data';

import 'package:acadex/features/auth/data/auth_repository.dart';
import 'package:acadex/features/auth/model/student_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return SupabaseAuthRepository();
});

class AuthViewModel extends AsyncNotifier<StudentProfile?> {
  @override
  Future<StudentProfile?> build() async {
    return ref.read(authRepositoryProvider).getCurrentProfile();
  }

  Future<bool> signIn({required String email, required String password}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(authRepositoryProvider)
          .signIn(email: email, password: password),
    );
    return !state.hasError && state.value != null;
  }

  Future<RegistrationResult> register({
    required String fullName,
    required String email,
    required String rollNumber,
    required String password,
  }) async {
    final result = await ref
        .read(authRepositoryProvider)
        .register(
          fullName: fullName,
          email: email,
          rollNumber: rollNumber,
          password: password,
        );
    if (result is RegistrationSuccess) {
      state = AsyncData(result.profile);
    }
    return result;
  }

  Future<String?> resendVerificationEmail(String email) async {
    try {
      await ref.read(authRepositoryProvider).resendVerificationEmail(email);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> sendPasswordReset(String email) async {
    try {
      await ref.read(authRepositoryProvider).sendPasswordReset(email);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> updateName(String fullName) async {
    final updated = await ref
        .read(authRepositoryProvider)
        .updateProfileName(fullName);
    state = AsyncData(updated);
  }

  Future<void> uploadAvatar({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final updated = await ref
        .read(authRepositoryProvider)
        .uploadAvatar(bytes: bytes, fileName: fileName);
    state = AsyncData(updated);
  }

  Future<void> removeAvatar() async {
    final updated = await ref.read(authRepositoryProvider).removeAvatar();
    state = AsyncData(updated);
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    state = const AsyncData(null);
  }
}

final authViewModelProvider =
    AsyncNotifierProvider<AuthViewModel, StudentProfile?>(AuthViewModel.new);
