import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../data/models/garden_dashboard_models.dart';

/// Responsive grid displaying key garden statistics (2×2 mobile, 4-col wide).
class HomeStatGrid extends StatelessWidget {
  const HomeStatGrid({
    required this.stats,
    super.key,
  });

  final List<GardenStat> stats;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 720 ? 4 : 2;
        const gap = AppSpacing.sm;
        final itemWidth =
            (constraints.maxWidth - (gap * (columns - 1))) / columns;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final stat in stats)
              SizedBox(
                width: itemWidth,
                child: _GardenStatCard(stat: stat),
              ),
          ],
        );
      },
    );
  }
}

class _GardenStatCard extends StatelessWidget {
  const _GardenStatCard({required this.stat});

  final GardenStat stat;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;

    return Card(
      child: Padding(
        padding: AppSpacing.cardInsets,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: eco.sageSurface,
                    borderRadius: AppSpacing.borderRadiusMd,
                  ),
                  child: Icon(
                    stat.icon,
                    color: colorScheme.primary,
                    size: AppSpacing.iconSm + 2,
                  ),
                ),
                const Spacer(),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: eco.success.withValues(alpha: 0.12),
                      borderRadius: AppSpacing.borderRadiusPill,
                    ),
                    child: Text(
                      stat.delta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelSmall?.copyWith(color: eco.success),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              stat.value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.headlineMedium,
            ),
            const SizedBox(height: 2),
            Text(
              stat.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
