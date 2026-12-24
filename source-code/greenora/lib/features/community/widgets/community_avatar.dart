import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../core/widgets/eco_image.dart';

/// Clean circular social profile avatar supporting optional photo assets with
/// botanical color-coded monogram fallback and optional verified badge.
class CommunityAvatar extends StatelessWidget {
  const CommunityAvatar({
    required this.initials,
    required this.colorValue,
    this.imageSource,
    this.radius = 22,
    this.showVerifiedBadge = false,
    super.key,
  });

  final String initials;
  final int colorValue;
  final String? imageSource;
  final double radius;
  final bool showVerifiedBadge;

  @override
  Widget build(BuildContext context) {
    final size = radius * 2;
    final baseColor = Color(colorValue);

    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            baseColor,
            Color.lerp(baseColor, AppColors.sageLight, 0.32)!,
          ],
        ),
        border: Border.all(
          color: AppColors.cream.withValues(alpha: 0.7),
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: (imageSource != null && imageSource!.trim().isNotEmpty)
          ? EcoImage(
              source: imageSource!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              fallbackIcon: Icons.person_rounded,
            )
          : Text(
              initials,
              style: TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w700,
                fontSize: radius * 0.68,
                letterSpacing: 0.2,
              ),
            ),
    );

    if (!showVerifiedBadge) return avatar;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        Positioned(
          right: -1,
          bottom: -1,
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color ?? AppColors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.verified_rounded,
              size: 14,
              color: AppColors.primaryLight,
            ),
          ),
        ),
      ],
    );
  }
}
