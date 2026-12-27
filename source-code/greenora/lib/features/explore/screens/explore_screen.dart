import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/route_names.dart';
import '../../../app/theme/theme.dart';
import '../../../core/widgets/eco_feedback.dart';
import '../../../core/widgets/eco_state_views.dart';
import '../../../data/datasources/gardens_seed_data.dart';
import '../../../data/models/garden.dart';
import '../providers/explore_providers.dart';
import '../widgets/garden_explore_card.dart';

/// Explore Gardens screen — Tab 2 of the primary navigation shell.
///
/// Includes live search, category filter chips, favorites filter, sorting
/// options, interactive favorites, and a button on each card to open details.
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  GardenCategory? _selectedCategory;
  bool _favoritesOnly = false;
  GardenSortOption _sortOption = GardenSortOption.recommended;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Garden> _filteredGardens(Set<String> favoriteIds) {
    final query = _searchQuery.trim().toLowerCase();

    final list = GardensSeedData.all.where((garden) {
      if (_favoritesOnly && !favoriteIds.contains(garden.id)) return false;
      if (_selectedCategory != null && garden.category != _selectedCategory) {
        return false;
      }
      if (query.isEmpty) return true;
      return garden.name.toLowerCase().contains(query) ||
          garden.location.toLowerCase().contains(query) ||
          garden.description.toLowerCase().contains(query) ||
          garden.category.label.toLowerCase().contains(query);
    }).toList();

    switch (_sortOption) {
      case GardenSortOption.recommended:
        return list;
      case GardenSortOption.ratingHigh:
        list.sort((a, b) => b.rating.compareTo(a.rating));
      case GardenSortOption.membersHigh:
        list.sort((a, b) => b.memberCount.compareTo(a.memberCount));
      case GardenSortOption.nearest:
        list.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    }
    return list;
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedCategory = null;
      _favoritesOnly = false;
      _sortOption = GardenSortOption.recommended;
    });
  }

  void _showSortSheet() {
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
                Text('Sort Gardens', style: textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.xs),
                for (final option in GardenSortOption.values)
                  ListTile(
                    leading: Icon(option.icon),
                    title: Text(option.label),
                    trailing: _sortOption == option
                        ? Icon(Icons.check_rounded, color: colorScheme.primary)
                        : null,
                    onTap: () {
                      setState(() => _sortOption = option);
                      Navigator.of(sheetContext).pop();
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;
    final favoriteIds = ref.watch(favoriteGardensProvider);
    final joinedIds = ref.watch(joinedGardensProvider);
    final visibleGardens = _filteredGardens(favoriteIds);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Gardens'),
        actions: [
          IconButton(
            tooltip: 'Open garden map',
            onPressed: () => context.pushNamed(RouteNames.gardenMap),
            icon: const Icon(Icons.map_outlined),
          ),
          IconButton(
            tooltip: 'Sort gardens',
            onPressed: _showSortSheet,
            icon: const Icon(Icons.sort_rounded),
          ),
          const SizedBox(width: AppSpacing.xxs),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 780;
          final horizontalPad = isWide
              ? AppSpacing.xl
              : AppSpacing.screenPadding;
          final effectiveWidth =
              constraints.maxWidth.clamp(0.0, AppSpacing.maxContentWidth) -
              (horizontalPad * 2);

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
                    'Discover sustainable swaps and local eco hubs',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Search bar
                  TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _searchQuery = value),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search by name, area, or category...',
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
                      focusedBorder: OutlineInputBorder(
                        borderRadius: AppSpacing.borderRadiusPill,
                        borderSide: BorderSide(
                          color: colorScheme.primary,
                          width: 1.6,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  // Category & Favorites filter chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    child: Row(
                      children: [
                        FilterChip(
                          label: const Text('All'),
                          selected:
                              _selectedCategory == null && !_favoritesOnly,
                          onSelected: (_) => setState(() {
                            _selectedCategory = null;
                            _favoritesOnly = false;
                          }),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        FilterChip(
                          avatar: Icon(
                            _favoritesOnly
                                ? Icons.favorite_rounded
                                : Icons.favorite_outline_rounded,
                            size: 16,
                            color: colorScheme.primary,
                          ),
                          label: Text('Favorites (${favoriteIds.length})'),
                          selected: _favoritesOnly,
                          onSelected: (selected) => setState(() {
                            _favoritesOnly = selected;
                          }),
                        ),
                        for (final category in GardenCategory.values) ...[
                          const SizedBox(width: AppSpacing.xs),
                          FilterChip(
                            label: Text(category.label),
                            selected: _selectedCategory == category,
                            onSelected: (selected) => setState(() {
                              _selectedCategory = selected ? category : null;
                            }),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Result count + active sort chip
                  Row(
                    children: [
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          child: Align(
                            key: ValueKey(visibleGardens.length),
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '${visibleGardens.length} ${visibleGardens.length == 1 ? 'garden' : 'gardens'}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleSmall,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      ActionChip(
                        avatar: Icon(_sortOption.icon, size: 16),
                        label: Text(_sortOption.label),
                        onPressed: _showSortSheet,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  if (visibleGardens.isEmpty)
                    EcoEmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No matching gardens found',
                      message:
                          'Try adjusting your search, category, or favorites filter.',
                      actionLabel: 'Reset filters',
                      onAction: _resetFilters,
                    )
                  else if (isWide)
                    Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.md,
                      children: [
                        for (final garden in visibleGardens)
                          SizedBox(
                            width: (effectiveWidth - AppSpacing.md) / 2,
                            child: GardenExploreCard(
                              garden: garden,
                              isFavorite: favoriteIds.contains(garden.id),
                              isJoined: joinedIds.contains(garden.id),
                              onFavoriteToggle: () {
                                final wasFav = favoriteIds.contains(garden.id);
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
                              onViewDetails: () => context.pushNamed(
                                RouteNames.gardenDetail,
                                pathParameters: {'gardenId': garden.id},
                              ),
                            ),
                          ),
                      ],
                    )
                  else
                    for (var i = 0; i < visibleGardens.length; i++) ...[
                      GardenExploreCard(
                        garden: visibleGardens[i],
                        isFavorite: favoriteIds.contains(visibleGardens[i].id),
                        isJoined: joinedIds.contains(visibleGardens[i].id),
                        onFavoriteToggle: () {
                          final garden = visibleGardens[i];
                          final wasFav = favoriteIds.contains(garden.id);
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
                        onViewDetails: () => context.pushNamed(
                          RouteNames.gardenDetail,
                          pathParameters: {'gardenId': visibleGardens[i].id},
                        ),
                      ),
                      if (i != visibleGardens.length - 1)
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
