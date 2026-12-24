import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/app_scaffold_shell.dart';
import 'route_names.dart';

/// Provides the application's declarative [GoRouter] instance.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: RoutePaths.home,
    routes: [
      GoRoute(
        path: RoutePaths.home,
        name: RouteNames.home,
        builder: (context, state) => const AppScaffoldShell(),
      ),
      // Feature routes (onboarding, auth, catalog, cart, profile, notifications)
      // will be registered here once requirements are approved.
    ],
  );
});
