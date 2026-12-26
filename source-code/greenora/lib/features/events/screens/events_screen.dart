import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../core/widgets/eco_image.dart';
import '../../../data/datasources/events_seed_data.dart';
import '../../../data/models/activity_event.dart';
import '../providers/events_providers.dart';
import '../widgets/activity_event_card.dart';

enum _EventSectionFilter { all, upcoming, completed }

/// Full-screen Activities & Events screen displaying gardening events with
/// cover photos, dates, locations, descriptions, and Upcoming/Completed sections.
class EventsScreen extends ConsumerStatefulWidget {
  const EventsScreen({super.key});

  @override
  ConsumerState<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends ConsumerState<EventsScreen> {
  _EventSectionFilter _sectionFilter = _EventSectionFilter.all;
  ActivityCategory? _selectedCategory;

  void _toggleRsvp(ActivityEvent event) {
    final isNowGoing = ref.read(eventRsvpProvider.notifier).toggle(event.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            isNowGoing
                ? 'RSVP confirmed for ${event.title}'
                : 'Removed RSVP for ${event.title}',
          ),
        ),
      );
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
            final isGoing = ref.watch(eventRsvpProvider).contains(event.id);
            final totalAttendees = event.attendeeCount + (isGoing ? 1 : 0);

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
                            event.isCompleted ? 'Completed' : 'Upcoming',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(event.title, style: textTheme.headlineSmall),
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
                        'Hosted by ${event.hostName} • $totalAttendees ${event.isCompleted ? 'attended' : 'going'}',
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
                        child: isGoing
                            ? OutlinedButton.icon(
                                onPressed: () {
                                  _toggleRsvp(event);
                                  Navigator.of(sheetContext).pop();
                                },
                                icon: const Icon(Icons.check_rounded),
                                label: const Text('Cancel RSVP'),
                              )
                            : FilledButton.icon(
                                onPressed: () {
                                  _toggleRsvp(event);
                                  Navigator.of(sheetContext).pop();
                                },
                                icon: const Icon(Icons.event_available_rounded),
                                label: const Text('RSVP for Event'),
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
    final rsvpIds = ref.watch(eventRsvpProvider);

    final upcoming = _filterByCategory(EventsSeedData.upcoming);
    final completed = _filterByCategory(EventsSeedData.completed);

    final showUpcoming =
        _sectionFilter == _EventSectionFilter.all ||
        _sectionFilter == _EventSectionFilter.upcoming;
    final showCompleted =
        _sectionFilter == _EventSectionFilter.all ||
        _sectionFilter == _EventSectionFilter.completed;

    final nothingVisible =
        (!showUpcoming || upcoming.isEmpty) &&
        (!showCompleted || completed.isEmpty);

    return Scaffold(
      appBar: AppBar(title: const Text('Activities & Events')),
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
                        isGoing: rsvpIds.contains(event.id),
                        onTap: () => _showEventDetailSheet(event),
                        onRsvpToggle: event.isUpcoming
                            ? () => _toggleRsvp(event)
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
                    isGoing: rsvpIds.contains(events[i].id),
                    onTap: () => _showEventDetailSheet(events[i]),
                    onRsvpToggle: events[i].isUpcoming
                        ? () => _toggleRsvp(events[i])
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
                    'Join workshops, planting drives, and community harvests',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Upcoming / Completed / All segmented switch
                  SegmentedButton<_EventSectionFilter>(
                    segments: const [
                      ButtonSegment(
                        value: _EventSectionFilter.all,
                        label: Text('All'),
                      ),
                      ButtonSegment(
                        value: _EventSectionFilter.upcoming,
                        label: Text('Upcoming'),
                      ),
                      ButtonSegment(
                        value: _EventSectionFilter.completed,
                        label: Text('Completed'),
                      ),
                    ],
                    selected: {_sectionFilter},
                    onSelectionChanged: (selection) {
                      setState(() => _sectionFilter = selection.first);
                    },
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
                              Icons.event_busy_outlined,
                              size: 46,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'No events match this filter',
                              style: textTheme.titleMedium,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            OutlinedButton(
                              onPressed: () => setState(() {
                                _sectionFilter = _EventSectionFilter.all;
                                _selectedCategory = null;
                              }),
                              child: const Text('Show all events'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else ...[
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
