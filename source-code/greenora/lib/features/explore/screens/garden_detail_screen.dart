import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/route_names.dart';
import '../../../app/theme/theme.dart';
import '../../../core/widgets/eco_feedback.dart';
import '../../../core/widgets/eco_image.dart';
import '../../../core/widgets/eco_state_views.dart';
import '../../../data/datasources/gardens_seed_data.dart';
import '../../../data/models/garden.dart';
import '../providers/explore_providers.dart';
import '../widgets/garden_image_gallery.dart';
import '../widgets/garden_map_preview_card.dart';

/// Detailed Garden view featuring a large cover photo, swipeable image gallery,
/// facilities, activities, community members, map preview with directions, and
/// Join / Leave Garden toggle.
class GardenDetailScreen extends ConsumerWidget {
  const GardenDetailScreen({
    required this.gardenId,
    super.key,
  });

  final String gardenId;

  Future<void> _confirmLeaveGarden(
    BuildContext context,
    WidgetRef ref,
    Garden garden,
  ) async {
    final shouldLeave = await EcoFeedback.confirm(
      context,
      title: 'Leave garden?',
      message:
          'You can rejoin ${garden.name} anytime to keep attending activities.',
      confirmLabel: 'Leave',
      isDestructive: true,
      icon: Icons.logout_rounded,
    );
    if (shouldLeave && context.mounted) {
      ref.read(joinedGardensProvider.notifier).toggle(garden.id);
      EcoFeedback.showInfo(context, 'Left ${garden.name}');
    }
  }

