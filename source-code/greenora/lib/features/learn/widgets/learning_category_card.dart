import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../core/widgets/eco_image.dart';
import '../../../data/models/learning_topic.dart';

/// Rounded category tile with photograph, icon badge, description, guide count,
/// category completion progress bar, and active-selection ring.
class LearningCategoryCard extends StatelessWidget {
  const LearningCategoryCard({
    required this.meta,
    required this.topicCount,
    required this.isSelected,
    required this.onTap,
    this.completedCount = 0,
    super.key,
  });

  final LearningCategoryMeta meta;
  final int topicCount;
  final int completedCount;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;
    final category = meta.category;
    final ratio = topicCount == 0 ? 0.0 : completedCount / topicCount;

    return Material(
      color: isSelected
          ? eco.sageSurface
          : (Theme.of(context).cardTheme.color ?? colorScheme.surface),
      shape: RoundedRectangleBorder(
        borderRadius: AppSpacing.borderRadiusLg,
        side: BorderSide(
          color: isSelected ? colorScheme.primary : eco.cardBorder,
          width: isSelected ? 2 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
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
                    source: meta.imageAsset,
                    semanticLabel: category.title,
                    fallbackIcon: category.icon,
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x18000000),
                          Color(0x660E2318),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: AppSpacing.xs,
                    left: AppSpacing.xs,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.cream.withValues(alpha: 0.94),
                        borderRadius: AppSpacing.borderRadiusSm,
                      ),
                      child: Icon(
                        category.icon,
                        size: 16,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: AppSpacing.xs,
                    right: AppSpacing.xs,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: completedCount >= topicCount && topicCount > 0
                            ? eco.success
                            : AppColors.primaryDark.withValues(alpha: 0.8),
                        borderRadius: AppSpacing.borderRadiusPill,
                      ),
                      child: Text(
                        completedCount > 0
                            ? '$completedCount/$topicCount done'
                            : '$topicCount ${topicCount == 1 ? 'guide' : 'guides'}',
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.white,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall?.copyWith(
                      color: isSelected
                          ? colorScheme.primary
                          : colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    category.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  ClipRRect(
                    borderRadius: AppSpacing.borderRadiusPill,
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 4,
                    ),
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
