import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/route_names.dart';
import '../../../app/theme/theme.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/widgets/eco_image.dart';
import '../../progress/providers/progress_providers.dart';

/// Profile screen — Tab 5 of the primary navigation shell.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;
    final progress = ref.watch(myProgressProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: ListView(
            padding: AppSpacing.pageInsets,
            children: [
              Card(
                color: eco.sageSurface,
                child: Column(
                  children: [
                    const SizedBox(
                      height: 112,
                      width: double.infinity,
                      child: EcoImage(
                        source: AppAssets.gardenCommunity,
                        semanticLabel: 'Greenora community garden banner',
                        fallbackIcon: Icons.park_outlined,
                      ),
                    ),
                    Padding(
                      padding: AppSpacing.cardInsets,
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: colorScheme.primary,
                            child: Icon(
                              Icons.person_rounded,
                              size: AppSpacing.iconLg,
                              color: colorScheme.onPrimary,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Greenora Member',
                                  style: textTheme.titleLarge,
                                ),
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  'Eco Explorer • ${progress.overallPercentage}% overall progress',
                                  style: textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.insights_rounded),
                      title: const Text('My Progress'),
                      subtitle: Text(
                        '${progress.completedTasks} tasks • ${progress.unlockedAchievements} badges',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.pushNamed(RouteNames.progress),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.checklist_rounded),
                      title: const Text('My Gardening Tasks'),
                      subtitle: const Text('Add, edit, and track personal tasks'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.pushNamed(RouteNames.tasks),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.event_available_rounded),
                      title: const Text('Activities & Events'),
                      subtitle: Text(
                        '${progress.registeredActivities} registered',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.pushNamed(RouteNames.events),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.bookmark_outline_rounded),
                      title: const Text('Saved Guides'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.go(RoutePaths.learn),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.favorite_outline_rounded),
                      title: const Text('Favorite Eco Hubs'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.go(RoutePaths.explore),
                    ),
                    const Divider(),
                    const ListTile(
                      leading: Icon(Icons.palette_outlined),
                      title: Text('Appearance'),
                      subtitle: Text('System theme'),
                      trailing: Icon(Icons.chevron_right_rounded),
                    ),
                    const Divider(),
                    const ListTile(
                      leading: Icon(Icons.settings_outlined),
                      title: Text('Settings'),
                      trailing: Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
