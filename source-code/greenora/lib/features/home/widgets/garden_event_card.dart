import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../data/models/garden_dashboard_models.dart';

/// Upcoming gardening event card with date badge and interactive RSVP toggle.
class GardenEventCard extends StatelessWidget {
  const GardenEventCard({
    required this.event,
    required this.isGoing,
    required this.onRsvpToggle,
    super.key,
  });

  final GardenEvent event;
  final bool isGoing;
  final VoidCallback onRsvpToggle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;

    return Card(
      child: Padding(
        padding: AppSpacing.cardInsets,
        child: Row(
          children: [
            Container(
              width: 58,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs + 2),
              decoration: BoxDecoration(
                color: eco.sageSurface,
                borderRadius: AppSpacing.borderRadiusMd,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    event.monthLabel,
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.primary,
                      letterSpacing: 0.8,
                    ),
                  ),
                  Text(
                    event.dayLabel,
                    style: textTheme.headlineSmall?.copyWith(
                      color: colorScheme.onSecondaryContainer,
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
                    event.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 14,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          event.timeLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(
                        Icons.place_outlined,
                        size: 14,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${event.location} • ${event.spotsLeft} spots left',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            isGoing
                ? FilledButton.tonalIcon(
                    onPressed: onRsvpToggle,
                    style: FilledButton.styleFrom(
                      backgroundColor: eco.sageSurface,
                      foregroundColor: colorScheme.primary,
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                      ),
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppSpacing.borderRadiusPill,
                      ),
                    ),
                    icon: const Icon(Icons.check_rounded, size: 16),
                    label: const Text('Going'),
                  )
                : OutlinedButton(
                    onPressed: onRsvpToggle,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                    ),
                    child: const Text('RSVP'),
                  ),
          ],
        ),
      ),
    );
  }
}
