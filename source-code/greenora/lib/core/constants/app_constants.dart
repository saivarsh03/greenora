/// Shared application-wide constants.
final class AppConstants {
  const AppConstants._();

  static const int defaultPageSize = 20;
  static const int searchDebounceMs = 350;

  // Storage keys
  static const String keyOnboardingComplete = 'onboarding_complete';
  static const String keyThemeMode = 'theme_mode';
  static const String keyAuthToken = 'auth_token';
  static const String keyCommunityLikedIds = 'community_liked_ids';
  static const String keyCommunityBookmarkedIds = 'community_bookmarked_ids';
  static const String keyCommunityUserComments = 'community_user_comments';
  static const String keyCommunityUserPosts = 'community_user_posts';
  static const String keyLearnBookmarkedIds = 'learn_bookmarked_ids';
  static const String keyLearnCompletedIds = 'learn_completed_ids';
  static const String keyLearnCompletedSteps = 'learn_completed_steps';
  static const String keyEventsRsvpIds = 'events_rsvp_ids';
  static const String keyEventsRegistrations = 'events_registrations';
  static const String keyCompletedGardeningTasks = 'completed_gardening_tasks';
  static const String keyPersonalTasks = 'personal_gardening_tasks';
  static const String keyUserProfile = 'greenora_user_profile';
}
