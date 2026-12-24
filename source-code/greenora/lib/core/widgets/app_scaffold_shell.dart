import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/theme.dart';
import '../constants/app_strings.dart';

/// Metadata for a primary destination in the bottom [NavigationBar].
final class _NavDestination {
  const _NavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.tooltip,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String tooltip;
}

/// Persistent Material 3 navigation shell hosting Greenora's five primary tabs.
///
/// Wraps a [StatefulNavigationShell] (`StatefulShellRoute.indexedStack`) so each
/// tab preserves its own scroll offset, widget state, and nested navigation stack.
class AppScaffoldShell extends StatelessWidget {
  const AppScaffoldShell({
    required this.navigationShell,
    super.key,
  });

  final StatefulNavigationShell navigationShell;

  static const List<_NavDestination> _destinations = [
    _NavDestination(
      label: AppStrings.navHome,
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
      tooltip: 'Home dashboard',
    ),
    _NavDestination(
      label: AppStrings.navExplore,
      icon: Icons.explore_outlined,
      selectedIcon: Icons.explore_rounded,
      tooltip: 'Explore eco products and hubs',
    ),
    _NavDestination(
      label: AppStrings.navCommunity,
      icon: Icons.groups_outlined,
      selectedIcon: Icons.groups_rounded,
      tooltip: 'Eco community updates',
    ),
    _NavDestination(
      label: AppStrings.navLearn,
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book_rounded,
      tooltip: 'Sustainability guides and tips',
    ),
    _NavDestination(
      label: AppStrings.navProfile,
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
      tooltip: 'Your profile and impact',
    ),
  ];

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      // Re-tapping the currently selected tab pops back to that branch's root.
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final eco = context.ecoColors;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: eco.cardBorder, width: 0.75),
          ),
        ),
        child: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: _onDestinationSelected,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          animationDuration: const Duration(milliseconds: 280),
          destinations: [
            for (final dest in _destinations)
              NavigationDestination(
                icon: Icon(dest.icon),
                selectedIcon: Icon(dest.selectedIcon),
                label: dest.label,
                tooltip: dest.tooltip,
              ),
          ],
        ),
      ),
    );
  }
}
