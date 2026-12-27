import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/app_scaffold_shell.dart';
import '../../features/community/screens/community_screen.dart';
import '../../features/events/screens/events_screen.dart';
import '../../features/explore/screens/explore_screen.dart';
import '../../features/explore/screens/garden_detail_screen.dart';
import '../../features/explore/screens/garden_map_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/learn/screens/learn_screen.dart';
import '../../features/learn/screens/topic_detail_screen.dart';
import '../../features/notifications/screens/notifications_screen.dart';
import '../../features/progress/screens/my_progress_screen.dart';
import '../../features/search/screens/unified_search_screen.dart';
import '../../features/tasks/screens/task_manager_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import 'route_names.dart';

/// Provides the application's declarative [GoRouter] instance.
///
/// Uses [StatefulShellRoute.indexedStack] to preserve each tab's navigation
/// stack, scroll position, and local widget state across tab switches.
final appRouterProvider = Provider<GoRouter>((ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  final homeBranchKey = GlobalKey<NavigatorState>(debugLabel: 'homeBranch');
  final exploreBranchKey = GlobalKey<NavigatorState>(
    debugLabel: 'exploreBranch',
  );
  final communityBranchKey = GlobalKey<NavigatorState>(
    debugLabel: 'communityBranch',
  );
  final learnBranchKey = GlobalKey<NavigatorState>(debugLabel: 'learnBranch');
  final profileBranchKey = GlobalKey<NavigatorState>(
    debugLabel: 'profileBranch',
  );

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: RoutePaths.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppScaffoldShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            navigatorKey: homeBranchKey,
            routes: [
              GoRoute(
                path: RoutePaths.home,
                name: RouteNames.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: exploreBranchKey,
            routes: [
              GoRoute(
                path: RoutePaths.explore,
                name: RouteNames.explore,
                builder: (context, state) => const ExploreScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: communityBranchKey,
            routes: [
              GoRoute(
                path: RoutePaths.community,
                name: RouteNames.community,
                builder: (context, state) => const CommunityScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: learnBranchKey,
            routes: [
              GoRoute(
                path: RoutePaths.learn,
                name: RouteNames.learn,
                builder: (context, state) => const LearnScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: profileBranchKey,
            routes: [
              GoRoute(
                path: RoutePaths.profile,
                name: RouteNames.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: RoutePaths.search,
        name: RouteNames.search,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final q = state.uri.queryParameters['q'] ?? '';
          return UnifiedSearchScreen(initialQuery: q);
        },
      ),
      GoRoute(
        path: RoutePaths.notifications,
        name: RouteNames.notifications,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: RoutePaths.tasks,
        name: RouteNames.tasks,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const TaskManagerScreen(),
      ),
      GoRoute(
        path: RoutePaths.progress,
        name: RouteNames.progress,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const MyProgressScreen(),
      ),
      GoRoute(
        path: RoutePaths.events,
        name: RouteNames.events,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const EventsScreen(),
      ),
      GoRoute(
        path: RoutePaths.topicDetail,
        name: RouteNames.topicDetail,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final topicId = state.pathParameters['topicId'] ?? '';
          return TopicDetailScreen(topicId: topicId);
        },
      ),
      GoRoute(
        path: RoutePaths.gardenMap,
        name: RouteNames.gardenMap,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final gardenId = state.uri.queryParameters['gardenId'];
          return GardenMapScreen(initialGardenId: gardenId);
        },
      ),
      GoRoute(
        path: RoutePaths.gardenDetail,
        name: RouteNames.gardenDetail,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final gardenId = state.pathParameters['gardenId'] ?? '';
          return GardenDetailScreen(gardenId: gardenId);
        },
      ),
    ],
    errorBuilder: (context, state) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.eco_outlined, size: 56),
                const SizedBox(height: 12),
                Text(
                  'Page not found',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  state.uri.toString(),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => context.go(RoutePaths.home),
                  icon: const Icon(Icons.home_rounded),
                  label: const Text('Back to Home'),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
});
