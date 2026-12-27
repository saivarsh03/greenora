import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/route_names.dart';
import '../../../app/theme/theme.dart';
import '../../../core/widgets/eco_feedback.dart';
import '../../../data/datasources/events_seed_data.dart';
import '../../../data/datasources/gardens_seed_data.dart';
import '../../../data/datasources/learning_seed_data.dart';
import '../../../data/models/gardening_task.dart';
import '../../events/providers/events_providers.dart';
import '../../explore/providers/explore_providers.dart';
import '../../learn/providers/learn_providers.dart';
import '../providers/progress_providers.dart';
import '../widgets/achievement_badge_card.dart';
import '../widgets/progress_ring_chart.dart';
import '../widgets/weekly_activity_chart.dart';

/// Greenora My Progress dashboard uniting joined gardens, completed learning
/// topics, registered activities, interactive gardening tasks, charts, progress
/// bars, and unlockable achievements.
class MyProgressScreen extends ConsumerWidget {
  const MyProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;

    final progress = ref.watch(myProgressProvider);
    final joinedIds = ref.watch(joinedGardensProvider);
    final completedTopicIds = ref.watch(completedTopicsProvider);
    final registeredIds = ref.watch(eventRsvpProvider);
    final completedTaskIds = ref.watch(completedGardeningTasksProvider);

