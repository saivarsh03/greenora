import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/config/app_config.dart';
import '../../../app/router/route_names.dart';
import '../../../app/theme/theme.dart';
import '../../../data/datasources/home_seed_data.dart';
import '../../../data/models/garden_dashboard_models.dart';
import '../widgets/widgets.dart';

/// Greenora Home dashboard — Tab 1 of the primary navigation shell.
///
/// Features welcome greeting, gardening hero image carousel, live search bar,
/// responsive garden statistics, quick actions, featured gardens, upcoming
/// events with RSVP toggle, and recent announcements.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey _eventsSectionKey = GlobalKey();
  final GlobalKey _announcementsSectionKey = GlobalKey();

  final Set<String> _favoriteGardenIds = {'g-rooftop'};
  final Set<String> _rsvpEventIds = {};
  final Set<String> _readAnnouncementIds = {'a-workshop'};

  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _unreadCount => HomeSeedData.announcements
      .where((a) => !_readAnnouncementIds.contains(a.id))
      .length;

  void _toggleFavorite(String gardenId) {
    setState(() {
      if (!_favoriteGardenIds.add(gardenId)) {
        _favoriteGardenIds.remove(gardenId);
      }
    });
  }

  void _toggleRsvp(GardenEvent event) {
    final added = !_rsvpEventIds.contains(event.id);
    setState(() {
      if (added) {
        _rsvpEventIds.add(event.id);
      } else {
        _rsvpEventIds.remove(event.id);
      }
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added
                ? 'RSVP confirmed for ${event.title}'
                : 'Removed RSVP for ${event.title}',
          ),
        ),
      );
  }

  void _markAnnouncementRead(String id) {
    setState(() => _readAnnouncementIds.add(id));
  }

  void _scrollToSection(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _handleHeroCta(int index) {
    switch (index) {
      case 0:
        context.go(RoutePaths.explore);
      case 1:
        context.go(RoutePaths.learn);
      default:
        context.go(RoutePaths.community);
    }
  }

  void _showGardenDetailSheet(FeaturedGarden garden) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final textTheme = Theme.of(sheetContext).textTheme;
        final colorScheme = Theme.of(sheetContext).colorScheme;
        final eco = sheetContext.ecoColors;
        final isFav = _favoriteGardenIds.contains(garden.id);

        return SafeArea(
          child: Padding(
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
                ClipRRect(
                  borderRadius: AppSpacing.borderRadiusLg,
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Image.asset(
                      garden.imageAsset,
                      fit: BoxFit.cover,
                      errorBuilder: (context, _, _) => Container(
                        color: eco.sageSurface,
                        child: Icon(
                          Icons.park_outlined,
                          size: 48,
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        garden.name,
                        style: textTheme.headlineSmall,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        _toggleFavorite(garden.id);
                        Navigator.of(sheetContext).pop();
                      },
                      icon: Icon(
                        isFav
                            ? Icons.favorite_rounded
                            : Icons.favorite_outline_rounded,
                        color: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                Text(
                  '${garden.location} • ${garden.distanceLabel} • ★ ${garden.rating.toStringAsFixed(1)}',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(garden.description, style: textTheme.bodyLarge),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final h in garden.highlights)
                      Chip(label: Text(h)),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      context.go(RoutePaths.explore);
                    },
                    icon: const Icon(Icons.explore_rounded),
                    label: const Text('Open in Explore'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showLogActivitySheet() {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        final textTheme = Theme.of(sheetContext).textTheme;
        final actions = [
          (Icons.water_drop_outlined, 'Logged morning watering'),
          (Icons.compost_rounded, 'Added compost batch'),
          (Icons.yard_outlined, 'Planted new seedlings'),
        ];

        return SafeArea(
          child: Padding(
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
                Text('Quick Garden Log', style: textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  'Record today’s care activity in one tap.',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                for (final entry in actions)
                  ListTile(
                    leading: Icon(entry.$1),
                    title: Text(entry.$2),
                    trailing: const Icon(Icons.add_circle_outline_rounded),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(SnackBar(content: Text(entry.$2)));
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _greetingPrefix() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning, Gardener';
    if (hour < 17) return 'Good afternoon, Gardener';
    return 'Good evening, Gardener';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final query = _searchQuery.trim().toLowerCase();

    final filteredGardens = query.isEmpty
        ? HomeSeedData.featuredGardens
        : HomeSeedData.featuredGardens
              .where(
                (g) =>
                    g.name.toLowerCase().contains(query) ||
                    g.location.toLowerCase().contains(query) ||
                    g.tag.toLowerCase().contains(query),
              )
              .toList();

    final filteredEvents = query.isEmpty
        ? HomeSeedData.upcomingEvents
        : HomeSeedData.upcomingEvents
              .where(
                (e) =>
                    e.title.toLowerCase().contains(query) ||
                    e.location.toLowerCase().contains(query) ||
                    e.category.toLowerCase().contains(query),
              )
              .toList();

    final filteredAnnouncements = query.isEmpty
        ? HomeSeedData.announcements
        : HomeSeedData.announcements
              .where(
                (a) =>
                    a.title.toLowerCase().contains(query) ||
                    a.message.toLowerCase().contains(query) ||
                    a.category.toLowerCase().contains(query),
              )
              .toList();

    final noResults =
        query.isNotEmpty &&
        filteredGardens.isEmpty &&
        filteredEvents.isEmpty &&
        filteredAnnouncements.isEmpty;

    final quickActions = [
      HomeQuickAction(
        label: 'Log Care',
        icon: Icons.add_circle_outline_rounded,
        isHighlighted: true,
        onTap: _showLogActivitySheet,
      ),
      HomeQuickAction(
        label: 'Gardens',
        icon: Icons.explore_outlined,
        onTap: () => context.go(RoutePaths.explore),
      ),
      HomeQuickAction(
        label: 'Events',
        icon: Icons.event_outlined,
        onTap: () => _scrollToSection(_eventsSectionKey),
      ),
      HomeQuickAction(
        label: 'Community',
        icon: Icons.groups_outlined,
        onTap: () => context.go(RoutePaths.community),
      ),
      HomeQuickAction(
        label: 'Learn',
        icon: Icons.menu_book_outlined,
        onTap: () => context.go(RoutePaths.learn),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: AppSpacing.borderRadiusSm,
              ),
              child: Icon(
                Icons.eco_rounded,
                color: colorScheme.primary,
                size: AppSpacing.iconSm + 2,
              ),
            ),
            const SizedBox(width: AppSpacing.xs + 2),
            const Text(AppConfig.appName),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => _scrollToSection(_announcementsSectionKey),
            tooltip: 'Announcements',
            icon: Badge.count(
              count: _unreadCount,
              isLabelVisible: _unreadCount > 0,
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 820;
          final heroHeight = isWide ? 300.0 : 268.0;

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.maxContentWidth,
              ),
              child: ListView(
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? AppSpacing.xl : AppSpacing.screenPadding,
                  vertical: AppSpacing.md,
                ),
                children: [
                  // Welcome Message
                  Text(_greetingPrefix(), style: textTheme.bodyMedium),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    'Make today a little greener',
                    style: textTheme.headlineLarge,
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Search Bar
                  TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _searchQuery = value),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search gardens, events, announcements...',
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
                        borderSide: BorderSide(
                          color: context.ecoColors.cardBorder,
                        ),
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
                  const SizedBox(height: AppSpacing.lg),

                  if (noResults)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Column(
                          children: [
                            Icon(
                              Icons.search_off_rounded,
                              size: 44,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'No matches for "$_searchQuery"',
                              style: textTheme.titleMedium,
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              'Try searching for rooftop, compost, or workshop.',
                              textAlign: TextAlign.center,
                              style: textTheme.bodyMedium,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            OutlinedButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                              child: const Text('Clear search'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else ...[
                    // Hero Gardening Banner (hidden only during narrow active search)
                    if (query.isEmpty) ...[
                      HomeHeroBanner(
                        slides: HomeSeedData.heroSlides,
                        height: heroHeight,
                        onCtaPressed: _handleHeroCta,
                      ),
                      const SizedBox(height: AppSpacing.sectionGap),

                      // Garden Statistics
                      const _SectionHeader(title: 'Garden Statistics'),
                      const SizedBox(height: AppSpacing.sm),
                      const HomeStatGrid(stats: HomeSeedData.stats),
                      const SizedBox(height: AppSpacing.sectionGap),

                      // Quick Actions
                      const _SectionHeader(title: 'Quick Actions'),
                      const SizedBox(height: AppSpacing.sm),
                      HomeQuickActions(actions: quickActions),
                      const SizedBox(height: AppSpacing.sectionGap),
                    ],

                    // Featured Gardens
                    if (filteredGardens.isNotEmpty) ...[
                      _SectionHeader(
                        title: 'Featured Gardens',
                        actionLabel: 'See all',
                        onAction: () => context.go(RoutePaths.explore),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      if (isWide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var i = 0; i < filteredGardens.length; i++) ...[
                              Expanded(
                                child: FeaturedGardenCard(
                                  garden: filteredGardens[i],
                                  isFavorite: _favoriteGardenIds.contains(
                                    filteredGardens[i].id,
                                  ),
                                  onFavoriteToggle: () =>
                                      _toggleFavorite(filteredGardens[i].id),
                                  onTap: () => _showGardenDetailSheet(
                                    filteredGardens[i],
                                  ),
                                ),
                              ),
                              if (i != filteredGardens.length - 1)
                                const SizedBox(width: AppSpacing.md),
                            ],
                          ],
                        )
                      else
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          clipBehavior: Clip.none,
                          child: Row(
                            children: [
                              for (
                                var i = 0;
                                i < filteredGardens.length;
                                i++
                              ) ...[
                                SizedBox(
                                  width: 278,
                                  child: FeaturedGardenCard(
                                    garden: filteredGardens[i],
                                    isFavorite: _favoriteGardenIds.contains(
                                      filteredGardens[i].id,
                                    ),
                                    onFavoriteToggle: () =>
                                        _toggleFavorite(filteredGardens[i].id),
                                    onTap: () => _showGardenDetailSheet(
                                      filteredGardens[i],
                                    ),
                                  ),
                                ),
                                if (i != filteredGardens.length - 1)
                                  const SizedBox(width: AppSpacing.sm + 2),
                              ],
                            ],
                          ),
                        ),
                      const SizedBox(height: AppSpacing.sectionGap),
                    ],

                    // Upcoming Events + Recent Announcements (side-by-side on wide web)
                    if (isWide &&
                        filteredEvents.isNotEmpty &&
                        filteredAnnouncements.isNotEmpty)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _EventsSection(
                              sectionKey: _eventsSectionKey,
                              events: filteredEvents,
                              rsvpEventIds: _rsvpEventIds,
                              onRsvpToggle: _toggleRsvp,
                              onSeeAll: () =>
                                  context.go(RoutePaths.community),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            child: _AnnouncementsSection(
                              sectionKey: _announcementsSectionKey,
                              announcements: filteredAnnouncements,
                              readIds: _readAnnouncementIds,
                              onMarkRead: _markAnnouncementRead,
                            ),
                          ),
                        ],
                      )
                    else ...[
                      if (filteredEvents.isNotEmpty) ...[
                        _EventsSection(
                          sectionKey: _eventsSectionKey,
                          events: filteredEvents,
                          rsvpEventIds: _rsvpEventIds,
                          onRsvpToggle: _toggleRsvp,
                          onSeeAll: () => context.go(RoutePaths.community),
                        ),
                        const SizedBox(height: AppSpacing.sectionGap),
                      ],
                      if (filteredAnnouncements.isNotEmpty)
                        _AnnouncementsSection(
                          sectionKey: _announcementsSectionKey,
                          announcements: filteredAnnouncements,
                          readIds: _readAnnouncementIds,
                          onMarkRead: _markAnnouncementRead,
                        ),
                    ],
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

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}

class _EventsSection extends StatelessWidget {
  const _EventsSection({
    required this.sectionKey,
    required this.events,
    required this.rsvpEventIds,
    required this.onRsvpToggle,
    required this.onSeeAll,
  });

  final GlobalKey sectionKey;
  final List<GardenEvent> events;
  final Set<String> rsvpEventIds;
  final ValueChanged<GardenEvent> onRsvpToggle;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: sectionKey,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          title: 'Upcoming Events',
          actionLabel: 'All events',
          onAction: onSeeAll,
        ),
        const SizedBox(height: AppSpacing.sm),
        for (var i = 0; i < events.length; i++) ...[
          GardenEventCard(
            event: events[i],
            isGoing: rsvpEventIds.contains(events[i].id),
            onRsvpToggle: () => onRsvpToggle(events[i]),
          ),
          if (i != events.length - 1) const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}

class _AnnouncementsSection extends StatelessWidget {
  const _AnnouncementsSection({
    required this.sectionKey,
    required this.announcements,
    required this.readIds,
    required this.onMarkRead,
  });

  final GlobalKey sectionKey;
  final List<GardenAnnouncement> announcements;
  final Set<String> readIds;
  final ValueChanged<String> onMarkRead;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: sectionKey,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(title: 'Recent Announcements'),
        const SizedBox(height: AppSpacing.sm),
        for (var i = 0; i < announcements.length; i++) ...[
          AnnouncementCard(
            announcement: announcements[i],
            isUnread: !readIds.contains(announcements[i].id),
            onTap: () => onMarkRead(announcements[i].id),
          ),
          if (i != announcements.length - 1)
            const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}
