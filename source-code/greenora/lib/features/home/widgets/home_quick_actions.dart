import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';

/// Quick action definition rendered as a rounded button tile on Home.
final class HomeQuickAction {
  const HomeQuickAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.isHighlighted = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool isHighlighted;
}

/// Responsive row/wrap of rounded quick action buttons.
class HomeQuickActions extends StatelessWidget {
  const HomeQuickActions({
    required this.actions,
    super.key,
  });

  final List<HomeQuickAction> actions;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 680) {
          return Row(
            children: [
              for (var i = 0; i < actions.length; i++) ...[
                Expanded(child: _QuickActionTile(action: actions[i])),
                if (i != actions.length - 1)
                  const SizedBox(width: AppSpacing.sm),
              ],
            ],
          );
        }

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: [
              for (var i = 0; i < actions.length; i++) ...[
                SizedBox(
                  width: 96,
                  child: _QuickActionTile(action: actions[i]),
                ),
                if (i != actions.length - 1)
                  const SizedBox(width: AppSpacing.sm),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({required this.action});

  final HomeQuickAction action;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;

    final backgroundColor = action.isHighlighted
        ? colorScheme.primary
        : Theme.of(context).cardTheme.color ?? colorScheme.surface;
    final iconBg = action.isHighlighted
        ? colorScheme.onPrimary.withValues(alpha: 0.16)
        : eco.sageSurface;
    final foreground = action.isHighlighted
        ? colorScheme.onPrimary
        : colorScheme.primary;
    final labelColor = action.isHighlighted
        ? colorScheme.onPrimary
        : colorScheme.onSurface;

    return Material(
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: AppSpacing.borderRadiusLg,
        side: BorderSide(
          color: action.isHighlighted ? colorScheme.primary : eco.cardBorder,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: action.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.sm + 2,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: AppSpacing.borderRadiusMd,
                ),
                child: Icon(
                  action.icon,
                  color: foreground,
                  size: AppSpacing.iconMd,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                action.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: textTheme.labelMedium?.copyWith(color: labelColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
