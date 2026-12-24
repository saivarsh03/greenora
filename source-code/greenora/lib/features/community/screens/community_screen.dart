import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../data/models/community_post.dart';
import '../providers/community_providers.dart';
import '../widgets/widgets.dart';

/// Community social feed screen — Tab 3 of the primary navigation shell.
///
/// Displays gardening posts, announcements, and member experiences with
/// profile avatars, photographs, dates, likes, comments, bookmarks, filtering,
/// and a compose sheet to share updates locally.
class CommunityScreen extends ConsumerStatefulWidget {
  const CommunityScreen({super.key});

  @override
  ConsumerState<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends ConsumerState<CommunityScreen> {
  CommunityFilter _selectedFilter = CommunityFilter.all;

  void _openComments(String postId) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => CommentsBottomSheet(postId: postId),
    );
  }

  Future<void> _openCreatePost() async {
    final published = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const CreatePostSheet(),
    );
    if (published == true && mounted) {
      setState(() => _selectedFilter = CommunityFilter.all);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Shared to the Greenora community!')),
        );
    }
  }

  List<CommunityPost> _applyFilter(List<CommunityPost> posts) {
    return switch (_selectedFilter) {
      CommunityFilter.all => posts,
      CommunityFilter.post =>
        posts.where((p) => p.type == CommunityPostType.post).toList(),
      CommunityFilter.announcement =>
        posts.where((p) => p.type == CommunityPostType.announcement).toList(),
      CommunityFilter.experience =>
        posts.where((p) => p.type == CommunityPostType.experience).toList(),
      CommunityFilter.saved => posts.where((p) => p.isBookmarked).toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;
    final allPosts = ref.watch(communityFeedProvider);
    final visiblePosts = _applyFilter(allPosts);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Community'),
        actions: [
          IconButton(
            tooltip: 'Create post',
            onPressed: _openCreatePost,
            icon: const Icon(Icons.edit_square),
          ),
          const SizedBox(width: AppSpacing.xxs),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreatePost,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Post'),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          // Comfortable social-media feed reading width on desktop/web.
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              96,
            ),
            children: [
              Text(
                'Stories, swaps, and local green initiatives',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.sm),

              // Social quick-compose bar
              Card(
                child: InkWell(
                  onTap: _openCreatePost,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    child: Row(
                      children: [
                        const CommunityAvatar(
                          initials: 'GM',
                          colorValue: 0xFF1E4D35,
                          radius: 20,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.xs + 2,
                            ),
                            decoration: BoxDecoration(
                              color: eco.creamSurface,
                              borderRadius: AppSpacing.borderRadiusPill,
                              border: Border.all(color: eco.cardBorder),
                            ),
                            child: Text(
                              'Share what’s growing in your garden...',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodyMedium,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Icon(
                          Icons.photo_library_outlined,
                          color: colorScheme.primary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),

              // Feed filter chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                child: Row(
                  children: [
                    for (final filter in CommunityFilter.values) ...[
                      FilterChip(
                        label: Text(filter.label),
                        selected: _selectedFilter == filter,
                        onSelected: (_) {
                          setState(() => _selectedFilter = filter);
                        },
                      ),
                      if (filter != CommunityFilter.values.last)
                        const SizedBox(width: AppSpacing.xs),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              if (visiblePosts.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      children: [
                        Icon(
                          _selectedFilter == CommunityFilter.saved
                              ? Icons.bookmark_outline_rounded
                              : Icons.forum_outlined,
                          size: 46,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          _selectedFilter == CommunityFilter.saved
                              ? 'No saved posts yet'
                              : 'No updates here yet',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          _selectedFilter == CommunityFilter.saved
                              ? 'Bookmark posts, announcements, or stories to revisit them anytime.'
                              : 'Be the first neighbor to share a gardening update!',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        OutlinedButton(
                          onPressed: () =>
                              setState(() => _selectedFilter = CommunityFilter.all),
                          child: const Text('Show all posts'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                for (var i = 0; i < visiblePosts.length; i++) ...[
                  CommunityPostCard(
                    post: visiblePosts[i],
                    onLikeToggle: () => ref
                        .read(communityFeedProvider.notifier)
                        .toggleLike(visiblePosts[i].id),
                    onBookmarkToggle: () => ref
                        .read(communityFeedProvider.notifier)
                        .toggleBookmark(visiblePosts[i].id),
                    onOpenComments: () => _openComments(visiblePosts[i].id),
                  ),
                  if (i != visiblePosts.length - 1)
                    const SizedBox(height: AppSpacing.md),
                ],
            ],
          ),
        ),
      ),
    );
  }
}
