import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';

/// Circular user profile avatar showing picked photo bytes or botanical
/// initials fallback, with an optional camera edit badge overlay.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    required this.initials,
    this.imageBytes,
    this.radius = 40,
    this.onEditTap,
    super.key,
  });

  final String initials;
  final Uint8List? imageBytes;
  final double radius;
  final VoidCallback? onEditTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final size = radius * 2;

    final circle = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colorScheme.primary,
        border: Border.all(color: AppColors.white, width: 3),
        boxShadow: const [
          BoxShadow(
            color: Color(0x280D1F15),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: imageBytes != null
          ? Image.memory(
              imageBytes!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              semanticLabel: 'Profile picture',
              errorBuilder: (context, _, _) => _initialsText(colorScheme),
            )
          : _initialsText(colorScheme),
    );

    if (onEditTap == null) return circle;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        circle,
        Positioned(
          right: -2,
          bottom: -2,
          child: Material(
            color: AppColors.accent,
            shape: const CircleBorder(
              side: BorderSide(color: AppColors.white, width: 2),
            ),
            clipBehavior: Clip.antiAlias,
            child: IconButton(
              tooltip: 'Change profile photo',
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              padding: EdgeInsets.zero,
              icon: const Icon(
                Icons.camera_alt_rounded,
                size: 16,
                color: AppColors.white,
              ),
              onPressed: onEditTap,
            ),
          ),
        ),
      ],
    );
  }

  Widget _initialsText(ColorScheme colorScheme) {
    return Text(
      initials,
      style: TextStyle(
        color: colorScheme.onPrimary,
        fontWeight: FontWeight.w700,
        fontSize: radius * 0.62,
        letterSpacing: 0.4,
      ),
    );
  }
}
