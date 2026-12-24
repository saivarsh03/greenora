import 'package:material_ui/material_ui.dart';

/// Greenora brand and semantic color tokens.
final class AppColors {
  const AppColors._();

  // Brand palette
  static const Color primary = Color(0xFF1B5E3A);
  static const Color primaryLight = Color(0xFF2E7D52);
  static const Color primaryDark = Color(0xFF0F3D25);
  static const Color secondary = Color(0xFF6B9E5C);
  static const Color accent = Color(0xFFD4A34A);

  // Neutral palette (light)
  static const Color backgroundLight = Color(0xFFF6F9F6);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color textPrimaryLight = Color(0xFF132219);
  static const Color textSecondaryLight = Color(0xFF4F6457);
  static const Color borderLight = Color(0xFFDCE5DD);

  // Neutral palette (dark)
  static const Color backgroundDark = Color(0xFF0E1712);
  static const Color surfaceDark = Color(0xFF16231B);
  static const Color textPrimaryDark = Color(0xFFEAF2EC);
  static const Color textSecondaryDark = Color(0xFF9EB2A5);
  static const Color borderDark = Color(0xFF273B2E);

  // Semantic colors
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFED6C02);
  static const Color error = Color(0xFFC62828);
  static const Color info = Color(0xFF0277BD);
}
