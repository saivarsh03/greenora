import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../core/widgets/eco_image.dart';
import '../../../data/models/learning_topic.dart';

/// Editorial learning card displaying a guide photo, category badge, difficulty,
/// duration, live step-progress bar, completion indicator, and bookmark toggle.
class LearningTopicCard extends StatelessWidget {
  const LearningTopicCard({
    required this.topic,
    required this.isBookmarked,
    required this.isCompleted,
    required this.onBookmarkToggle,
    required this.onTap,
    this.completedStepCount = 0,
    super.key,
  });

  final LearningTopic topic;
  final bool isBookmarked;
  final bool isCompleted;
  final int completedStepCount;
  final VoidCallback onBookmarkToggle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;
    final totalSteps = topic.steps.length;
    final effectiveDoneSteps = isCompleted ? totalSteps : completedStepCount;
    final stepRatio = totalSteps == 0 ? 0.0 : effectiveDoneSteps / totalSteps;
    final inProgress = !isCompleted && completedStepCount > 0;

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  EcoImage(
                    source: topic.imageAsset,
                    semanticLabel: topic.title,
                    fallbackIcon: topic.category.icon,
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x28000000),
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
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            topic.category.icon,
                            size: 13,
                            color: AppColors.primaryDark,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            topic.category.title,
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: AppSpacing.xs,
                    right: AppSpacing.xs,
                    child: Material(
                      color: AppColors.white.withValues(alpha: 0.92),
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: IconButton(
                        tooltip: isBookmarked
                            ? 'Remove bookmark'
                            : 'Bookmark guide',
                        constraints: const BoxConstraints(
                          minWidth: 40,
                          minHeight: 40,
                        ),
                        padding: EdgeInsets.zero,
                        onPressed: onBookmarkToggle,
                        icon: Icon(
                          isBookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_outline_rounded,
                          size: AppSpacing.iconSm + 2,
                          color: isBookmarked
                              ? AppColors.primary
                              : AppColors.textPrimaryLight,
                        ),
                      ),
                    ),
                  ),
                  if (isCompleted || inProgress)
                    Positioned(
                      bottom: AppSpacing.xs,
                      left: AppSpacing.sm,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs + 2,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isCompleted
                              ? eco.success
                              : AppColors.primaryDark.withValues(alpha: 0.85),
                          borderRadius: AppSpacing.borderRadiusPill,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isCompleted
                                  ? Icons.check_rounded
                                  : Icons.timelapse_rounded,
                              size: 13,
                              color: AppColors.white,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              isCompleted
                                  ? 'Completed'
                                  : '$completedStepCount/$totalSteps steps',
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
                    topic.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    topic.summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xxs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.schedule_rounded,
                            size: 14,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(topic.durationLabel, style: textTheme.bodySmall),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: eco.sageSurface,
                          borderRadius: AppSpacing.borderRadiusPill,
                        ),
                        child: Text(
                          topic.difficulty,
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (isCompleted || inProgress) ...[
                    const SizedBox(height: AppSpacing.sm),
                    ClipRRect(
                      borderRadius: AppSpacing.borderRadiusPill,
                      child: LinearProgressIndicator(
                        value: stepRatio,
                        minHeight: 5,
                        color: isCompleted ? eco.success : colorScheme.primary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
