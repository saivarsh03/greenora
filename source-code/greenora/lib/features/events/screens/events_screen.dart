import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../core/widgets/eco_image.dart';
import '../../../data/datasources/events_seed_data.dart';
import '../../../data/models/activity_event.dart';
import '../providers/events_providers.dart';
import '../widgets/activity_event_card.dart';

enum _EventSectionFilter { all, upcoming, registered, completed }

/// Full-screen Activities & Events screen supporting browsing upcoming and
/// completed events, registering locally, viewing registered events, and
/// cancelling registration with a confirmation dialog.
class EventsScreen extends ConsumerStatefulWidget {
  const EventsScreen({super.key});

  @override
  ConsumerState<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends ConsumerState<EventsScreen> {
  _EventSectionFilter _sectionFilter = _EventSectionFilter.all;
  ActivityCategory? _selectedCategory;

  void _registerForEvent(ActivityEvent event) {
    final added = ref
        .read(eventRegistrationsProvider.notifier)
        .register(event.id);
    if (!added) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Registered for ${event.title}!'),
          action: SnackBarAction(
            label: 'My Events',
            onPressed: () {
              if (mounted) {
                setState(() {
                  _sectionFilter = _EventSectionFilter.registered;
                  _selectedCategory = null;
                });
              }
            },
          ),
        ),
      );
  }

  Future<bool> _confirmAndCancelRegistration(ActivityEvent event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel registration?'),
        content: Text(
          'Your spot for "${event.title}" on ${event.dateLabel} will be released. You can register again anytime if spots remain.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep Spot'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Cancel Registration'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      ref.read(eventRegistrationsProvider.notifier).cancel(event.id);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Registration cancelled for ${event.title}')),
        );
      return true;
    }
    return false;
  }

  String _formatRegistrationDate(String? iso) {
    if (iso == null) return 'Registered';
    final parsed = DateTime.tryParse(iso);
    if (parsed == null) return 'Registered';
    return 'Registered on ${DateFormat('MMM d, y').format(parsed)}';
  }

  void _showEventDetailSheet(ActivityEvent event) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Consumer(
          builder: (context, ref, _) {
            final textTheme = Theme.of(sheetContext).textTheme;
            final colorScheme = Theme.of(sheetContext).colorScheme;
            final eco = sheetContext.ecoColors;
            final registrations = ref.watch(eventRegistrationsProvider);
            final isRegistered = registrations.containsKey(event.id);
            final registeredAt = registrations[event.id];
            final totalAttendees = event.attendeeCount + (isRegistered ? 1 : 0);
            final spotsRemaining =
                (event.spotsLeft - (isRegistered ? 1 : 0)).clamp(0, 999);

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
                    AspectRatio(
                      aspectRatio: 16 / 9,
                      child: EcoImage(
                        source: event.imageAsset,
                        borderRadius: AppSpacing.borderRadiusLg,
                        semanticLabel: event.title,
                        fallbackIcon: event.category.icon,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        Chip(
                          avatar: Icon(event.category.icon, size: 16),
                          label: Text(event.category.label),
                        ),
                        Chip(
                          label: Text(
                            event.isCompleted
                                ? 'Completed'
                                : (isRegistered ? 'Registered' : 'Upcoming'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(event.title, style: textTheme.headlineSmall),
                    if (isRegistered) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Row(
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            size: 16,
                            color: eco.success,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _formatRegistrationDate(registeredAt),
                            style: textTheme.labelMedium?.copyWith(
                              color: eco.success,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: Icon(
                        Icons.calendar_today_rounded,
                        size: 18,
                        color: colorScheme.primary,
                      ),
                      title: Text('${event.dateLabel} • ${event.timeLabel}'),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: colorScheme.primary,
                      ),
                      title: Text(event.location),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: Icon(
                        Icons.person_outline_rounded,
                        size: 18,
                        color: colorScheme.primary,
                      ),
                      title: Text(
                        event.isCompleted
                            ? 'Hosted by ${event.hostName} • $totalAttendees attended'
                            : 'Hosted by ${event.hostName} • $totalAttendees going ($spotsRemaining spots left)',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(event.description, style: textTheme.bodyLarge),
                    if (event.recapNote != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Card(
                        color: eco.sageSurface,
                        child: Padding(
                          padding: AppSpacing.cardInsets,
                          child: Row(
                            children: [
                              Icon(
                                Icons.eco_rounded,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  event.recapNote!,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSecondaryContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (event.whatToBring.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text('What to bring', style: textTheme.titleSmall),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final item in event.whatToBring)
                            Chip(label: Text(item)),
                        ],
                      ),
                    ],
                    if (event.isUpcoming) ...[
                      const SizedBox(height: AppSpacing.lg),
                      SizedBox(
                        width: double.infinity,
                        child: isRegistered
                            ? OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: colorScheme.error,
                                  side: BorderSide(color: colorScheme.error),
                                ),
                                onPressed: () async {
                                  final cancelled =
                                      await _confirmAndCancelRegistration(
                                        event,
                                      );
                                  if (cancelled && sheetContext.mounted) {
                                    Navigator.of(sheetContext).pop();
                                  }
                                },
                                icon: const Icon(Icons.cancel_outlined),
                                label: const Text('Cancel Registration'),
                              )
                            : FilledButton.icon(
                                onPressed: spotsRemaining > 0
                                    ? () {
                                        _registerForEvent(event);
                                        Navigator.of(sheetContext).pop();
                                      }
                                    : null,
                                icon: const Icon(Icons.how_to_reg_rounded),
                                label: Text(
                                  spotsRemaining > 0
                                      ? 'Register for Event'
                                      : 'Event Full',
                                ),
                              ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  List<ActivityEvent> _filterByCategory(List<ActivityEvent> items) {
    if (_selectedCategory == null) return items;
    return items.where((e) => e.category == _selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;
    final registrations = ref.watch(eventRegistrationsProvider);
    final registeredIds = registrations.keys.toSet();

    final upcoming = _filterByCategory(EventsSeedData.upcoming);
    final completed = _filterByCategory(EventsSeedData.completed);
    final registered = _filterByCategory(
      EventsSeedData.upcoming
          .where((e) => registeredIds.contains(e.id))
          .toList(),
    );

    final showUpcoming =
        _sectionFilter == _EventSectionFilter.all ||
        _sectionFilter == _EventSectionFilter.upcoming;
    final showRegistered = _sectionFilter == _EventSectionFilter.registered;
    final showCompleted =
        _sectionFilter == _EventSectionFilter.all ||
        _sectionFilter == _EventSectionFilter.completed;

    final nothingVisible =
        (showRegistered && registered.isEmpty) ||
        (!showRegistered &&
            (!showUpcoming || upcoming.isEmpty) &&
            (!showCompleted || completed.isEmpty));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Activities & Events'),
        actions: [
          IconButton(
            tooltip: 'My registered events',
            onPressed: () {
              setState(() {
                _sectionFilter = _EventSectionFilter.registered;
                _selectedCategory = null;
              });
            },
            icon: Badge.count(
              count: registeredIds.length,
              isLabelVisible: registeredIds.isNotEmpty,
              child: const Icon(Icons.event_available_rounded),
            ),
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

          Widget buildGrid(List<ActivityEvent> events) {
            if (isWide) {
              return Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                children: [
                  for (final event in events)
                    SizedBox(
                      width: (effectiveWidth - AppSpacing.md) / 2,
                      child: ActivityEventCard(
                        event: event,
                        isRegistered: registeredIds.contains(event.id),
                        onTap: () => _showEventDetailSheet(event),
                        onRegister: event.isUpcoming
                            ? () => _registerForEvent(event)
                            : null,
                        onCancelRegistration: event.isUpcoming
                            ? () => _confirmAndCancelRegistration(event)
                            : null,
                      ),
                    ),
                ],
              );
            }
            return Column(
              children: [
                for (var i = 0; i < events.length; i++) ...[
                  ActivityEventCard(
                    event: events[i],
                    isRegistered: registeredIds.contains(events[i].id),
                    onTap: () => _showEventDetailSheet(events[i]),
                    onRegister: events[i].isUpcoming
                        ? () => _registerForEvent(events[i])
                        : null,
                    onCancelRegistration: events[i].isUpcoming
                        ? () => _confirmAndCancelRegistration(events[i])
                        : null,
                  ),
                  if (i != events.length - 1)
                    const SizedBox(height: AppSpacing.md),
                ],
              ],
            );
          }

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
                    'Register for workshops, planting drives, and community harvests',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Quick registered summary banner when user has registrations
                  if (registeredIds.isNotEmpty &&
                      _sectionFilter != _EventSectionFilter.registered) ...[
                    Card(
                      color: eco.sageSurface,
                      child: ListTile(
                        leading: Icon(
                          Icons.how_to_reg_rounded,
                          color: colorScheme.primary,
                        ),
                        title: Text(
                          '${registeredIds.length} registered ${registeredIds.length == 1 ? 'event' : 'events'}',
                          style: textTheme.titleSmall,
                        ),
                        subtitle: const Text('Tap to view or cancel anytime'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => setState(() {
                          _sectionFilter = _EventSectionFilter.registered;
                          _selectedCategory = null;
                        }),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],

                  // All / Upcoming / Registered / Completed segmented switch
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    child: SegmentedButton<_EventSectionFilter>(
                      segments: [
                        const ButtonSegment(
                          value: _EventSectionFilter.all,
                          label: Text('All'),
                        ),
                        const ButtonSegment(
                          value: _EventSectionFilter.upcoming,
                          label: Text('Upcoming'),
                        ),
                        ButtonSegment(
                          value: _EventSectionFilter.registered,
                          label: Text('Registered (${registeredIds.length})'),
                        ),
                        const ButtonSegment(
                          value: _EventSectionFilter.completed,
                          label: Text('Completed'),
                        ),
                      ],
                      selected: {_sectionFilter},
                      onSelectionChanged: (selection) {
                        setState(() => _sectionFilter = selection.first);
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  // Category filter chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    child: Row(
                      children: [
                        FilterChip(
                          label: const Text('All Types'),
                          selected: _selectedCategory == null,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = null),
                        ),
                        for (final category in ActivityCategory.values) ...[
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
                  const SizedBox(height: AppSpacing.lg),

                  if (nothingVisible)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Column(
                          children: [
                            Icon(
                              showRegistered
                                  ? Icons.event_note_outlined
                                  : Icons.event_busy_outlined,
                              size: 46,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              showRegistered
                                  ? 'No registered events yet'
                                  : 'No events match this filter',
                              style: textTheme.titleMedium,
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              showRegistered
                                  ? 'Browse upcoming gardening activities and tap Register to reserve your spot.'
                                  : 'Try selecting another tab or event category.',
                              textAlign: TextAlign.center,
                              style: textTheme.bodyMedium,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            OutlinedButton(
                              onPressed: () => setState(() {
                                _sectionFilter = showRegistered
                                    ? _EventSectionFilter.upcoming
                                    : _EventSectionFilter.all;
                                _selectedCategory = null;
                              }),
                              child: Text(
                                showRegistered
                                    ? 'Browse upcoming events'
                                    : 'Show all events',
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (showRegistered) ...[
                    _EventSectionHeader(
                      title: 'My Registered Events',
                      count: registered.length,
                      icon: Icons.how_to_reg_rounded,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    buildGrid(registered),
                  ] else ...[
                    if (showUpcoming && upcoming.isNotEmpty) ...[
                      _EventSectionHeader(
                        title: 'Upcoming Events',
                        count: upcoming.length,
                        icon: Icons.event_available_rounded,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      buildGrid(upcoming),
                      const SizedBox(height: AppSpacing.sectionGap),
                    ],
                    if (showCompleted && completed.isNotEmpty) ...[
                      _EventSectionHeader(
                        title: 'Completed Events',
                        count: completed.length,
                        icon: Icons.task_alt_rounded,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      buildGrid(completed),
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

class _EventSectionHeader extends StatelessWidget {
  const _EventSectionHeader({
    required this.title,
    required this.count,
    required this.icon,
  });

  final String title;
  final int count;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;

    return Row(
      children: [
        Icon(icon, color: colorScheme.primary, size: 22),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(title, style: textTheme.titleLarge),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs + 2,
            vertical: 3,
          ),
          decoration: BoxDecoration(
            color: eco.sageSurface,
            borderRadius: AppSpacing.borderRadiusPill,
          ),
          child: Text(
            '$count',
            style: textTheme.labelSmall?.copyWith(
              color: colorScheme.onSecondaryContainer,
            ),
          ),
        ),
      ],
    );
  }
}
