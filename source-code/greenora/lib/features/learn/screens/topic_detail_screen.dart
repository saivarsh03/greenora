import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/route_names.dart';
import '../../../app/theme/theme.dart';
import '../../../core/widgets/eco_feedback.dart';
import '../../../core/widgets/eco_image.dart';
import '../../../core/widgets/eco_state_views.dart';
import '../../../data/datasources/learning_seed_data.dart';
import '../providers/learn_providers.dart';

/// Full-screen Topic Details page opened from any Learning Hub card.
class TopicDetailScreen extends ConsumerWidget {
  const TopicDetailScreen({
    required this.topicId,
    super.key,
  });

  final String topicId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topic = LearningSeedData.findById(topicId);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;

    if (topic == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Topic Details')),
        body: EcoErrorState(
          icon: Icons.menu_book_outlined,
          title: 'Guide not found',
          message:
              'We could not find this learning guide. Return to the Learning Hub to browse all topics.',
          actionLabel: 'Back to Learning Hub',
          actionIcon: Icons.menu_book_rounded,
          onAction: () => context.go(RoutePaths.learn),
        ),
      );
    }

    final isBookmarked = ref.watch(bookmarkedTopicsProvider).contains(topic.id);
    final isCompleted = ref.watch(completedTopicsProvider).contains(topic.id);
    final doneSteps =
        ref.watch(completedStepsProvider)[topic.id] ?? const <int>{};
    final totalSteps = topic.steps.length;
    final doneStepCount = isCompleted ? totalSteps : doneSteps.length;
    final lessonRatio = totalSteps == 0 ? 0.0 : doneStepCount / totalSteps;
    final lessonPercent = (lessonRatio * 100).round();
    final related = LearningSeedData.topics
        .where((t) => t.category == topic.category && t.id != topic.id)
        .toList();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: AppColors.primaryDark,
            foregroundColor: AppColors.white,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: Material(
                color: AppColors.primaryDark.withValues(alpha: 0.62),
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
                    tooltip: isBookmarked
                        ? 'Remove bookmark'
                        : 'Bookmark guide',
                    onPressed: () {
                      final wasSaved = isBookmarked;
                      ref
                          .read(bookmarkedTopicsProvider.notifier)
                          .toggle(topic.id);
                      if (wasSaved) {
                        EcoFeedback.showInfo(context, 'Removed bookmark');
                      } else {
                        EcoFeedback.showSuccess(
                          context,
                          'Saved "${topic.title}"',
                        );
                      }
                    },
                    icon: Icon(
                      isBookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_outline_rounded,
                      color: isBookmarked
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
                    source: topic.imageAsset,
                    semanticLabel: topic.title,
                    fallbackIcon: topic.category.icon,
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
                          Color(0xD20D1F15),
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
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          topic.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.headlineMedium?.copyWith(
                            color: AppColors.white,
                          ),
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
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          Chip(
                            avatar: const Icon(
                              Icons.schedule_rounded,
                              size: 16,
                            ),
                            label: Text(topic.durationLabel),
                          ),
                          Chip(
                            avatar: const Icon(
                              Icons.signal_cellular_alt_rounded,
                              size: 16,
                            ),
                            label: Text(topic.difficulty),
                          ),
                          Chip(
                            avatar: const Icon(
                              Icons.person_outline_rounded,
                              size: 16,
                            ),
                            label: Text('By ${topic.authorName}'),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),

                      Text(topic.overview, style: textTheme.bodyLarge),
                      const SizedBox(height: AppSpacing.lg),

                      // Key Takeaways
                      Card(
                        color: eco.sageSurface,
                        child: Padding(
                          padding: AppSpacing.cardInsets,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.lightbulb_outline_rounded,
                                    color: colorScheme.primary,
                                    size: 20,
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Text(
                                    'Key Takeaways',
                                    style: textTheme.titleMedium,
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              for (final point in topic.takeaways)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.xs,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.check_circle_outline_rounded,
                                        size: 18,
                                        color: colorScheme.primary,
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      Expanded(
                                        child: Text(
                                          point,
                                          style: textTheme.bodyMedium?.copyWith(
                                            color: colorScheme.onSurface,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Interactive Step-by-Step Guide with progress indicator
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Step-by-Step Guide',
                              style: textTheme.titleLarge,
                            ),
                          ),
                          Text(
                            '$doneStepCount/$totalSteps steps • $lessonPercent%',
                            style: textTheme.labelMedium?.copyWith(
                              color: isCompleted
                                  ? eco.success
                                  : colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      ClipRRect(
                        borderRadius: AppSpacing.borderRadiusPill,
                        child: LinearProgressIndicator(
                          value: lessonRatio,
                          minHeight: 7,
                          color: isCompleted
                              ? eco.success
                              : colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Tap each step as you finish it to save your progress.',
                        style: textTheme.bodySmall,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      for (var i = 0; i < topic.steps.length; i++) ...[
                        Builder(
                          builder: (context) {
                            final checked =
                                isCompleted || doneSteps.contains(i);
                            return Card(
                              color: checked
                                  ? eco.sageSurface.withValues(alpha: 0.65)
                                  : null,
                              child: InkWell(
                                onTap: () {
                                  final justCompleted = ref
                                      .read(completedStepsProvider.notifier)
                                      .toggleStep(
                                        topicId: topic.id,
                                        stepIndex: i,
                                        totalSteps: totalSteps,
                                      );
                                  if (justCompleted) {
                                    EcoFeedback.showSuccess(
                                      context,
                                      'All steps done! Marked "${topic.title}" complete.',
                                    );
                                  }
                                },
                                child: Padding(
                                  padding: AppSpacing.cardInsets,
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 200,
                                        ),
                                        width: 30,
                                        height: 30,
                                        decoration: BoxDecoration(
                                          color: checked
                                              ? eco.success
                                              : colorScheme.primary,
                                          shape: BoxShape.circle,
                                        ),
                                        alignment: Alignment.center,
                                        child: checked
                                            ? const Icon(
                                                Icons.check_rounded,
                                                size: 18,
                                                color: AppColors.white,
                                              )
                                            : Text(
                                                '${i + 1}',
                                                style: textTheme.labelMedium
                                                    ?.copyWith(
                                                      color:
                                                          colorScheme.onPrimary,
                                                    ),
                                              ),
                                      ),
                                      const SizedBox(width: AppSpacing.md),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              topic.steps[i].title,
                                              style: textTheme.titleMedium
                                                  ?.copyWith(
                                                    decoration: checked
                                                        ? TextDecoration
                                                              .lineThrough
                                                        : null,
                                                  ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              topic.steps[i].detail,
                                              style: textTheme.bodyMedium,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        if (i != topic.steps.length - 1)
                          const SizedBox(height: AppSpacing.sm),
                      ],
                      const SizedBox(height: AppSpacing.lg),

                      // Pro Tip
                      Card(
                        color: eco.creamSurface,
                        child: Padding(
                          padding: AppSpacing.cardInsets,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.tips_and_updates_outlined,
                                color: AppColors.accent,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Gardener’s Pro Tip',
                                      style: textTheme.titleSmall,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      topic.proTip,
                                      style: textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      if (related.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          'More in ${topic.category.title}',
                          style: textTheme.titleLarge,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        for (final item in related)
                          Card(
                            child: ListTile(
                              leading: SizedBox(
                                width: 56,
                                height: 56,
                                child: EcoImage(
                                  source: item.imageAsset,
                                  borderRadius: AppSpacing.borderRadiusSm,
                                  semanticLabel: item.title,
                                ),
                              ),
                              title: Text(item.title),
                              subtitle: Text(
                                '${item.durationLabel} • ${item.difficulty}',
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () => context.pushReplacementNamed(
                                RouteNames.topicDetail,
                                pathParameters: {'topicId': item.id},
                              ),
                            ),
                          ),
                      ],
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
                  child: isCompleted
                      ? OutlinedButton.icon(
                          onPressed: () {
                            ref
                                .read(completedStepsProvider.notifier)
                                .clearTopic(topic.id);
                            EcoFeedback.showInfo(
                              context,
                              'Reset progress for "${topic.title}"',
                            );
                          },
                          icon: Icon(
                            Icons.check_circle_rounded,
                            color: eco.success,
                          ),
                          label: const Text('Completed'),
                        )
                      : FilledButton.icon(
                          onPressed: () {
                            ref
                                .read(completedStepsProvider.notifier)
                                .markAll(topic.id, totalSteps);
                            EcoFeedback.showSuccess(
                              context,
                              'Marked "${topic.title}" complete!',
                            );
                          },
                          icon: const Icon(Icons.check_rounded),
                          label: const Text('Mark as Completed'),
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
