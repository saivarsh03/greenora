import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/route_names.dart';
import '../../../app/theme/theme.dart';
import '../../../core/widgets/eco_image.dart';
import '../../../data/datasources/gardens_seed_data.dart';
import '../../../data/datasources/learning_seed_data.dart';
import '../../../data/models/community_post.dart';
import '../../../data/models/garden.dart';
import '../../../data/models/learning_topic.dart';
import '../../community/providers/community_providers.dart';
import '../providers/search_providers.dart';

enum _SearchScope { all, gardens, topics, posts }

/// Unified search screen querying Gardens, Learning Topics, and Community Posts
/// simultaneously with scope filtering, persisted recent searches, and direct
/// navigation to matching items.
class UnifiedSearchScreen extends ConsumerStatefulWidget {
  const UnifiedSearchScreen({
    this.initialQuery = '',
    super.key,
  });

  final String initialQuery;

  @override
  ConsumerState<UnifiedSearchScreen> createState() =>
      _UnifiedSearchScreenState();
}

class _UnifiedSearchScreenState extends ConsumerState<UnifiedSearchScreen> {
  static const List<String> _suggestedTerms = [
    'compost',
    'rooftop',
    'lavender',
    'seedlings',
    'organic',
  ];

  late final TextEditingController _controller = TextEditingController(
    text: widget.initialQuery,
  );
  _SearchScope _scope = _SearchScope.all;
  late String _query = widget.initialQuery;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _applyQuery(String value, {bool saveRecent = false}) {
    _controller.text = value;
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: value.length),
    );
    setState(() => _query = value);
    if (saveRecent) {
      ref.read(recentSearchesProvider.notifier).record(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;
    final allPosts = ref.watch(communityFeedProvider);
    final recentSearches = ref.watch(recentSearchesProvider);

    final q = _query.trim().toLowerCase();

    final gardenResults = q.isEmpty
        ? const <Garden>[]
        : GardensSeedData.all
              .where(
                (g) =>
                    g.name.toLowerCase().contains(q) ||
                    g.location.toLowerCase().contains(q) ||
                    g.description.toLowerCase().contains(q) ||
                    g.category.label.toLowerCase().contains(q) ||
                    g.highlights.any((h) => h.toLowerCase().contains(q)),
              )
              .toList();

    final topicResults = q.isEmpty
        ? const <LearningTopic>[]
        : LearningSeedData.topics
              .where(
                (t) =>
                    t.title.toLowerCase().contains(q) ||
                    t.summary.toLowerCase().contains(q) ||
                    t.overview.toLowerCase().contains(q) ||
                    t.category.title.toLowerCase().contains(q),
              )
              .toList();

    final postResults = q.isEmpty
        ? const <CommunityPost>[]
        : allPosts
              .where(
                (p) =>
                    (p.title?.toLowerCase().contains(q) ?? false) ||
                    p.body.toLowerCase().contains(q) ||
                    p.authorName.toLowerCase().contains(q) ||
                    p.gardenLocation.toLowerCase().contains(q) ||
                    p.tags.any((tag) => tag.toLowerCase().contains(q)),
              )
              .toList();

    final showGardens =
        _scope == _SearchScope.all || _scope == _SearchScope.gardens;
    final showTopics =
        _scope == _SearchScope.all || _scope == _SearchScope.topics;
    final showPosts =
        _scope == _SearchScope.all || _scope == _SearchScope.posts;

    final totalMatches =
        (showGardens ? gardenResults.length : 0) +
        (showTopics ? topicResults.length : 0) +
        (showPosts ? postResults.length : 0);

    return Scaffold(
      appBar: AppBar(title: const Text('Search Greenora')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: ListView(
            padding: AppSpacing.pageInsets,
            children: [
              TextField(
                controller: _controller,
                autofocus: widget.initialQuery.isEmpty,
                textInputAction: TextInputAction.search,
                onChanged: (value) => setState(() => _query = value),
                onSubmitted: (value) =>
                    ref.read(recentSearchesProvider.notifier).record(value),
                decoration: InputDecoration(
                  hintText: 'Search gardens, topics, or community posts...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear search',
                          onPressed: () => _applyQuery(''),
                          icon: const Icon(Icons.close_rounded),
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
              const SizedBox(height: AppSpacing.sm),

              if (q.isEmpty) ...[
                if (recentSearches.isNotEmpty) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Recent Searches',
                          style: textTheme.titleMedium,
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            ref.read(recentSearchesProvider.notifier).clear(),
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final term in recentSearches)
                        ActionChip(
                          avatar: const Icon(Icons.history_rounded, size: 16),
                          label: Text(term),
                          onPressed: () => _applyQuery(term),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                Text('Popular Topics', style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final term in _suggestedTerms)
                      ActionChip(
                        avatar: const Icon(Icons.search_rounded, size: 16),
                        label: Text(term),
                        onPressed: () => _applyQuery(term, saveRecent: true),
                      ),
                  ],
                ),
              ] else ...[
                // Result scope filter chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  child: Row(
                    children: [
                      FilterChip(
                        label: Text(
                          'All (${gardenResults.length + topicResults.length + postResults.length})',
                        ),
                        selected: _scope == _SearchScope.all,
                        onSelected: (_) =>
                            setState(() => _scope = _SearchScope.all),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      FilterChip(
                        label: Text('Gardens (${gardenResults.length})'),
                        selected: _scope == _SearchScope.gardens,
                        onSelected: (_) =>
                            setState(() => _scope = _SearchScope.gardens),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      FilterChip(
                        label: Text('Topics (${topicResults.length})'),
                        selected: _scope == _SearchScope.topics,
                        onSelected: (_) =>
                            setState(() => _scope = _SearchScope.topics),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      FilterChip(
                        label: Text('Posts (${postResults.length})'),
                        selected: _scope == _SearchScope.posts,
                        onSelected: (_) =>
                            setState(() => _scope = _SearchScope.posts),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                if (totalMatches == 0)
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
                            'No results for "$_query"',
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            'Try searching for compost, rooftop, lavender, or seedlings.',
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          OutlinedButton(
                            onPressed: () => _applyQuery(''),
                            child: const Text('Clear search'),
                          ),
                        ],
                      ),
                    ),
                  )
                else ...[
                  if (showGardens && gardenResults.isNotEmpty) ...[
                    Text('Gardens', style: textTheme.titleLarge),
                    const SizedBox(height: AppSpacing.xs),
                    Card(
                      child: Column(
                        children: [
                          for (var i = 0; i < gardenResults.length; i++) ...[
                            ListTile(
                              leading: SizedBox(
                                width: 48,
                                height: 48,
                                child: EcoImage(
                                  source: gardenResults[i].imageAsset,
                                  borderRadius: AppSpacing.borderRadiusSm,
                                  semanticLabel: gardenResults[i].name,
                                ),
                              ),
                              title: Text(gardenResults[i].name),
                              subtitle: Text(
                                '${gardenResults[i].location} • ${gardenResults[i].category.label}',
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () {
                                ref
                                    .read(recentSearchesProvider.notifier)
                                    .record(_query);
                                context.pushNamed(
                                  RouteNames.gardenDetail,
                                  pathParameters: {
                                    'gardenId': gardenResults[i].id,
                                  },
                                );
                              },
                            ),
                            if (i != gardenResults.length - 1) const Divider(),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  if (showTopics && topicResults.isNotEmpty) ...[
                    Text('Gardening Topics', style: textTheme.titleLarge),
                    const SizedBox(height: AppSpacing.xs),
                    Card(
                      child: Column(
                        children: [
                          for (var i = 0; i < topicResults.length; i++) ...[
                            ListTile(
                              leading: SizedBox(
                                width: 48,
                                height: 48,
                                child: EcoImage(
                                  source: topicResults[i].imageAsset,
                                  borderRadius: AppSpacing.borderRadiusSm,
                                  semanticLabel: topicResults[i].title,
                                ),
                              ),
                              title: Text(topicResults[i].title),
                              subtitle: Text(
                                '${topicResults[i].category.title} • ${topicResults[i].durationLabel}',
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () {
                                ref
                                    .read(recentSearchesProvider.notifier)
                                    .record(_query);
                                context.pushNamed(
                                  RouteNames.topicDetail,
                                  pathParameters: {
                                    'topicId': topicResults[i].id,
                                  },
                                );
                              },
                            ),
                            if (i != topicResults.length - 1) const Divider(),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  if (showPosts && postResults.isNotEmpty) ...[
                    Text('Community Posts', style: textTheme.titleLarge),
                    const SizedBox(height: AppSpacing.xs),
                    Card(
                      child: Column(
                        children: [
                          for (var i = 0; i < postResults.length; i++) ...[
                            ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Color(
                                  postResults[i].avatarColorValue,
                                ),
                                child: Text(
                                  postResults[i].authorInitials,
                                  style: const TextStyle(
                                    color: AppColors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              title: Text(
                                postResults[i].title ??
                                    postResults[i].authorName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                '${postResults[i].authorName} • ${postResults[i].type.label} • ${postResults[i].dateLabel}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () {
                                ref
                                    .read(recentSearchesProvider.notifier)
                                    .record(_query);
                                context.go(RoutePaths.community);
                              },
                            ),
                            if (i != postResults.length - 1) const Divider(),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
