import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';
import 'greenora_theme_extension.dart';

/// Centralized Material 3 light and dark theme definitions for Greenora.
///
/// Combines deep **forest green**, calm **sage green**, warm **cream**, and
/// crisp **white** with consistent rounded geometry, typography, and spacing.
final class AppTheme {
  const AppTheme._();

  static const ColorScheme _lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.primary,
    onPrimary: AppColors.white,
    primaryContainer: AppColors.primaryContainerLight,
    onPrimaryContainer: AppColors.onPrimaryContainerLight,
    secondary: AppColors.secondary,
    onSecondary: AppColors.white,
    secondaryContainer: AppColors.secondaryContainerLight,
    onSecondaryContainer: AppColors.onSecondaryContainerLight,
    tertiary: AppColors.accent,
    onTertiary: AppColors.white,
    tertiaryContainer: AppColors.accentContainerLight,
    onTertiaryContainer: AppColors.onAccentContainerLight,
    error: AppColors.error,
    onError: AppColors.white,
    errorContainer: AppColors.errorContainerLight,
    onErrorContainer: AppColors.error,
    surface: AppColors.surfaceLight,
    onSurface: AppColors.textPrimaryLight,
    onSurfaceVariant: AppColors.textSecondaryLight,
    surfaceContainerLowest: AppColors.white,
    surfaceContainerLow: AppColors.cream,
    surfaceContainer: AppColors.creamSoft,
    surfaceContainerHigh: AppColors.creamDeep,
    surfaceContainerHighest: AppColors.borderSubtleLight,
    outline: AppColors.borderLight,
    outlineVariant: AppColors.borderSubtleLight,
    shadow: Color(0x14123222),
    scrim: Color(0x660D1510),
    inverseSurface: AppColors.surfaceDark,
    onInverseSurface: AppColors.textPrimaryDark,
    inversePrimary: AppColors.sageLight,
  );

  static const ColorScheme _darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.sageLight,
    onPrimary: AppColors.primaryDark,
    primaryContainer: AppColors.primaryContainerDark,
    onPrimaryContainer: AppColors.onPrimaryContainerDark,
    secondary: AppColors.secondary,
    onSecondary: AppColors.backgroundDark,
    secondaryContainer: AppColors.secondaryContainerDark,
    onSecondaryContainer: AppColors.onSecondaryContainerDark,
    tertiary: AppColors.warningDark,
    onTertiary: Color(0xFF2D1E04),
    tertiaryContainer: AppColors.accentContainerDark,
    onTertiaryContainer: AppColors.onAccentContainerDark,
    error: AppColors.errorDark,
    onError: Color(0xFF3E0F0F),
    errorContainer: AppColors.errorContainerDark,
    onErrorContainer: AppColors.errorDark,
    surface: AppColors.surfaceDark,
    onSurface: AppColors.textPrimaryDark,
    onSurfaceVariant: AppColors.textSecondaryDark,
    surfaceContainerLowest: AppColors.backgroundDark,
    surfaceContainerLow: AppColors.surfaceDark,
    surfaceContainer: AppColors.surfaceVariantDark,
    surfaceContainerHigh: AppColors.surfaceContainerHighDark,
    surfaceContainerHighest: AppColors.borderDark,
    outline: AppColors.borderDark,
    outlineVariant: AppColors.borderSubtleDark,
    shadow: Color(0x66000000),
    scrim: Color(0x99000000),
    inverseSurface: AppColors.cream,
    onInverseSurface: AppColors.textPrimaryLight,
    inversePrimary: AppColors.primary,
  );

  static ThemeData get light => _buildTheme(
    colorScheme: _lightColorScheme,
    scaffoldBackground: AppColors.backgroundLight,
    cardColor: AppColors.surfaceLight,
    inputFillColor: AppColors.surfaceLight,
    borderColor: AppColors.borderLight,
    subtleBorderColor: AppColors.borderSubtleLight,
    textPrimary: AppColors.textPrimaryLight,
    textSecondary: AppColors.textSecondaryLight,
    navBackground: AppColors.white,
    extension: GreenoraColors.light,
  );

  static ThemeData get dark => _buildTheme(
    colorScheme: _darkColorScheme,
    scaffoldBackground: AppColors.backgroundDark,
    cardColor: AppColors.surfaceDark,
    inputFillColor: AppColors.surfaceVariantDark,
    borderColor: AppColors.borderDark,
    subtleBorderColor: AppColors.borderSubtleDark,
    textPrimary: AppColors.textPrimaryDark,
    textSecondary: AppColors.textSecondaryDark,
    navBackground: AppColors.surfaceDark,
    extension: GreenoraColors.dark,
  );

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBackground,
    required Color cardColor,
    required Color inputFillColor,
    required Color borderColor,
    required Color subtleBorderColor,
    required Color textPrimary,
    required Color textSecondary,
    required Color navBackground,
    required GreenoraColors extension,
  }) {
    final textTheme = AppTextStyles.textTheme(textPrimary, textSecondary);
    final isLight = colorScheme.brightness == Brightness.light;

    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
      textTheme: textTheme,
      extensions: [extension],

      // Icons
      iconTheme: IconThemeData(
        color: textPrimary,
        size: AppSpacing.iconMd,
      ),
      primaryIconTheme: IconThemeData(
        color: colorScheme.primary,
        size: AppSpacing.iconMd,
      ),

      // App Bar
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        backgroundColor: scaffoldBackground,
        foregroundColor: textPrimary,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: IconThemeData(color: textPrimary, size: AppSpacing.iconMd),
      ),

      // Cards (soft rounded corners, hairline border)
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: AppSpacing.borderRadiusLg,
          side: BorderSide(color: borderColor, width: 1),
        ),
      ),

      // Buttons
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeight),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: AppSpacing.borderRadiusPill,
          ),
          textStyle: textTheme.labelLarge,
          elevation: 0,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: isLight ? AppColors.primary : AppColors.sageLight,
          foregroundColor: isLight ? AppColors.white : AppColors.primaryDark,
          minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeight),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: AppSpacing.borderRadiusPill,
          ),
          textStyle: textTheme.labelLarge,
          elevation: isLight ? 1 : 0,
          shadowColor: colorScheme.shadow,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeight),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          side: BorderSide(color: colorScheme.primary, width: 1.25),
          shape: const RoundedRectangleBorder(
            borderRadius: AppSpacing.borderRadiusPill,
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.primary,
          minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeightSm),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: AppSpacing.borderRadiusMd,
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: textPrimary,
          minimumSize: const Size(
            AppSpacing.minTouchTarget,
            AppSpacing.minTouchTarget,
          ),
          iconSize: AppSpacing.iconMd,
          shape: const RoundedRectangleBorder(
            borderRadius: AppSpacing.borderRadiusMd,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 2,
        shape: const RoundedRectangleBorder(
          borderRadius: AppSpacing.borderRadiusLg,
        ),
      ),

      // Text Inputs
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFillColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        hintStyle: textTheme.bodyMedium,
        labelStyle: textTheme.bodyMedium,
        prefixIconColor: textSecondary,
        suffixIconColor: textSecondary,
        border: OutlineInputBorder(
          borderRadius: AppSpacing.borderRadiusMd,
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppSpacing.borderRadiusMd,
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppSpacing.borderRadiusMd,
          borderSide: BorderSide(color: colorScheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppSpacing.borderRadiusMd,
          borderSide: BorderSide(color: colorScheme.error, width: 1.25),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppSpacing.borderRadiusMd,
          borderSide: BorderSide(color: colorScheme.error, width: 1.6),
        ),
      ),

      // Chips
      chipTheme: ChipThemeData(
        backgroundColor: extension.creamSurface,
        selectedColor: colorScheme.secondaryContainer,
        disabledColor: subtleBorderColor,
        side: BorderSide(color: borderColor),
        shape: const RoundedRectangleBorder(
          borderRadius: AppSpacing.borderRadiusPill,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        labelStyle: textTheme.labelMedium!.copyWith(color: textPrimary),
        secondaryLabelStyle: textTheme.labelMedium!.copyWith(
          color: colorScheme.onSecondaryContainer,
        ),
        iconTheme: IconThemeData(color: colorScheme.primary, size: AppSpacing.iconSm),
      ),

      // Bottom Navigation Bar (Material 3)
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: navBackground,
        surfaceTintColor: Colors.transparent,
        indicatorColor: colorScheme.secondaryContainer,
        elevation: 0,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return textTheme.labelSmall!.copyWith(
            color: isSelected ? colorScheme.primary : textSecondary,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? colorScheme.primary : textSecondary,
            size: AppSpacing.iconMd,
          );
        }),
      ),

      // Bottom Sheets & Dialogs
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: borderColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusXl),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: AppSpacing.borderRadiusXl,
        ),
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyMedium,
      ),

      // Feedback & Dividers
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isLight ? AppColors.primaryDark : AppColors.cream,
        contentTextStyle: textTheme.bodyMedium!.copyWith(
          color: isLight ? AppColors.cream : AppColors.textPrimaryLight,
        ),
        actionTextColor: isLight ? AppColors.sageLight : AppColors.primary,
        shape: const RoundedRectangleBorder(
          borderRadius: AppSpacing.borderRadiusMd,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: subtleBorderColor,
        thickness: 1,
        space: 1,
      ),
      listTileTheme: ListTileThemeData(
        shape: const RoundedRectangleBorder(
          borderRadius: AppSpacing.borderRadiusMd,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xxs,
        ),
        iconColor: colorScheme.primary,
        titleTextStyle: textTheme.titleMedium,
        subtitleTextStyle: textTheme.bodyMedium,
      ),

      // Selection Controls & Badges
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.onPrimary;
          }
          return textSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }
          return extension.creamSurface;
        }),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
        ),
        side: BorderSide(color: borderColor, width: 1.5),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorScheme.primary,
        linearTrackColor: colorScheme.secondaryContainer,
        circularTrackColor: colorScheme.secondaryContainer,
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: AppColors.accent,
        textColor: AppColors.white,
        textStyle: textTheme.labelSmall!.copyWith(color: AppColors.white),
      ),
    );
  }
}
