/// Shared application-wide constants.
final class AppConstants {
  const AppConstants._();

  static const int defaultPageSize = 20;
  static const int searchDebounceMs = 350;

  // Storage keys
  static const String keyOnboardingComplete = 'onboarding_complete';
  static const String keyThemeMode = 'theme_mode';
  static const String keyAuthToken = 'auth_token';
}
