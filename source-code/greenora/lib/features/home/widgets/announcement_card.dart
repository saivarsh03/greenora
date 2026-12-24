import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../data/models/garden_dashboard_models.dart';

/// Recent announcement card with semantic category badge and read indicator.
class AnnouncementCard extends StatelessWidget {
  const AnnouncementCard({
    required this.announcement,
    required this.isUnread,
    required this.onTap,
    super.key,
  });

  final GardenAnnouncement announcement;
  final bool isUnread;
  final VoidCallback onTap;

  Color _toneColor(GreenoraColors eco) {
    return switch (announcement.tone) {
      AnnouncementTone.seasonal => eco.ecoPickup,
      AnnouncementTone.watering => eco.info,
      AnnouncementTone.workshop => eco.ecoRefill,
      AnnouncementTone.community => eco.ecoNursery,
    };
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final eco = context.ecoColors;
    final accent = _toneColor(eco);

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: AppSpacing.cardInsets,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: AppSpacing.borderRadiusMd,
                ),
                child: Icon(
                  announcement.icon,
                  color: accent,
                  size: AppSpacing.iconSm + 2,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.14),
                            borderRadius: AppSpacing.borderRadiusPill,
                          ),
                          child: Text(
                            announcement.category,
                            style: textTheme.labelSmall?.copyWith(
                              color: accent,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          announcement.timestampLabel,
                          style: textTheme.bodySmall,
                        ),
                        const Spacer(),
                        if (isUnread)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      announcement.title,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: isUnread
                            ? FontWeight.w700
                            : FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      announcement.message,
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
  }
}