  void _showMembersSheet(
    BuildContext context,
    Garden garden,
    int displayedMembers,
    bool isJoined,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final textTheme = Theme.of(sheetContext).textTheme;
        final colorScheme = Theme.of(sheetContext).colorScheme;

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Community Members ($displayedMembers)',
                  style: textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                if (isJoined)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: colorScheme.primary,
                      child: Icon(
                        Icons.person_rounded,
                        color: colorScheme.onPrimary,
                      ),
                    ),
                    title: const Text('You (Greenora Member)'),
                    subtitle: const Text('Active Member • Joined today'),
                  ),
                for (final member in garden.members)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: member.isLead
                          ? colorScheme.primary
                          : colorScheme.secondaryContainer,
                      child: Text(
                        member.initials,
                        style: textTheme.labelMedium?.copyWith(
                          color: member.isLead
                              ? colorScheme.onPrimary
                              : colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                    title: Text(member.name),
                    subtitle: Text(
                      '${member.role} • Since ${member.joinedSince}',
                    ),
                    trailing: member.isLead
                        ? Chip(
                            label: Text(
                              'Lead',
                              style: textTheme.labelSmall?.copyWith(
                                color: colorScheme.primary,
                              ),
                            ),
                          )
                        : null,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final garden = GardensSeedData.findById(gardenId);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;

    if (garden == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Garden Details')),
        body: EcoErrorState(
          icon: Icons.park_outlined,
          title: 'Garden not found',
          message:
              'This garden may have been removed or the link is no longer valid.',
          actionLabel: 'Back to Explore',
          actionIcon: Icons.explore_rounded,
          onAction: () => context.go(RoutePaths.explore),
        ),
      );
    }

    final isFavorite = ref.watch(favoriteGardensProvider).contains(garden.id);
    final isJoined = ref.watch(joinedGardensProvider).contains(garden.id);
    final displayedMembers = garden.memberCount + (isJoined ? 1 : 0);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: AppColors.primaryDark,
            foregroundColor: AppColors.white,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: Material(
                color: AppColors.primaryDark.withValues(alpha: 0.6),
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: IconButton(
                  tooltip: 'Back',
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.white,
                  ),
                  onPressed: () => context.pop(),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: Material(
                  color: AppColors.white.withValues(alpha: 0.92),
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: IconButton(
                    tooltip: isFavorite
                        ? 'Remove from favorites'
                        : 'Add to favorites',
                    onPressed: () {
                      final wasFav = isFavorite;
                      ref
                          .read(favoriteGardensProvider.notifier)
                          .toggle(garden.id);
                      if (wasFav) {
                        EcoFeedback.showInfo(
                          context,
                          'Removed ${garden.name} from favorites',
                        );
                      } else {
                        EcoFeedback.showSuccess(
                          context,
                          'Added ${garden.name} to favorites',
                        );
                      }
                    },
                    icon: Icon(
                      isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_outline_rounded,
                      color: isFavorite
                          ? AppColors.primary
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  EcoImage(
                    source: garden.imageAsset,
                    semanticLabel: garden.name,
                    fallbackIcon: garden.category.icon,
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0.0, 0.45, 1.0],
                        colors: [
                          Color(0x55000000),
                          Color(0x18000000),
                          Color(0xCC0D1F15),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: AppSpacing.screenPadding,
                    right: AppSpacing.screenPadding,
                    bottom: AppSpacing.md,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.xxs,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.cream.withValues(alpha: 0.94),
                                borderRadius: AppSpacing.borderRadiusPill,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    garden.category.icon,
                                    size: 13,
                                    color: AppColors.primaryDark,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    garden.category.label,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: AppColors.primaryDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xs + 2,
                                vertical: AppSpacing.xxs,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryDark.withValues(
                                  alpha: 0.85,
                                ),
                                borderRadius: AppSpacing.borderRadiusPill,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 14,
                                    color: AppColors.warningDark,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    garden.rating.toStringAsFixed(1),
                                    style: textTheme.labelSmall?.copyWith(
                                      color: AppColors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          garden.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.headlineMedium?.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 15,
                              color: AppColors.cream,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                '${garden.location} • ${garden.distanceLabel}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.cream,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.maxContentWidth,
                ),
                child: Padding(
                  padding: AppSpacing.pageInsets,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Quick metrics strip
                      Row(
                        children: [
                          Expanded(
                            child: Card(
                              color: eco.sageSurface,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: AppSpacing.md,
                                ),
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
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: AppSpacing.md,
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      garden.availablePlots > 0
                                          ? '${garden.availablePlots}'
                                          : 'Full',
                                      style: textTheme.headlineMedium,
                                    ),
                                    Text(
                                      'Open Plots',
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // About
                      Text('About this garden', style: textTheme.titleLarge),
                      const SizedBox(height: AppSpacing.xs),
                      Text(garden.description, style: textTheme.bodyLarge),
                      const SizedBox(height: AppSpacing.xs),
                      Text(garden.openingHours, style: textTheme.bodySmall),
                      const SizedBox(height: AppSpacing.lg),

                      // Image Gallery
                      Text('Image Gallery', style: textTheme.titleLarge),
                      const SizedBox(height: AppSpacing.sm),
                      GardenImageGallery(
                        images: garden.galleryAssets,
                        gardenName: garden.name,
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Garden Facilities
                      Text('Garden Facilities', style: textTheme.titleLarge),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final facility in garden.facilities)
                            Chip(
                              avatar: Icon(facility.icon, size: 16),
                              label: Text(facility.label),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Available Activities
                      Text('Available Activities', style: textTheme.titleLarge),
                      const SizedBox(height: AppSpacing.sm),
                      for (var i = 0; i < garden.activities.length; i++) ...[
                        Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: colorScheme.secondaryContainer,
                              child: Icon(
                                garden.activities[i].icon,
                                color: colorScheme.primary,
                                size: AppSpacing.iconSm,
                              ),
                            ),
                            title: Text(
                              garden.activities[i].title,
                              style: textTheme.titleMedium,
                            ),
                            subtitle: Text(
                              garden.activities[i].schedule,
                              style: textTheme.bodyMedium,
                            ),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xs + 2,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: eco.sageSurface,
                                borderRadius: AppSpacing.borderRadiusPill,
                              ),
                              child: Text(
                                garden.activities[i].level,
                                style: textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSecondaryContainer,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (i != garden.activities.length - 1)
                          const SizedBox(height: AppSpacing.xs + 2),
                      ],
                      const SizedBox(height: AppSpacing.lg),

                      // Community Members
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Community Members',
                              style: textTheme.titleLarge,
                            ),
                          ),
                          TextButton(
                            onPressed: () => _showMembersSheet(
                              context,
                              garden,
                              displayedMembers,
                              isJoined,
                            ),
                            child: const Text('See all'),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Card(
                        child: InkWell(
                          onTap: () => _showMembersSheet(
                            context,
                            garden,
                            displayedMembers,
                            isJoined,
                          ),
                          child: Padding(
                            padding: AppSpacing.cardInsets,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: AppSpacing.xs,
                                  runSpacing: AppSpacing.xs,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    for (final member in garden.members)
                                      CircleAvatar(
                                        radius: 20,
                                        backgroundColor: member.isLead
                                            ? colorScheme.primary
                                            : colorScheme.secondaryContainer,
                                        child: Text(
                                          member.initials,
                                          style: textTheme.labelMedium
                                              ?.copyWith(
                                                color: member.isLead
                                                    ? colorScheme.onPrimary
                                                    : colorScheme
                                                          .onSecondaryContainer,
                                              ),
                                        ),
                                      ),
                                    if (isJoined)
                                      CircleAvatar(
                                        radius: 20,
                                        backgroundColor: eco.success,
                                        child: const Text(
                                          'YOU',
                                          style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.white,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  'Led by ${garden.leadGardener} • $displayedMembers active members',
                                  style: textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Map Preview & Directions
                      Text('Location & Map', style: textTheme.titleLarge),
                      const SizedBox(height: AppSpacing.sm),
                      GardenMapPreviewCard(garden: garden),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            border: Border(
              top: BorderSide(color: eco.cardBorder, width: 0.75),
            ),
          ),
          child: Align(
            alignment: Alignment.center,
            heightFactor: 1.0,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.maxContentWidth,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenPadding,
                  AppSpacing.sm,
                  AppSpacing.screenPadding,
                  AppSpacing.md,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: isJoined
                      ? OutlinedButton.icon(
                          onPressed: () =>
                              _confirmLeaveGarden(context, ref, garden),
                          icon: const Icon(Icons.logout_rounded),
                          label: const Text('Leave Garden'),
                        )
                      : FilledButton.icon(
                          onPressed: () {
                            ref
                                .read(joinedGardensProvider.notifier)
                                .toggle(garden.id);
                            EcoFeedback.showSuccess(
                              context,
                              'Welcome to ${garden.name}!',
                            );
                          },
                          icon: const Icon(Icons.eco_rounded),
                          label: const Text('Join Garden'),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
