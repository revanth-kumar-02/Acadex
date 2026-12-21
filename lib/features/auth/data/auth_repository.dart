import 'package:acadex/core/config/supabase_config.dart';
import 'package:acadex/core/errors/app_exception.dart';
import 'package:acadex/features/auth/model/student_profile.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Outcome of a student registration attempt.
sealed class RegistrationResult {
  const RegistrationResult();
}

final class RegistrationSuccess extends RegistrationResult {
  const RegistrationSuccess(this.profile);
  final StudentProfile profile;
}

final class RegistrationEmailVerificationRequired extends RegistrationResult {
  const RegistrationEmailVerificationRequired(this.email);
  final String email;
}

final class RegistrationMembershipPending extends RegistrationResult {
  const RegistrationMembershipPending(this.profile);
  final StudentProfile profile;
}

final class RegistrationProfilePending extends RegistrationResult {
  const RegistrationProfilePending(this.email);
  final String email;
}

abstract interface class AuthRepository {
  Future<StudentProfile?> getCurrentProfile();
  Future<StudentProfile> signIn({
    required String email,
    required String password,
  });
  Future<RegistrationResult> register({
    required String fullName,
    required String email,
    required String rollNumber,
    required String password,
  });
  Future<void> resendVerificationEmail(String email);
  Future<void> sendPasswordReset(String email);
  Future<StudentProfile> updateProfileName(String fullName);
  Future<StudentProfile> uploadAvatar({
    required Uint8List bytes,
    required String fileName,
  });
  Future<StudentProfile> removeAvatar();
  Future<void> signOut();
}

class SupabaseAuthRepository implements AuthRepository {
  SupabaseClient get _client {
    if (!SupabaseConfig.isConfigured) {
      throw const AppException(
        'Supabase is not configured yet. Provide SUPABASE_URL and SUPABASE_ANON_KEY.',
      );
    }
    return Supabase.instance.client;
  }

  @override
  Future<StudentProfile?> getCurrentProfile() async {
    if (!SupabaseConfig.isConfigured) return null;
    final user = _client.auth.currentUser;
    if (user == null) return null;
    return _fetchProfile(user.id);
  }

  @override
  Future<StudentProfile> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      final user = response.user;
      if (user == null) {
        throw const AppException('Unable to sign in. Please try again.');
      }
      final profile = await _fetchProfile(user.id);
      if (profile == null || !profile.isApproved) {
        await _client.auth.signOut();
        throw const AppException(
          'Your account is not approved for this class.',
        );
      }
      return profile;
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<RegistrationResult> register({
    required String fullName,
    required String email,
    required String rollNumber,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    if (kDebugMode) {
      debugPrint('[Auth] register started for $trimmedEmail');
    }
    try {
      final response = await _client.auth.signUp(
        email: trimmedEmail,
        password: password,
        data: {'full_name': fullName.trim(), 'roll_number': rollNumber.trim()},
      );
      final user = response.user;
      final hasSession = response.session != null;
      if (kDebugMode) {
        debugPrint(
          '[Auth] signUp response received: '
          'userCreated=${user != null} hasSession=$hasSession '
          'emailConfirmed=${user?.emailConfirmedAt != null}',
        );
      }
      if (user == null) {
        throw const AppException('Registration failed. Please try again.');
      }
      if (!hasSession) {
        if (kDebugMode) {
          debugPrint('[Auth] email verification required for $trimmedEmail');
        }
        return RegistrationEmailVerificationRequired(trimmedEmail);
      }
      final profile = await _fetchProfile(user.id);
      if (kDebugMode) {
        debugPrint(
          '[Auth] profile lookup after signup: '
          'found=${profile != null} approved=${profile?.isApproved ?? false}',
        );
      }
      if (profile == null) {
        return RegistrationProfilePending(trimmedEmail);
      }
      if (!profile.isApproved) {
        return RegistrationMembershipPending(profile);
      }
      return RegistrationSuccess(profile);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[Auth] register failed: ${e.runtimeType}');
      }
      throw AppException.from(e);
    }
  }

  @override
  Future<void> resendVerificationEmail(String email) async {
    try {
      await _client.auth.resend(type: OtpType.signup, email: email.trim());
      if (kDebugMode) {
        debugPrint('[Auth] verification email resent');
      }
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email.trim());
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<StudentProfile> updateProfileName(String fullName) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw const AppException('Session expired. Please log in again.');
      }
      await _client
          .from('profiles')
          .update({'full_name': fullName.trim()})
          .eq('id', user.id);
      final updated = await _fetchProfile(user.id);
      if (updated == null) {
        throw const AppException('Unable to reload profile.');
      }
      return updated;
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<StudentProfile> uploadAvatar({
    required Uint8List bytes,
    required String fileName,
  }) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw const AppException('Session expired. Please log in again.');
      }
      final ext = fileName.split('.').last.toLowerCase();
      final path = '${user.id}/avatar.$ext';
      await _client.storage
          .from('avatars')
          .uploadBinary(
            path,
            bytes,
            fileOptions: const FileOptions(upsert: true),
          );
      final publicUrl =
          '${_client.storage.from('avatars').getPublicUrl(path)}?t=${DateTime.now().millisecondsSinceEpoch}';
      await _client
          .from('profiles')
          .update({'avatar_url': publicUrl})
          .eq('id', user.id);
      final updated = await _fetchProfile(user.id);
      if (updated == null) {
        throw const AppException('Unable to reload profile.');
      }
      return updated;
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<StudentProfile> removeAvatar() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw const AppException('Session expired. Please log in again.');
      }
      await _client
          .from('profiles')
          .update({'avatar_url': null})
          .eq('id', user.id);
      final updated = await _fetchProfile(user.id);
      if (updated == null) {
        throw const AppException('Unable to reload profile.');
      }
      return updated;
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<void> signOut() async {
    if (!SupabaseConfig.isConfigured) return;
    await _client.auth.signOut();
  }

  Future<StudentProfile?> _fetchProfile(String userId) async {
    final profileData = await _client
        .from('profiles')
        .select('*, classes(name, semester)')
        .eq('id', userId)
        .maybeSingle();
    if (profileData == null) return null;

    final membershipData = await _client
        .from('class_memberships')
        .select('role, status')
        .eq('user_id', userId)
        .maybeSingle();

    final merged = Map<String, dynamic>.from(profileData);
    if (membershipData != null) {
      merged['class_memberships'] = [membershipData];
    }
    return StudentProfile.fromJson(merged);
  }
}
