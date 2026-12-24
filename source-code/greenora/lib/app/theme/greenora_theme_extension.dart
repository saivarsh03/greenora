import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Custom botanical semantic colors attached to [ThemeData.extensions].
///
/// Access cleanly via:
/// ```dart
/// final eco = Theme.of(context).extension<GreenoraColors>()!;
/// ```
@immutable
class GreenoraColors extends ThemeExtension<GreenoraColors> {
  const GreenoraColors({
    required this.creamSurface,
    required this.sageSurface,
    required this.cardBorder,
    required this.success,
    required this.warning,
    required this.info,
    required this.ecoRefill,
    required this.ecoNursery,
    required this.ecoRecycling,
    required this.ecoPickup,
  });

  final Color creamSurface;
  final Color sageSurface;
  final Color cardBorder;
  final Color success;
  final Color warning;
  final Color info;
  final Color ecoRefill;
  final Color ecoNursery;
  final Color ecoRecycling;
  final Color ecoPickup;

  static const GreenoraColors light = GreenoraColors(
    creamSurface: AppColors.creamSoft,
    sageSurface: AppColors.secondaryContainerLight,
    cardBorder: AppColors.borderLight,
    success: AppColors.success,
    warning: AppColors.warning,
    info: AppColors.info,
    ecoRefill: AppColors.ecoRefill,
    ecoNursery: AppColors.ecoNursery,
    ecoRecycling: AppColors.ecoRecycling,
    ecoPickup: AppColors.ecoPickup,
  );

  static const GreenoraColors dark = GreenoraColors(
    creamSurface: AppColors.surfaceVariantDark,
    sageSurface: AppColors.secondaryContainerDark,
    cardBorder: AppColors.borderDark,
    success: AppColors.successDark,
    warning: AppColors.warningDark,
    info: AppColors.infoDark,
    ecoRefill: AppColors.sageLight,
    ecoNursery: AppColors.successDark,
    ecoRecycling: AppColors.infoDark,
    ecoPickup: AppColors.warningDark,
  );

  @override
  GreenoraColors copyWith({
    Color? creamSurface,
    Color? sageSurface,
    Color? cardBorder,
    Color? success,
    Color? warning,
    Color? info,
    Color? ecoRefill,
    Color? ecoNursery,
    Color? ecoRecycling,
    Color? ecoPickup,
  }) {
    return GreenoraColors(
      creamSurface: creamSurface ?? this.creamSurface,
      sageSurface: sageSurface ?? this.sageSurface,
      cardBorder: cardBorder ?? this.cardBorder,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      ecoRefill: ecoRefill ?? this.ecoRefill,
      ecoNursery: ecoNursery ?? this.ecoNursery,
      ecoRecycling: ecoRecycling ?? this.ecoRecycling,
      ecoPickup: ecoPickup ?? this.ecoPickup,
    );
  }

  @override
  GreenoraColors lerp(ThemeExtension<GreenoraColors>? other, double t) {
    if (other is! GreenoraColors) return this;
    return GreenoraColors(
      creamSurface: Color.lerp(creamSurface, other.creamSurface, t)!,
      sageSurface: Color.lerp(sageSurface, other.sageSurface, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
      ecoRefill: Color.lerp(ecoRefill, other.ecoRefill, t)!,
      ecoNursery: Color.lerp(ecoNursery, other.ecoNursery, t)!,
      ecoRecycling: Color.lerp(ecoRecycling, other.ecoRecycling, t)!,
      ecoPickup: Color.lerp(ecoPickup, other.ecoPickup, t)!,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GreenoraColors &&
        other.creamSurface == creamSurface &&
        other.sageSurface == sageSurface &&
        other.cardBorder == cardBorder &&
        other.success == success &&
        other.warning == warning &&
        other.info == info &&
        other.ecoRefill == ecoRefill &&
        other.ecoNursery == ecoNursery &&
        other.ecoRecycling == ecoRecycling &&
        other.ecoPickup == ecoPickup;
  }

  @override
  int get hashCode => Object.hash(
    creamSurface,
    sageSurface,
    cardBorder,
    success,
    warning,
    info,
    ecoRefill,
    ecoNursery,
    ecoRecycling,
    ecoPickup,
  );
}

/// Convenience getter for accessing [GreenoraColors] from any [BuildContext].
extension GreenoraThemeContext on BuildContext {
  GreenoraColors get ecoColors =>
      Theme.of(this).extension<GreenoraColors>() ?? GreenoraColors.light;
}
