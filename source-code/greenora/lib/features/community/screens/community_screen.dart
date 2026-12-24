import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';

/// Community screen — Tab 3 of the primary navigation shell.
///
/// Preserves liked posts across bottom navigation switches.
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  static const List<({String id, String author, String topic, String excerpt})>
  _posts = [
    (
      id: 'post-1',
      author: 'Maya Lin',
      topic: 'Zero-Waste Kitchen',
      excerpt: 'Switched to cloth produce bags and cut 14 plastic bags this month.',
    ),
    (
      id: 'post-2',
      author: 'Arjun Patel',
      topic: 'Weekend Cleanup',
      excerpt: 'Our neighborhood park drive collected 28 kg of recyclables!',
    ),
    (
      id: 'post-3',
      author: 'Elena Brooks',
      topic: 'Balcony Herbs',
      excerpt: 'Mint, basil, and rosemary thriving in reused terracotta pots.',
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
      body: ListView(
        padding: AppSpacing.pageInsets,
        children: [
          Text(
            'Stories, swaps, and local green initiatives',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          for (final post in _posts) ...[
            Card(
              child: Padding(
                padding: AppSpacing.cardInsets,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: colorScheme.secondaryContainer,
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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(post.author, style: textTheme.titleMedium),
                              Text(post.topic, style: textTheme.labelMedium),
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
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}
