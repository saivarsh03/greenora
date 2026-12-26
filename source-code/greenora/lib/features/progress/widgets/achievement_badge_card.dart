import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../data/models/gardening_task.dart';

/// Rounded achievement medal card showing unlocked badge styling or progress bar.
class AchievementBadgeCard extends StatelessWidget {
  const AchievementBadgeCard({
    required this.achievement,
    super.key,
  });

  final EcoAchievement achievement;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;
    final unlocked = achievement.isUnlocked;

    return Card(
      color: unlocked ? eco.sageSurface : null,
      child: Padding(
        padding: AppSpacing.cardInsets,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: unlocked
                        ? colorScheme.primary
                        : eco.creamSurface,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    achievement.icon,
                    size: 20,
                    color: unlocked
                        ? colorScheme.onPrimary
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                if (unlocked)
                  const Icon(
                    Icons.verified_rounded,
                    size: 20,
                    color: AppColors.accent,
                  )
                else
                  Text(
                    '${achievement.current}/${achievement.target}',
                    style: textTheme.labelSmall,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              achievement.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleSmall,
            ),
            const SizedBox(height: 2),
            Text(
              achievement.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.xs + 2),
            ClipRRect(
              borderRadius: AppSpacing.borderRadiusPill,
              child: LinearProgressIndicator(
                value: achievement.progress,
                minHeight: 5,
                color: unlocked ? eco.success : colorScheme.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
