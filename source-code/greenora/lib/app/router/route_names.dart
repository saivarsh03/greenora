/// Typed route paths and names for declarative navigation.
final class RouteNames {
  const RouteNames._();

  // Primary bottom navigation tabs
  static const String home = 'home';
  static const String explore = 'explore';
  static const String gardenMap = 'garden-map';
  static const String gardenDetail = 'garden-detail';
  static const String community = 'community';
  static const String learn = 'learn';
  static const String topicDetail = 'topic-detail';
  static const String events = 'events';
  static const String progress = 'progress';
  static const String tasks = 'tasks';
  static const String search = 'search';
  static const String profile = 'profile';

  // Additional feature routes
  static const String onboarding = 'onboarding';
  static const String signIn = 'sign-in';
  static const String signUp = 'sign-up';
  static const String catalog = 'catalog';
  static const String cart = 'cart';
  static const String notifications = 'notifications';
}

final class RoutePaths {
  const RoutePaths._();

  // Primary bottom navigation tabs
  static const String home = '/';
  static const String explore = '/explore';
  static const String gardenMap = '/explore/map';
  static const String gardenDetail = '/explore/:gardenId';
  static const String community = '/community';
  static const String learn = '/learn';
  static const String topicDetail = '/learn/:topicId';
  static const String events = '/events';
  static const String progress = '/progress';
  static const String tasks = '/tasks';
  static const String search = '/search';
  static const String profile = '/profile';

  // Additional feature routes
  static const String onboarding = '/onboarding';
  static const String signIn = '/auth/sign-in';
  static const String signUp = '/auth/sign-up';
  static const String catalog = '/catalog';
  static const String cart = '/cart';
  static const String notifications = '/notifications';
}
