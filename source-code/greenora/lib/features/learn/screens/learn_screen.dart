import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/route_names.dart';
import '../../../app/theme/theme.dart';
import '../../../data/datasources/learning_seed_data.dart';
import '../../../data/models/learning_topic.dart';
import '../providers/learn_providers.dart';
import '../widgets/widgets.dart';

/// Greenora Learning Hub — Tab 4 of the primary navigation shell.
///
/// Showcases 6 gardening categories with images & descriptions, a live progress
/// banner, search, bookmark filtering, learning cards, and topic detail pages.
class LearnScreen extends ConsumerStatefulWidget {
  const LearnScreen({super.key});

  @override
  ConsumerState<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends ConsumerState<LearnScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  LearningCategory? _selectedCategory;
  bool _bookmarkedOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<LearningTopic> _filteredTopics(Set<String> bookmarkedIds) {
    final query = _searchQuery.trim().toLowerCase();

    return LearningSeedData.topics.where((topic) {
      if (_bookmarkedOnly && !bookmarkedIds.contains(topic.id)) return false;
      if (_selectedCategory != null && topic.category != _selectedCategory) {
        return false;
      }
      if (query.isEmpty) return true;
      return topic.title.toLowerCase().contains(query) ||
          topic.summary.toLowerCase().contains(query) ||
          topic.category.title.toLowerCase().contains(query) ||
          topic.difficulty.toLowerCase().contains(query);
    }).toList();
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedCategory = null;
      _bookmarkedOnly = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;
    final bookmarkedIds = ref.watch(bookmarkedTopicsProvider);
    final completedIds = ref.watch(completedTopicsProvider);
    final stepMap = ref.watch(completedStepsProvider);
    final summary = ref.watch(learningProgressProvider);
    final visibleTopics = _filteredTopics(bookmarkedIds);

    return Scaffold(
      appBar: AppBar(title: const Text('Learn')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 780;
          final horizontalPad = isWide
              ? AppSpacing.xl
              : AppSpacing.screenPadding;
          final effectiveWidth =
              constraints.maxWidth.clamp(0.0, AppSpacing.maxContentWidth) -
              (horizontalPad * 2);
          final categoryCols = isWide ? 3 : 2;
          final categoryWidth =
              (effectiveWidth - (AppSpacing.sm * (categoryCols - 1))) /
              categoryCols;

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
                  Text(
                    'Practical guides for everyday sustainable living',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Search bar
                  TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _searchQuery = value),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search guides, categories, or tips...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      border: const OutlineInputBorder(
                        borderRadius: AppSpacing.borderRadiusPill,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: AppSpacing.borderRadiusPill,
                        borderSide: BorderSide(color: eco.cardBorder),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Learning progress card with completion percentage ring
                  Card(
                    color: eco.sageSurface,
                    child: Padding(
                      padding: AppSpacing.cardInsets,
                      child: Row(
                        children: [
                          SizedBox(
                            width: 62,
                            height: 62,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                CircularProgressIndicator(
                                  value: summary.ratio,
                                  strokeWidth: 6,
                                  backgroundColor: colorScheme.surface
                                      .withValues(alpha: 0.7),
                                  color: summary.completedTopics ==
                                              summary.totalTopics &&
                                          summary.totalTopics > 0
                                      ? eco.success
                                      : colorScheme.primary,
                                ),
                                Center(
                                  child: Text(
                                    '${summary.percentage}%',
                                    style: textTheme.labelLarge?.copyWith(
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Your Learning Progress',
                                  style: textTheme.titleMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${summary.completedTopics}/${summary.totalTopics} done • ${summary.completedSteps} steps checked',
                                  style: textTheme.bodySmall,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                ClipRRect(
                                  borderRadius: AppSpacing.borderRadiusPill,
                                  child: LinearProgressIndicator(
                                    value: summary.ratio,
                                    minHeight: 7,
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

                  // 6 Categories grid
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Browse Categories',
                          style: textTheme.titleLarge,
                        ),
                      ),
                      if (_selectedCategory != null)
                        TextButton(
                          onPressed: () =>
                              setState(() => _selectedCategory = null),
                          child: const Text('Clear'),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final meta in LearningSeedData.categories)
                        SizedBox(
                          width: categoryWidth,
                          child: LearningCategoryCard(
                            meta: meta,
                            topicCount: LearningSeedData.countForCategory(
                              meta.category,
                            ),
                            completedCount: summary.completedInCategory(
                              meta.category,
                              completedIds,
                            ),
                            isSelected: _selectedCategory == meta.category,
                            onTap: () => setState(() {
                              _selectedCategory =
                                  _selectedCategory == meta.category
                                  ? null
                                  : meta.category;
                            }),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Filter chips row + topic count
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        _selectedCategory != null
                            ? _selectedCategory!.title
                            : 'All Guides',
                        style: textTheme.titleLarge,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      FilterChip(
                        avatar: Icon(
                          _bookmarkedOnly
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_outline_rounded,
                          size: 16,
                          color: colorScheme.primary,
                        ),
                        label: Text('Saved (${bookmarkedIds.length})'),
                        selected: _bookmarkedOnly,
                        onSelected: (selected) =>
                            setState(() => _bookmarkedOnly = selected),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  if (visibleTopics.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Column(
                          children: [
                            Icon(
                              Icons.search_off_rounded,
                              size: 46,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'No guides match your filter',
                              style: textTheme.titleMedium,
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              'Try another category, keyword, or turn off the Saved filter.',
                              textAlign: TextAlign.center,
                              style: textTheme.bodyMedium,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            OutlinedButton(
                              onPressed: _resetFilters,
                              child: const Text('Reset filters'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (isWide)
                    Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.md,
                      children: [
                        for (final topic in visibleTopics)
                          SizedBox(
                            width: (effectiveWidth - AppSpacing.md) / 2,
                            child: LearningTopicCard(
                              topic: topic,
                              isBookmarked: bookmarkedIds.contains(topic.id),
                              isCompleted: completedIds.contains(topic.id),
                              completedStepCount:
                                  stepMap[topic.id]?.length ?? 0,
                              onBookmarkToggle: () => ref
                                  .read(bookmarkedTopicsProvider.notifier)
                                  .toggle(topic.id),
                              onTap: () => context.pushNamed(
                                RouteNames.topicDetail,
                                pathParameters: {'topicId': topic.id},
                              ),
                            ),
                          ),
                      ],
                    )
                  else
                    for (var i = 0; i < visibleTopics.length; i++) ...[
                      LearningTopicCard(
                        topic: visibleTopics[i],
                        isBookmarked: bookmarkedIds.contains(
                          visibleTopics[i].id,
                        ),
                        isCompleted: completedIds.contains(visibleTopics[i].id),
                        completedStepCount:
                            stepMap[visibleTopics[i].id]?.length ?? 0,
                        onBookmarkToggle: () => ref
                            .read(bookmarkedTopicsProvider.notifier)
                            .toggle(visibleTopics[i].id),
                        onTap: () => context.pushNamed(
                          RouteNames.topicDetail,
                          pathParameters: {'topicId': visibleTopics[i].id},
                        ),
                      ),
                      if (i != visibleTopics.length - 1)
                        const SizedBox(height: AppSpacing.md),
                    ],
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
