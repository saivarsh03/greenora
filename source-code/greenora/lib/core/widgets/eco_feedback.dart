import 'package:material_ui/material_ui.dart';

import '../../app/theme/theme.dart';

/// Shared Material 3 feedback utilities for Greenora (SnackBars and
/// confirmation dialogs) ensuring consistent iconography, colors, and shapes.
abstract final class EcoFeedback {
  /// Shows a themed success SnackBar with a check icon.
  static void showSuccess(
    BuildContext context,
    String message, {
    SnackBarAction? action,
    Duration duration = const Duration(seconds: 3),
  }) {
    final eco = context.ecoColors;
    _showSnackBar(
      context,
      message: message,
      icon: Icons.check_circle_rounded,
      iconColor: AppColors.cream,
      backgroundColor: eco.success,
      textColor: AppColors.white,
      action: action,
      duration: duration,
    );
  }

  /// Shows a themed error SnackBar with an error icon.
  static void showError(
    BuildContext context,
    String message, {
    SnackBarAction? action,
    Duration duration = const Duration(seconds: 4),
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    _showSnackBar(
      context,
      message: message,
      icon: Icons.error_outline_rounded,
      iconColor: colorScheme.onError,
      backgroundColor: colorScheme.error,
      textColor: colorScheme.onError,
      action: action,
      duration: duration,
    );
  }

  /// Shows a neutral informational SnackBar with an info icon.
  static void showInfo(
    BuildContext context,
    String message, {
    SnackBarAction? action,
    Duration duration = const Duration(seconds: 3),
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    _showSnackBar(
      context,
      message: message,
      icon: Icons.info_outline_rounded,
      iconColor: colorScheme.onInverseSurface,
      backgroundColor: colorScheme.inverseSurface,
      textColor: colorScheme.onInverseSurface,
      action: action,
      duration: duration,
    );
  }

  static void _showSnackBar(
    BuildContext context, {
    required String message,
    required IconData icon,
    required Color iconColor,
    required Color backgroundColor,
    required Color textColor,
    SnackBarAction? action,
    required Duration duration,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: duration,
          backgroundColor: backgroundColor,
          behavior: SnackBarBehavior.floating,
          shape: const RoundedRectangleBorder(
            borderRadius: AppSpacing.borderRadiusMd,
          ),
          action: action,
          content: Row(
            children: [
              Icon(icon, size: 19, color: iconColor),
              const SizedBox(width: AppSpacing.xs + 2),
              Expanded(
                child: Text(
                  message,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: textColor),
                ),
              ),
            ],
          ),
        ),
      );
  }

  /// Displays a polished Material 3 confirmation dialog and returns `true`
  /// only if the user confirms.
  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    String cancelLabel = 'Cancel',
    bool isDestructive = false,
    IconData? icon,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final colorScheme = Theme.of(dialogContext).colorScheme;
        final eco = dialogContext.ecoColors;
        final badgeBg = isDestructive
            ? colorScheme.errorContainer
            : eco.sageSurface;
        final badgeFg = isDestructive
            ? colorScheme.error
            : colorScheme.primary;
        final resolvedIcon =
            icon ??
            (isDestructive
                ? Icons.warning_amber_rounded
                : Icons.help_outline_rounded);

        return AlertDialog(
          icon: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: badgeBg,
              shape: BoxShape.circle,
            ),
            child: Icon(resolvedIcon, color: badgeFg, size: 24),
          ),
          title: Text(title, textAlign: TextAlign.center),
          content: Text(message, textAlign: TextAlign.center),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(cancelLabel),
            ),
            FilledButton(
              style: isDestructive
                  ? FilledButton.styleFrom(
                      backgroundColor: colorScheme.error,
                      foregroundColor: colorScheme.onError,
                    )
                  : null,
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(confirmLabel),
            ),
          ],
        );
      },
    );
    return result == true;
  }
}
