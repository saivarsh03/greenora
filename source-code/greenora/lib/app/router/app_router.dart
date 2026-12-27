import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/app_scaffold_shell.dart';
import '../../core/widgets/eco_state_views.dart';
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

/// Builds a smooth fade-and-rise route transition for pushed screens.
CustomTransitionPage<void> _buildFadeSlidePage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 240),
    reverseTransitionDuration: const Duration(milliseconds: 190),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.035),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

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
        pageBuilder: (context, state) {
          final q = state.uri.queryParameters['q'] ?? '';
          return _buildFadeSlidePage(
            state: state,
            child: UnifiedSearchScreen(initialQuery: q),
          );
        },
      ),
      GoRoute(
        path: RoutePaths.notifications,
        name: RouteNames.notifications,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => _buildFadeSlidePage(
          state: state,
          child: const NotificationsScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.tasks,
        name: RouteNames.tasks,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => _buildFadeSlidePage(
          state: state,
          child: const TaskManagerScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.progress,
        name: RouteNames.progress,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => _buildFadeSlidePage(
          state: state,
          child: const MyProgressScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.events,
        name: RouteNames.events,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => _buildFadeSlidePage(
          state: state,
          child: const EventsScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.topicDetail,
        name: RouteNames.topicDetail,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final topicId = state.pathParameters['topicId'] ?? '';
          return _buildFadeSlidePage(
            state: state,
            child: TopicDetailScreen(topicId: topicId),
          );
        },
      ),
      GoRoute(
        path: RoutePaths.gardenMap,
        name: RouteNames.gardenMap,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final gardenId = state.uri.queryParameters['gardenId'];
          return _buildFadeSlidePage(
            state: state,
            child: GardenMapScreen(initialGardenId: gardenId),
          );
        },
      ),
      GoRoute(
        path: RoutePaths.gardenDetail,
        name: RouteNames.gardenDetail,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final gardenId = state.pathParameters['gardenId'] ?? '';
          return _buildFadeSlidePage(
            state: state,
            child: GardenDetailScreen(gardenId: gardenId),
          );
        },
      ),
    ],
    errorBuilder: (context, state) {
      return Scaffold(
        appBar: AppBar(title: const Text('Not Found')),
        body: EcoErrorState(
          icon: Icons.eco_outlined,
          title: 'Page not found',
          message:
              'We could not find "${state.uri}". Return home to continue exploring Greenora.',
          actionLabel: 'Back to Home',
          actionIcon: Icons.home_rounded,
          onAction: () => context.go(RoutePaths.home),
        ),
      );
    },
  );
});
