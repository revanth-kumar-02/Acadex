import 'package:acadex/core/config/supabase_config.dart';
import 'package:acadex/core/constants/app_constants.dart';
import 'package:acadex/core/widgets/app_shell.dart';
import 'package:acadex/features/auth/viewmodel/auth_view_model.dart';
import 'package:acadex/features/assignments/view/assignment_details_screen.dart';
import 'package:acadex/features/assignments/view/assignments_screen.dart';
import 'package:acadex/features/assignments/view/create_assignment_screen.dart';
import 'package:acadex/features/auth/view/forgot_password_screen.dart';
import 'package:acadex/features/auth/view/login_screen.dart';
import 'package:acadex/features/auth/view/register_screen.dart';
import 'package:acadex/features/auth/view/welcome_screen.dart';
import 'package:acadex/features/home/view/home_screen.dart';
import 'package:acadex/features/home/view/post_announcement_screen.dart';
import 'package:acadex/features/notes/view/note_details_screen.dart';
import 'package:acadex/features/notes/view/notes_screen.dart';
import 'package:acadex/features/notes/view/upload_notes_screen.dart';
import 'package:acadex/features/notifications/view/notifications_screen.dart';
import 'package:acadex/features/profile/view/about_class_screen.dart';
import 'package:acadex/features/profile/view/account_security_screen.dart';
import 'package:acadex/features/profile/view/legal_screen.dart';
import 'package:acadex/features/profile/view/notification_preferences_screen.dart';
import 'package:acadex/features/profile/view/personal_information_screen.dart';
import 'package:acadex/features/profile/view/profile_screen.dart';
import 'package:acadex/features/profile/view/settings_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Notifies GoRouter to re-evaluate redirects without recreating the router.
class _AuthRouterRefreshNotifier extends ChangeNotifier {
  _AuthRouterRefreshNotifier(Ref ref) {
    ref.listen<AsyncValue<dynamic>>(authViewModelProvider, (prev, next) {
      if (kDebugMode) {
        debugPrint(
          '[AuthRouter] authState changed: '
          'loading=${next.isLoading} hasValue=${next.value != null} hasError=${next.hasError}',
        );
      }
      notifyListeners();
    });
  }
}

/// Centralized router provider wiring all 15 Acadex screens.
final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _AuthRouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: AppConstants.homeRoute,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authViewModelProvider);
      final location = state.matchedLocation;

      if (!SupabaseConfig.isConfigured || authState.isLoading) {
        if (kDebugMode) {
          debugPrint(
            '[AuthRouter] redirect skipped (configured=${SupabaseConfig.isConfigured}, '
            'loading=${authState.isLoading}, location=$location)',
          );
        }
        return null;
      }

      final isAuthenticated = authState.value != null;
      final isAuthRoute =
          location == AppConstants.welcomeRoute ||
          location == AppConstants.loginRoute ||
          location == AppConstants.registerRoute ||
          location == AppConstants.forgotPasswordRoute;

      if (!isAuthenticated &&
          !isAuthRoute &&
          location != AppConstants.termsRoute &&
          location != AppConstants.privacyRoute) {
        if (kDebugMode) {
          debugPrint('[AuthRouter] redirect: $location -> ${AppConstants.welcomeRoute} (unauthenticated)');
        }
        return AppConstants.welcomeRoute;
      }
      if (isAuthenticated && isAuthRoute) {
        if (kDebugMode) {
          debugPrint('[AuthRouter] redirect: $location -> ${AppConstants.homeRoute} (authenticated)');
        }
        return AppConstants.homeRoute;
      }
      if (kDebugMode) {
        debugPrint('[AuthRouter] redirect: stay on $location (authenticated=$isAuthenticated)');
      }
      return null;
    },
    routes: [
      // Authentication routes
      GoRoute(
        path: AppConstants.welcomeRoute,
        name: 'welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppConstants.loginRoute,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppConstants.registerRoute,
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppConstants.forgotPasswordRoute,
        name: 'forgotPassword',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),

      // Main 5-tab navigation shell
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppConstants.homeRoute,
                name: 'home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppConstants.assignmentsRoute,
                name: 'assignments',
                builder: (context, state) => const AssignmentsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppConstants.notesRoute,
                name: 'notes',
                builder: (context, state) => const NotesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppConstants.notificationsRoute,
                name: 'notifications',
                builder: (context, state) => const NotificationsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppConstants.profileRoute,
                name: 'profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      // Detail & creation routes
      GoRoute(
        path: AppConstants.postAnnouncementRoute,
        name: 'postAnnouncement',
        builder: (context, state) => const PostAnnouncementScreen(),
      ),
      GoRoute(
        path: AppConstants.assignmentDetailsRoute,
        name: 'assignmentDetails',
        builder: (context, state) => AssignmentDetailsScreen(
          assignmentId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: AppConstants.createAssignmentRoute,
        name: 'createAssignment',
        builder: (context, state) => const CreateAssignmentScreen(),
      ),
      GoRoute(
        path: AppConstants.noteDetailsRoute,
        name: 'noteDetails',
        builder: (context, state) =>
            NoteDetailsScreen(noteId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppConstants.uploadNotesRoute,
        name: 'uploadNotes',
        builder: (context, state) => const UploadNotesScreen(),
      ),
      GoRoute(
        path: AppConstants.settingsRoute,
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppConstants.aboutClassRoute,
        name: 'aboutClass',
        builder: (context, state) => const AboutClassScreen(),
      ),
      GoRoute(
        path: AppConstants.personalInfoRoute,
        name: 'personalInformation',
        builder: (context, state) => const PersonalInformationScreen(),
      ),
      GoRoute(
        path: AppConstants.accountSecurityRoute,
        name: 'accountSecurity',
        builder: (context, state) => const AccountSecurityScreen(),
      ),
      GoRoute(
        path: AppConstants.notificationPrefsRoute,
        name: 'notificationPreferences',
        builder: (context, state) => const NotificationPreferencesScreen(),
      ),
      GoRoute(
        path: AppConstants.termsRoute,
        name: 'terms',
        builder: (context, state) =>
            const LegalScreen(type: LegalDocumentType.terms),
      ),
      GoRoute(
        path: AppConstants.privacyRoute,
        name: 'privacy',
        builder: (context, state) =>
            const LegalScreen(type: LegalDocumentType.privacy),
      ),
    ],
  );
});
