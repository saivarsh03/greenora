import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/services/storage_providers.dart';
import '../../core/services/storage_service.dart';
import '../datasources/community_seed_data.dart';
import '../models/community_post.dart';

/// Persists Community feed interactions (likes, unlikes, bookmarks, comments,
/// and user-created posts) locally via [StorageService].
///
/// Every JSON read recovers gracefully from malformed or outdated payloads so
/// storage corruption can never crash the feed.
final class CommunityRepository {
  const CommunityRepository(this._storage);

  final StorageService _storage;

  /// Loads the merged feed: user-created posts + seeded posts hydrated with
  /// locally persisted likes, bookmarks, and comments.
  List<CommunityPost> loadFeed() {
    final likedIds = loadLikedIds();
    final bookmarkedIds = loadBookmarkedIds();
    final userCommentsByPost = loadUserComments();
    final userPosts = loadUserPosts();

    final basePosts = [...userPosts, ...CommunitySeedData.initialPosts];
    return [
      for (final post in basePosts)
        post.copyWith(
          isLiked: likedIds.contains(post.id),
          likeCount: post.likeCount + (likedIds.contains(post.id) ? 1 : 0),
          isBookmarked: bookmarkedIds.contains(post.id),
          comments: [
            ...post.comments,
            ...?userCommentsByPost[post.id],
          ],
        ),
    ];
  }

  Set<String> loadLikedIds() => _readStringSet(AppConstants.keyCommunityLikedIds);

  Future<void> saveLikedIds(Set<String> ids) =>
      _writeStringSet(AppConstants.keyCommunityLikedIds, ids);

  Set<String> loadBookmarkedIds() =>
      _readStringSet(AppConstants.keyCommunityBookmarkedIds);

  Future<void> saveBookmarkedIds(Set<String> ids) =>
      _writeStringSet(AppConstants.keyCommunityBookmarkedIds, ids);

  Map<String, List<CommunityComment>> loadUserComments() {
    final raw = _storage.getString(AppConstants.keyCommunityUserComments);
    if (raw == null || raw.isEmpty) return {};

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) return {};

      final result = <String, List<CommunityComment>>{};
      for (final entry in decoded.entries) {
        final value = entry.value;
        if (value is List) {
          result[entry.key] = value
              .whereType<Map<String, Object?>>()
              .map(CommunityComment.fromJson)
              .toList();
        }
      }
      return result;
    } catch (_) {
      return {};
    }
  }

  Future<void> appendUserComment(String postId, CommunityComment comment) async {
    final map = loadUserComments();
    final existing = map[postId] ?? const <CommunityComment>[];
    map[postId] = [...existing, comment];

    final encoded = jsonEncode({
      for (final entry in map.entries)
        entry.key: [for (final c in entry.value) c.toJson()],
    });
    await _storage.setString(AppConstants.keyCommunityUserComments, encoded);
  }

  List<CommunityPost> loadUserPosts() {
    final raw = _storage.getString(AppConstants.keyCommunityUserPosts);
    if (raw == null || raw.isEmpty) return const [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];

      return decoded
          .whereType<Map<String, Object?>>()
          .map(CommunityPost.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> prependUserPost(CommunityPost post) async {
    final existing = loadUserPosts();
    final updated = [post, ...existing];
    final encoded = jsonEncode([for (final item in updated) item.toJson()]);
    await _storage.setString(AppConstants.keyCommunityUserPosts, encoded);
  }

  Set<String> _readStringSet(String key) {
    final raw = _storage.getString(key);
    if (raw == null || raw.isEmpty) return <String>{};

    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.whereType<String>().toSet();
      }
    } catch (_) {
      // Ignore corrupt entry and return clean empty set.
    }
    return <String>{};
  }

  Future<void> _writeStringSet(String key, Set<String> ids) async {
    await _storage.setString(key, jsonEncode(ids.toList()));
  }
}

/// Provides [CommunityRepository] wired to the active [StorageService].
final communityRepositoryProvider = Provider<CommunityRepository>(
  (ref) => CommunityRepository(ref.watch(storageServiceProvider)),
);
