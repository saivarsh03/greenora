import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/theme.dart';

/// Unified, resilient image widget for Greenora.
///
/// Supports:
/// - Local bundled raster assets (`assets/...`) with smooth loading frame & fallback
/// - Local SVG assets (`assets/...svg`) via `flutter_svg`
/// - Cached remote URLs (`http://` / `https://`) via `CachedNetworkImage`
///
/// Always displays a themed loading indicator and a graceful fallback widget so
/// broken or missing images never disrupt the UI.
class EcoImage extends StatelessWidget {
  const EcoImage({
    required this.source,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.semanticLabel,
    this.memCacheWidth,
    this.fallbackIcon = Icons.park_outlined,
    this.fallbackAsset,
    super.key,
  });

  final String source;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final String? semanticLabel;
  final int? memCacheWidth;
  final IconData fallbackIcon;
  final String? fallbackAsset;

  bool get _isNetwork =>
      source.startsWith('http://') || source.startsWith('https://');

  bool get _isSvg => source.toLowerCase().endsWith('.svg');

  @override
  Widget build(BuildContext context) {
    final child = _buildImage(context);
    if (borderRadius == null) return child;
    return ClipRRect(borderRadius: borderRadius!, child: child);
  }

  Widget _buildImage(BuildContext context) {
    if (source.trim().isEmpty) {
      return _buildFallback(context);
    }

    if (_isSvg) {
      return SvgPicture.asset(
        source,
        width: width,
        height: height,
        fit: fit,
        semanticsLabel: semanticLabel,
        placeholderBuilder: _buildLoading,
      );
    }

    if (_isNetwork) {
      return CachedNetworkImage(
        imageUrl: source,
        width: width,
        height: height,
        fit: fit,
        memCacheWidth: memCacheWidth,
        fadeInDuration: const Duration(milliseconds: 260),
        placeholder: (context, _) => _buildLoading(context),
        errorWidget: (context, _, _) => _buildFallback(context),
      );
    }

    return Image.asset(
      source,
      width: width,
      height: height,
      fit: fit,
      cacheWidth: memCacheWidth,
      semanticLabel: semanticLabel,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || frame != null) {
          return child;
        }
        return _buildAssetPlaceholder(context);
      },
      errorBuilder: (context, _, _) => _buildFallback(context),
    );
  }

  Widget _buildAssetPlaceholder(BuildContext context) {
    final eco = context.ecoColors;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: width,
      height: height,
      color: eco.creamSurface,
      alignment: Alignment.center,
      child: Icon(
        fallbackIcon,
        size: 28,
        color: colorScheme.primary.withValues(alpha: 0.35),
      ),
    );
  }

  Widget _buildLoading(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;

    return Container(
      width: width,
      height: height,
      color: eco.creamSurface,
      alignment: Alignment.center,
      child: SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          color: colorScheme.primary.withValues(alpha: 0.7),
        ),
      ),
    );
  }

  Widget _buildFallback(BuildContext context) {
    if (fallbackAsset != null &&
        fallbackAsset!.isNotEmpty &&
        fallbackAsset != source) {
      return Image.asset(
        fallbackAsset!,
        width: width,
        height: height,
        fit: fit,
        semanticLabel: semanticLabel,
        errorBuilder: (context, _, _) => _buildIconFallback(context),
      );
    }
    return _buildIconFallback(context);
  }

  Widget _buildIconFallback(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            eco.sageSurface,
            eco.creamSurface,
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            fallbackIcon,
            size: 32,
            color: colorScheme.primary,
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Image unavailable',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
