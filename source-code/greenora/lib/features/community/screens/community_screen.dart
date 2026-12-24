import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/widgets/eco_image.dart';

/// Community screen — Tab 3 of the primary navigation shell.
///
/// Highlights local gardening stories and volunteer activities with photos
/// while preserving liked posts across bottom navigation switches.
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  static const List<
    ({
      String id,
      String author,
      String topic,
      String excerpt,
      String imageAsset,
      IconData fallbackIcon,
    })
  >
  _posts = [
    (
      id: 'post-1',
      author: 'Arjun Patel',
      topic: 'Weekend Planting Drive',
      excerpt:
          'Over 25 neighbors joined our corridor restoration morning and planted native saplings together.',
      imageAsset: AppAssets.communityActivity,
      fallbackIcon: Icons.groups_outlined,
    ),
    (
      id: 'post-2',
      author: 'Maya Lin',
      topic: 'Organic Harvest',
      excerpt:
          'Picked ripe heirloom tomatoes, basil, and zucchini from raised beds — zero pesticides all season.',
      imageAsset: AppAssets.gardenVegetables,
      fallbackIcon: Icons.eco_outlined,
    ),
    (
      id: 'post-3',
      author: 'Elena Brooks',
      topic: 'Pollinator Blooms',
      excerpt:
          'Lavender beds are buzzing with bees every morning after switching to organic compost mulch.',
      imageAsset: AppAssets.gardenFlowers,
      fallbackIcon: Icons.local_florist_outlined,
    ),
  ];

  final Set<String> _likedIds = {};

  void _toggleLike(String id) {
    setState(() {
      if (!_likedIds.add(id)) {
        _likedIds.remove(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Community')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: ListView(
            padding: AppSpacing.pageInsets,
            children: [
              Text(
                'Stories, swaps, and local green initiatives',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              for (final post in _posts) ...[
                Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AspectRatio(
                        aspectRatio: 16 / 9,
                        child: EcoImage(
                          source: post.imageAsset,
                          semanticLabel: post.topic,
                          fallbackIcon: post.fallbackIcon,
                        ),
                      ),
                      Padding(
                        padding: AppSpacing.cardInsets,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor:
                                      colorScheme.secondaryContainer,
                                  child: Text(
                                    post.author[0],
                                    style: textTheme.titleSmall?.copyWith(
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        post.author,
                                        style: textTheme.titleMedium,
                                      ),
                                      Text(
                                        post.topic,
                                        style: textTheme.labelMedium,
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: _likedIds.contains(post.id)
                                      ? 'Unlike post'
                                      : 'Like post',
                                  onPressed: () => _toggleLike(post.id),
                                  icon: Icon(
                                    _likedIds.contains(post.id)
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_outline_rounded,
                                    color: _likedIds.contains(post.id)
                                        ? colorScheme.primary
                                        : colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(post.excerpt, style: textTheme.bodyLarge),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
