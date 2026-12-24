import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../data/models/garden_dashboard_models.dart';

/// Editorial rounded card showcasing a featured community or botanical garden.
class FeaturedGardenCard extends StatelessWidget {
  const FeaturedGardenCard({
    required this.garden,
    required this.isFavorite,
    required this.onFavoriteToggle,
    required this.onTap,
    super.key,
  });

  final FeaturedGarden garden;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: 16 / 10,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    garden.imageAsset,
                    fit: BoxFit.cover,
                    semanticLabel: garden.name,
                    errorBuilder: (context, _, _) {
                      return Container(
                        color: eco.sageSurface,
                        child: Icon(
                          Icons.park_outlined,
                          size: AppSpacing.iconXl,
                          color: colorScheme.primary,
                        ),
                      );
                    },
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x33000000),
                          Color(0x00000000),
                          Color(0x550E2318),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: AppSpacing.sm,
                    left: AppSpacing.sm,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xxs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.cream.withValues(alpha: 0.94),
                        borderRadius: AppSpacing.borderRadiusPill,
                      ),
                      child: Text(
                        garden.tag,
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: AppSpacing.xs,
                    right: AppSpacing.xs,
                    child: Material(
                      color: AppColors.white.withValues(alpha: 0.9),
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: IconButton(
                        tooltip: isFavorite
                            ? 'Remove ${garden.name} from favorites'
                            : 'Save ${garden.name}',
                        constraints: const BoxConstraints(
                          minWidth: 38,
                          minHeight: 38,
                        ),
                        padding: EdgeInsets.zero,
                        onPressed: onFavoriteToggle,
                        icon: Icon(
                          isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_outline_rounded,
                          size: AppSpacing.iconSm + 2,
                          color: isFavorite
                              ? AppColors.primary
                              : AppColors.textPrimaryLight,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: AppSpacing.xs,
                    left: AppSpacing.sm,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryDark.withValues(alpha: 0.78),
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
                  ),
                ],
              ),
            ),
            Padding(
              padding: AppSpacing.cardInsets,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    garden.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 15,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${garden.location} • ${garden.distanceLabel}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      Icon(
                        Icons.yard_outlined,
                        size: 15,
                        color: eco.success,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        garden.availablePlots > 0
                            ? '${garden.availablePlots} plots open'
                            : 'Waitlist open',
                        style: textTheme.labelSmall?.copyWith(
                          color: eco.success,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'View',
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.primary,
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 16,
                        color: colorScheme.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