    final joinedGardens = GardensSeedData.all
        .where((g) => joinedIds.contains(g.id))
        .toList();
    final completedTopics = LearningSeedData.topics
        .where((t) => completedTopicIds.contains(t.id))
        .toList();
    final registeredEvents = EventsSeedData.upcoming
        .where((e) => registeredIds.contains(e.id))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('My Progress')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 780;
          final horizontalPad = isWide
              ? AppSpacing.xl
              : AppSpacing.screenPadding;
          final effectiveWidth =
              constraints.maxWidth.clamp(0.0, AppSpacing.maxContentWidth) -
              (horizontalPad * 2);
          final statCols = isWide ? 4 : 2;
          final statWidth =
              (effectiveWidth - (AppSpacing.sm * (statCols - 1))) / statCols;
          final badgeCols = isWide ? 3 : 2;
          final badgeWidth =
              (effectiveWidth - (AppSpacing.sm * (badgeCols - 1))) / badgeCols;

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.maxContentWidth,
              ),
              child: ListView(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPad,
                  vertical: AppSpacing.md,
                ),
                children: [
                  // Hero overall progress overview card with radial ring chart
                  Card(
                    color: eco.sageSurface,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Row(
                        children: [
                          ProgressRingChart(
                            ratio: progress.overallRatio,
                            centerLabel: '${progress.overallPercentage}%',
                            caption: 'Overall',
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Your Eco Journey',
                                  style: textTheme.headlineSmall,
                                ),
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  'Estimated ${progress.co2SavedKg.toStringAsFixed(1)} kg CO₂ saved through gardens, learning, and daily tasks.',
                                  style: textTheme.bodyMedium,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.sm,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colorScheme.primary,
                                    borderRadius: AppSpacing.borderRadiusPill,
                                  ),
                                  child: Text(
                                    '${progress.unlockedAchievements}/${progress.achievements.length} badges unlocked',
                                    style: textTheme.labelSmall?.copyWith(
                                      color: colorScheme.onPrimary,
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

                  // 4 attractive statistics cards
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      SizedBox(
                        width: statWidth,
                        child: _ProgressStatCard(
                          icon: Icons.park_outlined,
                          label: 'Joined Gardens',
                          value: '${progress.joinedGardens}',
                          subtitle: 'of ${progress.totalGardens}',
                          ratio: progress.gardensRatio,
                          onTap: () => context.go(RoutePaths.explore),
                        ),
                      ),
                      SizedBox(
                        width: statWidth,
                        child: _ProgressStatCard(
                          icon: Icons.menu_book_rounded,
                          label: 'Topics Completed',
                          value: '${progress.completedTopics}',
                          subtitle: 'of ${progress.totalTopics}',
                          ratio: progress.topicsRatio,
                          onTap: () => context.go(RoutePaths.learn),
                        ),
                      ),
                      SizedBox(
                        width: statWidth,
                        child: _ProgressStatCard(
                          icon: Icons.event_available_rounded,
                          label: 'Registered Events',
                          value: '${progress.registeredActivities}',
                          subtitle: 'of ${progress.totalUpcomingActivities}',
                          ratio: progress.activitiesRatio,
                          onTap: () => context.pushNamed(RouteNames.events),
                        ),
                      ),
                      SizedBox(
                        width: statWidth,
                        child: _ProgressStatCard(
                          icon: Icons.task_alt_rounded,
                          label: 'Gardening Tasks',
                          value: '${progress.completedTasks}',
                          subtitle: 'of ${progress.totalTasks}',
                          ratio: progress.tasksRatio,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sectionGap),

                  // Weekly activity chart + progress breakdown bars
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _WeeklyChartCard(
                            values: progress.weeklyPoints,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: _BreakdownBarsCard(progress: progress),
                        ),
                      ],
                    )
                  else ...[
                    _WeeklyChartCard(values: progress.weeklyPoints),
                    const SizedBox(height: AppSpacing.md),
                    _BreakdownBarsCard(progress: progress),
                  ],
                  const SizedBox(height: AppSpacing.sectionGap),

                  // Completed gardening tasks checklist (interactive & persisted)
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Gardening Tasks',
                          style: textTheme.titleLarge,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => context.pushNamed(RouteNames.tasks),
                        icon: const Icon(Icons.edit_note_rounded, size: 18),
                        label: const Text('Manage'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Check off tasks to update your progress chart and unlock achievements.',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Card(
                    child: Column(
                      children: [
                        for (
                          var i = 0;
                          i < GardeningTasksSeedData.all.length;
                          i++
                        ) ...[
                          Builder(
                            builder: (context) {
                              final task = GardeningTasksSeedData.all[i];
                              final done = completedTaskIds.contains(task.id);
                              return CheckboxListTile(
                                value: done,
                                onChanged: (_) {
                                  final wasDone = done;
                                  ref
                                      .read(
                                        completedGardeningTasksProvider
                                            .notifier,
                                      )
                                      .toggle(task.id);
                                  if (!wasDone) {
                                    EcoFeedback.showSuccess(
                                      context,
                                      'Completed "${task.title}" (+${task.co2ImpactKg.toStringAsFixed(1)} kg CO₂)',
                                    );
                                  }
                                },
                                secondary: Icon(
                                  task.icon,
                                  color: done
                                      ? eco.success
                                      : colorScheme.primary,
                                ),
                                title: Text(
                                  task.title,
                                  style: textTheme.titleSmall?.copyWith(
                                    decoration: done
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                subtitle: Text(
                                  '${task.category} • +${task.co2ImpactKg.toStringAsFixed(1)} kg CO₂',
                                  style: textTheme.bodySmall,
                                ),
                              );
                            },
                          ),
                          if (i != GardeningTasksSeedData.all.length - 1)
                            const Divider(),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sectionGap),

                  // Activity summary lists
                  _SectionSummaryCard(
                    title: 'Joined Gardens (${joinedGardens.length})',
                    emptyText: 'You have not joined a garden yet.',
                    actionLabel: 'Explore Gardens',
                    onAction: () => context.go(RoutePaths.explore),
                    items: [
                      for (final g in joinedGardens)
                        (
                          title: g.name,
                          subtitle: g.location,
                          icon: g.category.icon,
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _SectionSummaryCard(
                    title: 'Completed Learning Topics (${completedTopics.length})',
                    emptyText: 'Finish a lesson in the Learning Hub to see it here.',
                    actionLabel: 'Open Learning Hub',
                    onAction: () => context.go(RoutePaths.learn),
                    items: [
                      for (final t in completedTopics)
                        (
                          title: t.title,
                          subtitle: t.category.title,
                          icon: t.category.icon,
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _SectionSummaryCard(
                    title: 'Registered Activities (${registeredEvents.length})',
                    emptyText: 'No upcoming event registrations yet.',
                    actionLabel: 'Browse Events',
                    onAction: () => context.pushNamed(RouteNames.events),
                    items: [
                      for (final e in registeredEvents)
                        (
                          title: e.title,
                          subtitle: '${e.dateLabel} • ${e.location}',
                          icon: e.category.icon,
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sectionGap),

                  // Achievements grid
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Achievements',
                          style: textTheme.titleLarge,
                        ),
                      ),
                      Text(
                        '${progress.unlockedAchievements} unlocked',
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final achievement in progress.achievements)
                        SizedBox(
                          width: badgeWidth,
                          child: AchievementBadgeCard(
                            achievement: achievement,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ProgressStatCard extends StatelessWidget {
  const _ProgressStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.ratio,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final String subtitle;
  final double ratio;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: AppSpacing.cardInsets,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: eco.sageSurface,
                  borderRadius: AppSpacing.borderRadiusMd,
                ),
                child: Icon(icon, color: colorScheme.primary, size: 20),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(value, style: textTheme.headlineMedium),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              ClipRRect(
                borderRadius: AppSpacing.borderRadiusPill,
                child: LinearProgressIndicator(value: ratio, minHeight: 5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeeklyChartCard extends StatelessWidget {
  const _WeeklyChartCard({required this.values});

  final List<double> values;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: AppSpacing.cardInsets,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Weekly Green Activity', style: textTheme.titleMedium),
            const SizedBox(height: 2),
            Text(
              'Combined gardening actions over the past 7 days',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            WeeklyActivityChart(values: values),
          ],
        ),
      ),
    );
  }
}

class _BreakdownBarsCard extends StatelessWidget {
  const _BreakdownBarsCard({required this.progress});

  final MyProgressSnapshot progress;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: AppSpacing.cardInsets,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Goal Progress Breakdown', style: textTheme.titleMedium),
            const SizedBox(height: AppSpacing.md),
            _LabeledProgressBar(
              label: 'Joined Gardens',
              valueLabel: '${progress.joinedGardens}/${progress.totalGardens}',
              ratio: progress.gardensRatio,
            ),
            const SizedBox(height: AppSpacing.sm),
            _LabeledProgressBar(
              label: 'Learning Topics',
              valueLabel:
                  '${progress.completedTopics}/${progress.totalTopics}',
              ratio: progress.topicsRatio,
            ),
            const SizedBox(height: AppSpacing.sm),
            _LabeledProgressBar(
              label: 'Registered Activities',
              valueLabel:
                  '${progress.registeredActivities}/${progress.totalUpcomingActivities}',
              ratio: progress.activitiesRatio,
            ),
            const SizedBox(height: AppSpacing.sm),
            _LabeledProgressBar(
              label: 'Gardening Tasks',
              valueLabel: '${progress.completedTasks}/${progress.totalTasks}',
              ratio: progress.tasksRatio,
            ),
          ],
        ),
      ),
    );
  }
}

class _LabeledProgressBar extends StatelessWidget {
  const _LabeledProgressBar({
    required this.label,
    required this.valueLabel,
    required this.ratio,
  });

  final String label;
  final String valueLabel;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: textTheme.bodyMedium)),
            Text(
              valueLabel,
              style: textTheme.labelSmall?.copyWith(color: colorScheme.primary),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: AppSpacing.borderRadiusPill,
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 7,
            color: ratio >= 1.0 ? eco.success : colorScheme.primary,
          ),
        ),
      ],
    );
  }
}

class _SectionSummaryCard extends StatelessWidget {
  const _SectionSummaryCard({
    required this.title,
    required this.emptyText,
    required this.actionLabel,
    required this.onAction,
    required this.items,
  });

  final String title;
  final String emptyText;
  final String actionLabel;
  final VoidCallback onAction;
  final List<({String title, String subtitle, IconData icon})> items;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: AppSpacing.cardInsets,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: textTheme.titleMedium)),
                TextButton(onPressed: onAction, child: Text(actionLabel)),
              ],
            ),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Text(emptyText, style: textTheme.bodyMedium),
              )
            else
              for (final item in items)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  leading: Icon(item.icon, color: colorScheme.primary),
                  title: Text(item.title, style: textTheme.titleSmall),
                  subtitle: Text(item.subtitle, style: textTheme.bodySmall),
                ),
          ],
        ),
      ),
    );
  }
}
