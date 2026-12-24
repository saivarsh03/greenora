import 'package:material_ui/material_ui.dart';

/// Greenora botanical brand and semantic color tokens.
///
/// Built around **forest green**, **sage green**, **warm cream**, and **crisp white**
/// for a calm, organic Material 3 experience across light and dark modes.
final class AppColors {
  const AppColors._();

  // Brand palette — Forest Green
  static const Color primary = Color(0xFF1E4D35);
  static const Color primaryLight = Color(0xFF2E6A4A);
  static const Color primaryDark = Color(0xFF123222);
  static const Color primaryContainerLight = Color(0xFFD6E7DC);
  static const Color onPrimaryContainerLight = Color(0xFF0E2C1C);
  static const Color primaryContainerDark = Color(0xFF244935);
  static const Color onPrimaryContainerDark = Color(0xFFCDE5D6);

  // Secondary palette — Sage Green
  static const Color secondary = Color(0xFF6F9272);
  static const Color sageLight = Color(0xFF94B497);
  static const Color sageDark = Color(0xFF4C6C4F);
  static const Color secondaryContainerLight = Color(0xFFE3ECE2);
  static const Color onSecondaryContainerLight = Color(0xFF213824);
  static const Color secondaryContainerDark = Color(0xFF2C3F2F);
  static const Color onSecondaryContainerDark = Color(0xFFD4E6D4);

  // Warm Accent — Honey Botanical Gold (tertiary)
  static const Color accent = Color(0xFFC59648);
  static const Color accentContainerLight = Color(0xFFF5E8CE);
  static const Color onAccentContainerLight = Color(0xFF3E2A06);
  static const Color accentContainerDark = Color(0xFF4D3918);
  static const Color onAccentContainerDark = Color(0xFFF4DEC0);

  // Core Cream & White Tokens
  static const Color white = Color(0xFFFFFFFF);
  static const Color cream = Color(0xFFFAF6EE);
  static const Color creamSoft = Color(0xFFF2ECE0);
  static const Color creamDeep = Color(0xFFE8E0CF);

  // Light neutrals (cream canvas + crisp white cards)
  static const Color backgroundLight = cream;
  static const Color surfaceLight = white;
  static const Color surfaceVariantLight = creamSoft;
  static const Color surfaceContainerHighLight = creamDeep;
  static const Color textPrimaryLight = Color(0xFF16261D);
  static const Color textSecondaryLight = Color(0xFF4D5E52);
  static const Color textMutedLight = Color(0xFF728075);
  static const Color borderLight = Color(0xFFDDD4C3);
  static const Color borderSubtleLight = Color(0xFFEAE2D4);

  // Dark neutrals (deep evergreen night + warm cream ink)
  static const Color backgroundDark = Color(0xFF0D1510);
  static const Color surfaceDark = Color(0xFF152019);
  static const Color surfaceVariantDark = Color(0xFF1E2C23);
  static const Color surfaceContainerHighDark = Color(0xFF26372C);
  static const Color textPrimaryDark = Color(0xFFF4EFE6);
  static const Color textSecondaryDark = Color(0xFFACB9AE);
  static const Color textMutedDark = Color(0xFF7E8E81);
  static const Color borderDark = Color(0xFF2B3E32);
  static const Color borderSubtleDark = Color(0xFF203026);

  // Semantic colors
  static const Color success = Color(0xFF2D7A47);
  static const Color successDark = Color(0xFF69B983);
  static const Color warning = Color(0xFFC97A10);
  static const Color warningDark = Color(0xFFF0B254);
  static const Color error = Color(0xFFBA3A3A);
  static const Color errorDark = Color(0xFFE88686);
  static const Color errorContainerLight = Color(0xFFFBE7E7);
  static const Color errorContainerDark = Color(0xFF4F2020);
  static const Color info = Color(0xFF2A6F8E);
  static const Color infoDark = Color(0xFF74B8D4);

  // Eco Hub category pin accents
  static const Color ecoRefill = Color(0xFF1E4D35);
  static const Color ecoNursery = Color(0xFF5F8D60);
  static const Color ecoRecycling = Color(0xFF2A6F8E);
  static const Color ecoPickup = Color(0xFFC59648);
}
