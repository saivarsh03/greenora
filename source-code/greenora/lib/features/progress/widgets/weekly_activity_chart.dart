import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';

/// Clean Material 3 weekly activity bar chart painted with rounded columns.
class WeeklyActivityChart extends StatelessWidget {
  const WeeklyActivityChart({
    required this.values,
    this.labels = const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    super.key,
  });

  final List<double> values;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;
    final maxVal = values.fold<double>(
      1.0,
      (prev, e) => e > prev ? e : prev,
    );

    return SizedBox(
      height: 148,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++) ...[
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    values[i].round().toString(),
                    style: textTheme.labelSmall?.copyWith(
                      color: i == values.length - 1
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Flexible(
                    child: Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(maxWidth: 28),
                      height: 92,
                      alignment: Alignment.bottomCenter,
                      decoration: BoxDecoration(
                        color: eco.creamSurface,
                        borderRadius: AppSpacing.borderRadiusPill,
                      ),
                      child: FractionallySizedBox(
                        heightFactor: (values[i] / maxVal).clamp(0.12, 1.0),
                        widthFactor: 1.0,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: i == values.length - 1
                                ? colorScheme.primary
                                : colorScheme.secondary,
                            borderRadius: AppSpacing.borderRadiusPill,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    i < labels.length ? labels[i] : '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      fontWeight: i == values.length - 1
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: i == values.length - 1
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (i != values.length - 1) const SizedBox(width: AppSpacing.xs),
          ],
        ],
      ),
    );
  }
}
