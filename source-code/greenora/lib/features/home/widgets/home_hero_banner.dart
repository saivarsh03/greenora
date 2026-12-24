import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';

/// Slide content shown in the Home gardening hero banner.
final class HeroSlide {
  const HeroSlide({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.imageAsset,
    required this.ctaLabel,
  });

  final String badge;
  final String title;
  final String subtitle;
  final String imageAsset;
  final String ctaLabel;
}

/// Responsive, swipeable gardening hero image banner with scrim and indicators.
class HomeHeroBanner extends StatefulWidget {
  const HomeHeroBanner({
    required this.slides,
    required this.onCtaPressed,
    required this.height,
    super.key,
  });

  final List<HeroSlide> slides;
  final ValueChanged<int> onCtaPressed;
  final double height;

  @override
  State<HomeHeroBanner> createState() => _HomeHeroBannerState();
}

class _HomeHeroBannerState extends State<HomeHeroBanner> {
  final PageController _controller = PageController();
  int _activeIndex = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: widget.height,
          child: ClipRRect(
            borderRadius: AppSpacing.borderRadiusXl,
            child: PageView.builder(
              controller: _controller,
              itemCount: widget.slides.length,
              onPageChanged: (index) => setState(() => _activeIndex = index),
              itemBuilder: (context, index) {
                final slide = widget.slides[index];
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      slide.imageAsset,
                      fit: BoxFit.cover,
                      semanticLabel: slide.title,
                      errorBuilder: (context, _, _) {
                        return const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppColors.primary,
                                AppColors.sageDark,
                              ],
                            ),
                          ),
                          child: Center(
                            child: Icon(
                              Icons.yard_rounded,
                              size: 64,
                              color: AppColors.cream,
                            ),
                          ),
                        );
                      },
                    ),
                    // Deep forest gradient scrim ensures crisp cream/white legibility.
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0.0, 0.45, 1.0],
                          colors: [
                            Color(0x280D1510),
                            Color(0x660D1510),
                            Color(0xD90E2318),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xxs + 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.cream.withValues(alpha: 0.92),
                              borderRadius: AppSpacing.borderRadiusPill,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.eco_rounded,
                                  size: 14,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: AppSpacing.xxs + 2),
                                Flexible(
                                  child: Text(
                                    slide.badge,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: AppColors.primaryDark,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 460),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  slide.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.headlineMedium?.copyWith(
                                    color: AppColors.white,
                                    height: 1.18,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xxs + 2),
                                Text(
                                  slide.subtitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: AppColors.cream.withValues(
                                      alpha: 0.92,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                FilledButton.icon(
                                  onPressed: () => widget.onCtaPressed(index),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.cream,
                                    foregroundColor: AppColors.primaryDark,
                                    minimumSize: const Size(0, 42),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.md,
                                      vertical: AppSpacing.xs,
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.arrow_forward_rounded,
                                    size: AppSpacing.iconSm,
                                  ),
                                  label: Text(slide.ctaLabel),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < widget.slides.length; i++)
              GestureDetector(
                onTap: () => _controller.animateToPage(
                  i,
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeOutCubic,
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 7,
                  width: _activeIndex == i ? 24 : 7,
                  decoration: BoxDecoration(
                    color: _activeIndex == i
                        ? Theme.of(context).colorScheme.primary
                        : context.ecoColors.cardBorder,
                    borderRadius: AppSpacing.borderRadiusPill,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
