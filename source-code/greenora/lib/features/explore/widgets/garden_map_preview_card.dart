import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../data/models/garden.dart';

/// Offline-safe interactive styled map preview card with pin marker, address,
/// coordinates, and a working "Get Directions" action sheet.
class GardenMapPreviewCard extends StatelessWidget {
  const GardenMapPreviewCard({
    required this.garden,
    super.key,
  });

  final Garden garden;

  void _showDirectionsSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final textTheme = Theme.of(sheetContext).textTheme;
        final colorScheme = Theme.of(sheetContext).colorScheme;
        final eco = sheetContext.ecoColors;
        final walkMinutes = (garden.distanceKm * 12).round().clamp(4, 90);
        final bikeMinutes = (garden.distanceKm * 4).round().clamp(2, 45);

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
                Text('Directions to ${garden.name}', style: textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.xxs),
                Text(garden.address, style: textTheme.bodyMedium),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: Card(
                        color: eco.sageSurface,
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.directions_walk_rounded,
                                size: 18,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '$walkMinutes min walk',
                                style: textTheme.labelMedium?.copyWith(
                                  color: colorScheme.onSecondaryContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Card(
                        color: eco.creamSurface,
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.directions_bike_rounded,
                                size: 18,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '$bikeMinutes min ride',
                                style: textTheme.labelMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.my_location_rounded),
                  title: const Text('GPS Coordinates'),
                  subtitle: Text(garden.coordinatesLabel),
                  trailing: TextButton(
                    onPressed: () {
                      Clipboard.setData(
                        ClipboardData(text: garden.coordinatesLabel),
                      );
                      Navigator.of(sheetContext).pop();
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(
                            content: Text('Coordinates copied to clipboard'),
                          ),
                        );
                    },
                    child: const Text('Copy'),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      Clipboard.setData(
                        ClipboardData(text: garden.directionsUrl),
                      );
                      Navigator.of(sheetContext).pop();
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Google Maps directions link copied to clipboard',
                            ),
                          ),
                        );
                    },
                    icon: const Icon(Icons.directions_rounded),
                    label: const Text('Copy Maps Link'),
                  ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 170,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(
                  painter: _BotanicalMapPainter(isDark: isDark),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          shape: BoxShape.circle,
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x33000000),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(
                          garden.category.icon,
                          color: colorScheme.onPrimary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: (isDark
                                  ? AppColors.surfaceDark
                                  : AppColors.white)
                              .withValues(alpha: 0.94),
                          borderRadius: AppSpacing.borderRadiusPill,
                        ),
                        child: Text(
                          garden.location,
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  right: AppSpacing.sm,
                  bottom: AppSpacing.xs,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryDark.withValues(alpha: 0.78),
                      borderRadius: AppSpacing.borderRadiusPill,
                    ),
                    child: Text(
                      garden.coordinatesLabel,
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: AppSpacing.cardInsets,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(garden.address, style: textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  '${garden.distanceLabel} away • Offline preview',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _showDirectionsSheet(context),
                    icon: const Icon(Icons.directions_rounded),
                    label: const Text('Get Directions'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BotanicalMapPainter extends CustomPainter {
  const _BotanicalMapPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()
      ..color = isDark ? const Color(0xFF1A2820) : const Color(0xFFEDE7DA);
    canvas.drawRect(Offset.zero & size, bg);

    // Soft park blocks
    final parkPaint = Paint()
      ..color = isDark ? const Color(0xFF233A2C) : const Color(0xFFD3E3D1);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.06, size.height * 0.1, size.width * 0.28, size.height * 0.34),
        const Radius.circular(14),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.62, size.height * 0.44, size.width * 0.32, size.height * 0.42),
        const Radius.circular(16),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.36, size.height * 0.16, size.width * 0.28, size.height * 0.5),
        const Radius.circular(20),
      ),
      parkPaint,
    );

    // Winding cream/white roads
    final roadPaint = Paint()
      ..color = isDark ? const Color(0xFF2E4035) : const Color(0xFFFFFFFF)
      ..strokeWidth = 7
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final hRoad = Path()
      ..moveTo(0, size.height * 0.68)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.56,
        size.width,
        size.height * 0.72,
      );
    canvas.drawPath(hRoad, roadPaint);

    final vRoad = Path()
      ..moveTo(size.width * 0.32, 0)
      ..lineTo(size.width * 0.36, size.height);
    canvas.drawPath(vRoad, roadPaint);

    final dRoad = Path()
      ..moveTo(size.width * 0.68, 0)
      ..lineTo(size.width * 0.58, size.height);
    canvas.drawPath(dRoad, roadPaint..strokeWidth = 4.5);

    // Subtle stream curve
    final waterPaint = Paint()
      ..color = isDark ? const Color(0xFF1F4756) : const Color(0xFFBDD8E4)
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final stream = Path()
      ..moveTo(0, size.height * 0.34)
      ..cubicTo(
        size.width * 0.25,
        size.height * 0.18,
        size.width * 0.6,
        size.height * 0.42,
        size.width,
        size.height * 0.2,
      );
    canvas.drawPath(stream, waterPaint);
  }

  @override
  bool shouldRepaint(covariant _BotanicalMapPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
