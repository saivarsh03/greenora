import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/route_names.dart';
import '../../../app/theme/theme.dart';
import '../../../core/widgets/eco_image.dart';
import '../../../data/datasources/gardens_seed_data.dart';
import '../providers/explore_providers.dart';

/// Full-screen detail view for a selected garden, opened from Explore Gardens.
class GardenDetailScreen extends ConsumerWidget {
  const GardenDetailScreen({
    required this.gardenId,
    super.key,
  });

  final String gardenId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final garden = GardensSeedData.findById(gardenId);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;

    if (garden == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Garden Details')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.park_outlined,
                  size: 56,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text('Garden not found', style: textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.md),
                FilledButton(
                  onPressed: () => context.go(RoutePaths.explore),
                  child: const Text('Back to Explore'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final isFavorite = ref.watch(favoriteGardensProvider).contains(garden.id);
    final isJoined = ref.watch(joinedGardensProvider).contains(garden.id);
    final displayedMembers = garden.memberCount + (isJoined ? 1 : 0);

    return Scaffold(
      appBar: AppBar(
        title: Text(garden.name),
        actions: [
          IconButton(
            tooltip: isFavorite
                ? 'Remove from favorites'
                : 'Add to favorites',
            onPressed: () =>
                ref.read(favoriteGardensProvider.notifier).toggle(garden.id),
            icon: Icon(
              isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_outline_rounded,
              color: isFavorite ? colorScheme.primary : null,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: ListView(
            padding: AppSpacing.pageInsets,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: EcoImage(
                  source: garden.imageAsset,
                  borderRadius: AppSpacing.borderRadiusXl,
                  semanticLabel: garden.name,
                  fallbackIcon: garden.category.icon,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Chip(
                    avatar: Icon(garden.category.icon, size: 16),
                    label: Text(garden.category.label),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Chip(
                    avatar: const Icon(
                      Icons.star_rounded,
                      size: 16,
                      color: AppColors.accent,
                    ),
                    label: Text(garden.rating.toStringAsFixed(1)),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(garden.name, style: textTheme.headlineLarge),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 18,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${garden.location} • ${garden.distanceLabel} away',
                    style: textTheme.bodyMedium,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Stats strip
              Row(
                children: [
                  Expanded(
                    child: Card(
                      color: eco.sageSurface,
                      child: Padding(
                        padding: AppSpacing.cardInsets,
                        child: Column(
                          children: [
                            Text(
                              '$displayedMembers',
                              style: textTheme.headlineMedium,
                            ),
                            Text('Members', style: textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Card(
                      color: eco.creamSurface,
                      child: Padding(
                        padding: AppSpacing.cardInsets,
                        child: Column(
                          children: [
                            Text(
                              garden.availablePlots > 0
                                  ? '${garden.availablePlots}'
                                  : 'Full',
                              style: textTheme.headlineMedium,
                            ),
                            Text('Open Plots', style: textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              Text('About this garden', style: textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(garden.description, style: textTheme.bodyLarge),
              const SizedBox(height: AppSpacing.lg),

              Text('Highlights', style: textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final item in garden.highlights) Chip(label: Text(item)),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.schedule_rounded),
                      title: const Text('Opening Hours'),
                      subtitle: Text(garden.openingHours),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.person_outline_rounded),
                      title: const Text('Lead Gardener'),
                      subtitle: Text(garden.leadGardener),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.xs,
            AppSpacing.screenPadding,
            AppSpacing.md,
          ),
          child: FilledButton.icon(
            onPressed: () {
              ref.read(joinedGardensProvider.notifier).toggle(garden.id);
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(
                      isJoined
                          ? 'Left ${garden.name}'
                          : 'Welcome to ${garden.name}!',
                    ),
                  ),
                );
            },
            icon: Icon(
              isJoined ? Icons.check_circle_rounded : Icons.eco_rounded,
            ),
            label: Text(isJoined ? 'Joined Garden' : 'Join Garden'),
          ),
        ),
      ),
    );
  }
}
