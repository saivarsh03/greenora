import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../core/widgets/eco_image.dart';

/// Horizontal image gallery strip with tap-to-open fullscreen swipe lightbox.
class GardenImageGallery extends StatelessWidget {
  const GardenImageGallery({
    required this.images,
    required this.gardenName,
    super.key,
  });

  final List<String> images;
  final String gardenName;

  void _openLightbox(BuildContext context, int initialIndex) {
    showDialog<void>(
      context: context,
      barrierColor: const Color(0xE60B140E),
      builder: (dialogContext) => _GalleryLightboxDialog(
        images: images,
        gardenName: gardenName,
        initialIndex: initialIndex,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 112,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: images.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          return Material(
            color: Colors.transparent,
            borderRadius: AppSpacing.borderRadiusLg,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _openLightbox(context, index),
              child: SizedBox(
                width: 152,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    EcoImage(
                      source: images[index],
                      semanticLabel: '$gardenName photo ${index + 1}',
                      fallbackIcon: Icons.photo_outlined,
                    ),
                    Positioned(
                      right: AppSpacing.xs,
                      bottom: AppSpacing.xs,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: AppColors.primaryDark.withValues(alpha: 0.72),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.open_in_full_rounded,
                          size: 13,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GalleryLightboxDialog extends StatefulWidget {
  const _GalleryLightboxDialog({
    required this.images,
    required this.gardenName,
    required this.initialIndex,
  });

  final List<String> images;
  final String gardenName;
  final int initialIndex;

  @override
  State<_GalleryLightboxDialog> createState() => _GalleryLightboxDialogState();
}

class _GalleryLightboxDialogState extends State<_GalleryLightboxDialog> {
  late final PageController _controller = PageController(
    initialPage: widget.initialIndex,
  );
  late int _currentIndex = widget.initialIndex;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: Colors.transparent,
      child: SafeArea(
        child: Stack(
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: widget.images.length,
              onPageChanged: (index) => setState(() => _currentIndex = index),
              itemBuilder: (context, index) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    child: InteractiveViewer(
                      child: AspectRatio(
                        aspectRatio: 4 / 3,
                        child: EcoImage(
                          source: widget.images[index],
                          borderRadius: AppSpacing.borderRadiusLg,
                          fit: BoxFit.contain,
                          semanticLabel:
                              '${widget.gardenName} gallery image ${index + 1}',
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            Positioned(
              top: AppSpacing.sm,
              left: AppSpacing.md,
              right: AppSpacing.sm,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${widget.gardenName} • ${_currentIndex + 1}/${widget.images.length}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.cream,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close gallery',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
