import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/community_post.dart';
import '../../../data/repositories/community_repository.dart';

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

/// Manages Community feed state with automatic local persistence for likes,
/// unlikes, bookmarks, comments, and newly created posts.
class CommunityFeedNotifier extends Notifier<List<CommunityPost>> {
  CommunityRepository get _repository => ref.read(communityRepositoryProvider);

  @override
  List<CommunityPost> build() {
    // Hydrate from persisted local storage immediately on startup.
    return ref.watch(communityRepositoryProvider).loadFeed();
  }

  void toggleLike(String postId) {
    final likedIds = _repository.loadLikedIds();
    final isNowLiked = !likedIds.contains(postId);
    if (isNowLiked) {
      likedIds.add(postId);
    } else {
      likedIds.remove(postId);
    }

    state = [
      for (final post in state)
        if (post.id == postId)
          post.copyWith(
            isLiked: isNowLiked,
            likeCount: isNowLiked
                ? post.likeCount + 1
                : (post.likeCount > 0 ? post.likeCount - 1 : 0),
          )
        else
          post,
    ];

    unawaited(_repository.saveLikedIds(likedIds));
  }

  void toggleBookmark(String postId) {
    final bookmarkedIds = _repository.loadBookmarkedIds();
    final isNowBookmarked = !bookmarkedIds.contains(postId);
    if (isNowBookmarked) {
      bookmarkedIds.add(postId);
    } else {
      bookmarkedIds.remove(postId);
    }

    state = [
      for (final post in state)
        if (post.id == postId)
          post.copyWith(isBookmarked: isNowBookmarked)
        else
          post,
    ];

    unawaited(_repository.saveBookmarkedIds(bookmarkedIds));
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

    unawaited(_repository.appendUserComment(postId, comment));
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
    unawaited(_repository.prependUserPost(newPost));
  }
}

final communityFeedProvider =
    NotifierProvider<CommunityFeedNotifier, List<CommunityPost>>(
      CommunityFeedNotifier.new,
    );
