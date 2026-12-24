import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/datasources/community_seed_data.dart';
import '../../../data/models/community_post.dart';

/// Filter options for the Community social feed.
enum CommunityFilter {
  all('All'),
  post('Posts'),
  announcement('Announcements'),
  experience('Experiences'),
  saved('Saved');

  const CommunityFilter(this.label);

  final String label;
}

/// Manages the local Community feed state: likes, bookmarks, comments, and new posts.
class CommunityFeedNotifier extends Notifier<List<CommunityPost>> {
  @override
  List<CommunityPost> build() => CommunitySeedData.initialPosts;

  void toggleLike(String postId) {
    state = [
      for (final post in state)
        if (post.id == postId)
          post.copyWith(
            isLiked: !post.isLiked,
            likeCount: post.isLiked ? post.likeCount - 1 : post.likeCount + 1,
          )
        else
          post,
    ];
  }

  void toggleBookmark(String postId) {
    state = [
      for (final post in state)
        if (post.id == postId)
          post.copyWith(isBookmarked: !post.isBookmarked)
        else
          post,
    ];
  }

  void addComment({
    required String postId,
    required String body,
    String authorName = 'You',
  }) {
    final trimmed = body.trim();
    if (trimmed.isEmpty) return;

    final comment = CommunityComment(
      id: 'c-${DateTime.now().microsecondsSinceEpoch}',
      authorName: authorName,
      authorRole: 'Greenora Member',
      avatarColorValue: 0xFF1E4D35,
      body: trimmed,
      dateLabel: 'Just now',
    );

    state = [
      for (final post in state)
        if (post.id == postId)
          post.copyWith(comments: [...post.comments, comment])
        else
          post,
    ];
  }

  void createPost({
    required CommunityPostType type,
    required String body,
    String? title,
    String? imageAsset,
    Uint8List? imageBytes,
    String? imageName,
    String gardenLocation = 'Your Neighborhood Garden',
  }) {
    final trimmedBody = body.trim();
    if (trimmedBody.isEmpty) return;

    final newPost = CommunityPost(
      id: 'post-${DateTime.now().microsecondsSinceEpoch}',
      authorName: 'Greenora Member',
      authorRole: 'Eco Explorer',
      avatarColorValue: 0xFF1E4D35,
      gardenLocation: gardenLocation,
      type: type,
      title: (title != null && title.trim().isNotEmpty) ? title.trim() : null,
      body: trimmedBody,
      imageAsset: imageBytes == null ? imageAsset : null,
      imageBytes: imageBytes,
      imageName: imageName,
      dateLabel: 'Just now • Dec 24',
      likeCount: 0,
      comments: const [],
      tags: [type.label, 'Greenora'],
    );

    state = [newPost, ...state];
  }
}

final communityFeedProvider =
    NotifierProvider<CommunityFeedNotifier, List<CommunityPost>>(
      CommunityFeedNotifier.new,
    );
