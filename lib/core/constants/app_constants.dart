/// Application-wide constants and route paths for Acadex.
abstract final class AppConstants {
  static const String appName = 'Class';

  // Authentication routes
  static const String welcomeRoute = '/welcome';
  static const String loginRoute = '/login';
  static const String registerRoute = '/register';
  static const String forgotPasswordRoute = '/forgot-password';

  // Main shell tab routes
  static const String homeRoute = '/';
  static const String assignmentsRoute = '/assignments';
  static const String notesRoute = '/notes';
  static const String notificationsRoute = '/notifications';
  static const String profileRoute = '/profile';

  // Detail & creation routes
  static const String postAnnouncementRoute = '/post-announcement';
  static const String assignmentDetailsRoute = '/assignments/details/:id';
  static const String createAssignmentRoute = '/assignments/create';
  static const String noteDetailsRoute = '/notes/details/:id';
  static const String uploadNotesRoute = '/notes/upload';
  static const String settingsRoute = '/settings';
  static const String aboutClassRoute = '/about-class';
  static const String personalInfoRoute = '/profile/personal-information';
  static const String accountSecurityRoute = '/profile/account-security';
  static const String notificationPrefsRoute = '/profile/notification-preferences';
  static const String termsRoute = '/legal/terms';
  static const String privacyRoute = '/legal/privacy';

  static String assignmentDetailsPath(String id) => '/assignments/details/$id';
  static String noteDetailsPath(String id) => '/notes/details/$id';
}
