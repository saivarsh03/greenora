import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../core/widgets/eco_image.dart';
import '../../../data/models/community_post.dart';
import 'community_avatar.dart';

/// Social-media style card displaying a gardening post, announcement, or
/// member experience with avatar, author metadata, date, image, likes,
/// comments preview, and share/bookmark actions.
class CommunityPostCard extends StatelessWidget {
  const CommunityPostCard({
    required this.post,
    required this.onLikeToggle,
    required this.onBookmarkToggle,
    required this.onOpenComments,
    super.key,
  });

  final CommunityPost post;
  final VoidCallback onLikeToggle;
  final VoidCallback onBookmarkToggle;
  final VoidCallback onOpenComments;

  Color _typeAccent(GreenoraColors eco) {
    return switch (post.type) {
      CommunityPostType.post => eco.ecoRefill,
      CommunityPostType.announcement => eco.info,
      CommunityPostType.experience => eco.ecoPickup,
    };
  }

  void _openImagePreview(BuildContext context) {
    if (!post.hasImage) return;
    showDialog<void>(
      context: context,
      barrierColor: const Color(0xE60B140E),
      builder: (dialogContext) => Dialog.fullscreen(
        backgroundColor: Colors.transparent,
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: InteractiveViewer(
                    child: ClipRRect(
                      borderRadius: AppSpacing.borderRadiusLg,
                      child: post.imageBytes != null
                          ? Image.memory(
                              post.imageBytes!,
                              fit: BoxFit.contain,
                              semanticLabel: post.title ?? post.authorName,
                            )
                          : EcoImage(
                              source: post.imageAsset!,
                              fit: BoxFit.contain,
                              borderRadius: AppSpacing.borderRadiusLg,
                              semanticLabel: post.title ?? post.authorName,
                            ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: AppSpacing.sm,
                right: AppSpacing.sm,
                child: IconButton(
                  tooltip: 'Close image preview',
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;
    final typeColor = _typeAccent(eco);

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: avatar, author name, verified badge, role/location, date, bookmark
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.xs,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CommunityAvatar(
                  initials: post.authorInitials,
                  colorValue: post.avatarColorValue,
                  imageSource: post.authorAvatarSource,
                  radius: 22,
                  showVerifiedBadge: post.isVerified,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              post.authorName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleMedium,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xs,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: typeColor.withValues(alpha: 0.14),
                              borderRadius: AppSpacing.borderRadiusPill,
                            ),
                            child: Text(
                              post.type.label,
                              style: textTheme.labelSmall?.copyWith(
                                color: typeColor,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 1),
                      Text(
                        '${post.authorRole} • ${post.gardenLocation}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall,
                      ),
                      Text(
                        post.dateLabel,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant.withValues(
                            alpha: 0.85,
                          ),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: post.isBookmarked
                      ? 'Remove bookmark'
                      : 'Bookmark post',
                  onPressed: onBookmarkToggle,
                  icon: Icon(
                    post.isBookmarked
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_outline_rounded,
                    color: post.isBookmarked
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          // Title & Post body
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (post.title != null) ...[
                  Text(
                    post.title!,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: post.type == CommunityPostType.announcement
                          ? typeColor
                          : colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                ],
                Text(post.body, style: textTheme.bodyLarge),
                if (post.tags.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: 4,
                    children: [
                      for (final tag in post.tags)
                        Text(
                          '#$tag',
                          style: textTheme.labelMedium?.copyWith(
                            color: colorScheme.primary,
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // Full-width rounded post photograph (device upload or bundled asset)
          if (post.hasImage) ...[
            const SizedBox(height: AppSpacing.xs),
            GestureDetector(
              onTap: () => _openImagePreview(context),
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: post.imageBytes != null
                    ? Image.memory(
                        post.imageBytes!,
                        fit: BoxFit.cover,
                        semanticLabel:
                            post.title ?? '${post.authorName} post photo',
                        errorBuilder: (context, _, _) => Container(
                          color: eco.sageSurface,
                          alignment: Alignment.center,
                          child: Icon(
                            post.type.icon,
                            color: colorScheme.primary,
                            size: 36,
                          ),
                        ),
                      )
                    : EcoImage(
                        source: post.imageAsset!,
                        semanticLabel:
                            post.title ?? '${post.authorName} post photo',
                        fallbackIcon: post.type.icon,
                      ),
              ),
            ),
          ],

          // Engagement summary row + social action bar
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs + 2,
              AppSpacing.md,
              AppSpacing.xxs,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.favorite_rounded,
                  size: 14,
                  color: post.isLiked
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Text(
                  '${post.likeCount} likes',
                  style: textTheme.bodySmall,
                ),
                const Spacer(),
                InkWell(
                  onTap: onOpenComments,
                  borderRadius: AppSpacing.borderRadiusSm,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    child: Text(
                      '${post.commentCount} ${post.commentCount == 1 ? 'comment' : 'comments'}',
                      style: textTheme.bodySmall,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(indent: AppSpacing.md, endIndent: AppSpacing.md),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: 2,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: onLikeToggle,
                    icon: Icon(
                      post.isLiked
                          ? Icons.favorite_rounded
                          : Icons.favorite_outline_rounded,
                      size: 20,
                      color: post.isLiked
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                    ),
                    label: Tooltip(
                      message: post.isLiked ? 'Unlike post' : 'Like post',
                      child: Text(
                        post.isLiked ? 'Liked' : 'Like',
                        style: textTheme.labelLarge?.copyWith(
                          color: post.isLiked
                              ? colorScheme.primary
                              : colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: TextButton.icon(
                    onPressed: onOpenComments,
                    icon: Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 19,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    label: Text(
                      'Comment',
                      style: textTheme.labelLarge?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: TextButton.icon(
                    onPressed: () {
                      Clipboard.setData(
                        ClipboardData(
                          text:
                              '${post.authorName} on Greenora: ${post.title ?? post.body}',
                        ),
                      );
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(
                            content: Text('Post copied to share!'),
                          ),
                        );
                    },
                    icon: Icon(
                      Icons.share_outlined,
                      size: 19,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    label: Text(
                      'Share',
                      style: textTheme.labelLarge?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Compact inline comment preview
          if (post.comments.isNotEmpty)
            InkWell(
              onTap: onOpenComments,
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  0,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: eco.creamSurface,
                  borderRadius: AppSpacing.borderRadiusMd,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CommunityAvatar(
                          initials: post.comments.first.authorInitials,
                          colorValue: post.comments.first.avatarColorValue,
                          radius: 13,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: '${post.comments.first.authorName}  ',
                                  style: textTheme.labelMedium?.copyWith(
                                    color: colorScheme.onSurface,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                TextSpan(
                                  text: post.comments.first.body,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                              ],
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    if (post.commentCount > 1) ...[
                      const SizedBox(height: 4),
                      Text(
                        'View all ${post.commentCount} comments',
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            )
          else
            const SizedBox(height: AppSpacing.xs),
        ],
      ),
    );
  }
}
