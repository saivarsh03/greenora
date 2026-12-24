import 'package:material_ui/material_ui.dart';

/// Consistent spacing, border-radius, icon-size, and layout tokens for Greenora.
final class AppSpacing {
  const AppSpacing._();

  // Spacing scale
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  // Semantic layout spacing
  static const double screenPadding = 20;
  static const double cardPadding = 16;
  static const double sectionGap = 24;
  static const double itemGap = 12;

  // Border radii (soft, organic Material 3 geometry)
  static const double radiusXs = 6;
  static const double radiusSm = 10;
  static const double radiusMd = 14;
  static const double radiusLg = 20;
  static const double radiusXl = 28;
  static const double radiusFull = 999;

  // Pre-built BorderRadius helpers
  static const BorderRadius borderRadiusSm = BorderRadius.all(
    Radius.circular(radiusSm),
  );
  static const BorderRadius borderRadiusMd = BorderRadius.all(
    Radius.circular(radiusMd),
  );
  static const BorderRadius borderRadiusLg = BorderRadius.all(
    Radius.circular(radiusLg),
  );
  static const BorderRadius borderRadiusXl = BorderRadius.all(
    Radius.circular(radiusXl),
  );
  static const BorderRadius borderRadiusPill = BorderRadius.all(
    Radius.circular(radiusFull),
  );

  // Common padding presets
  static const EdgeInsets pageInsets = EdgeInsets.symmetric(
    horizontal: screenPadding,
    vertical: md,
  );
  static const EdgeInsets cardInsets = EdgeInsets.all(cardPadding);

  // Icon & control sizing
  static const double iconSm = 18;
  static const double iconMd = 22;
  static const double iconLg = 28;
  static const double iconXl = 48;

  static const double buttonHeight = 52;
  static const double buttonHeightSm = 40;
  static const double minTouchTarget = 48;
  static const double maxContentWidth = 1100;
}
