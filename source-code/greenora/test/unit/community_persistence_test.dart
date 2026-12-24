import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/core/constants/app_constants.dart';
import 'package:greenora/core/services/storage_providers.dart';
import 'package:greenora/core/services/storage_service.dart';
import 'package:greenora/data/models/community_post.dart';
import 'package:greenora/features/community/providers/community_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  ProviderContainer makeContainer(StorageService storage) {
    return ProviderContainer(
      overrides: [
        storageServiceProvider.overrideWithValue(storage),
      ],
    );
  }

  group('Community local persistence', () {
    test('persists like and unlike counts across container restarts', () {
      final storage = InMemoryStorageService();
      const postId = 'post-planting-drive';

      // Session 1: like the post (42 -> 43)
      final session1 = makeContainer(storage);
      addTearDown(session1.dispose);
      final initial = session1
          .read(communityFeedProvider)
          .firstWhere((p) => p.id == postId);
      expect(initial.isLiked, isFalse);
      expect(initial.likeCount, 42);

      session1.read(communityFeedProvider.notifier).toggleLike(postId);
      expect(
        session1
            .read(communityFeedProvider)
            .firstWhere((p) => p.id == postId)
            .likeCount,
        43,
      );

      // Session 2: fresh container reads persisted like state
      final session2 = makeContainer(storage);
      addTearDown(session2.dispose);
      final afterReloadLiked = session2
          .read(communityFeedProvider)
          .firstWhere((p) => p.id == postId);
      expect(afterReloadLiked.isLiked, isTrue);
      expect(afterReloadLiked.likeCount, 43);

      // Unlike in session 2 (43 -> 42)
      session2.read(communityFeedProvider.notifier).toggleLike(postId);

      // Session 3: verify unlike persisted cleanly
      final session3 = makeContainer(storage);
      addTearDown(session3.dispose);
      final afterReloadUnliked = session3
          .read(communityFeedProvider)
          .firstWhere((p) => p.id == postId);
      expect(afterReloadUnliked.isLiked, isFalse);
      expect(afterReloadUnliked.likeCount, 42);
    });

    test('persists added comments and merges them with existing comments', () {
      final storage = InMemoryStorageService();
      const postId = 'post-planting-drive';

      final session1 = makeContainer(storage);
      addTearDown(session1.dispose);
      session1
          .read(communityFeedProvider.notifier)
          .addComment(postId: postId, body: 'Count me in for watering!');
      session1
          .read(communityFeedProvider.notifier)
          .addComment(postId: postId, body: 'Bringing spare trowels too.');

      final session2 = makeContainer(storage);
      addTearDown(session2.dispose);
      final post = session2
          .read(communityFeedProvider)
          .firstWhere((p) => p.id == postId);

      expect(post.commentCount, 4); // 2 seeded + 2 persisted
      expect(
        post.comments.map((c) => c.body),
        containsAll([
          'Count me in for watering!',
          'Bringing spare trowels too.',
        ]),
      );
    });

    test('persists bookmarks and newly created posts with image bytes', () {
      final storage = InMemoryStorageService();
      final bytes = Uint8List.fromList([1, 2, 3, 4, 5, 6]);

      final session1 = makeContainer(storage);
      addTearDown(session1.dispose);
      session1
          .read(communityFeedProvider.notifier)
          .toggleBookmark('ann-watering-schedule');
      session1.read(communityFeedProvider.notifier).createPost(
        type: CommunityPostType.experience,
        title: 'Fresh Basil Cuttings',
        body: 'Rooted three basil cuttings in a glass jar on my kitchen sill.',
        imageBytes: bytes,
        imageName: 'basil.png',
      );

      final session2 = makeContainer(storage);
      addTearDown(session2.dispose);
      final posts = session2.read(communityFeedProvider);

      expect(posts.first.title, 'Fresh Basil Cuttings');
      expect(posts.first.imageBytes, equals(bytes));
      expect(posts.first.imageName, 'basil.png');

      final announcement = posts.firstWhere(
        (p) => p.id == 'ann-watering-schedule',
      );
      expect(announcement.isBookmarked, isTrue);
    });

    test('recovers cleanly from corrupted JSON in local storage', () async {
      final storage = InMemoryStorageService();
      await storage.setString(AppConstants.keyCommunityLikedIds, '{bad json');
      await storage.setString(
        AppConstants.keyCommunityUserComments,
        '[not a map]',
      );
      await storage.setString(
        AppConstants.keyCommunityUserPosts,
        'corrupt',
      );

      final container = makeContainer(storage);
      addTearDown(container.dispose);

      final posts = container.read(communityFeedProvider);
      expect(posts, isNotEmpty);
      expect(posts.first.isLiked, isFalse);
    });

    test('works end-to-end with SharedPrefsStorageService', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final storage = SharedPrefsStorageService(prefs);

      final container1 = makeContainer(storage);
      addTearDown(container1.dispose);
      container1
          .read(communityFeedProvider.notifier)
          .toggleLike('exp-organic-harvest');
      container1.read(communityFeedProvider.notifier).addComment(
        postId: 'exp-organic-harvest',
        body: 'Saved this tip for spring planting!',
      );
      // Allow async SharedPreferences writes to settle.
      await Future<void>.delayed(Duration.zero);

      final container2 = makeContainer(SharedPrefsStorageService(prefs));
      addTearDown(container2.dispose);
      final reloaded = container2
          .read(communityFeedProvider)
          .firstWhere((p) => p.id == 'exp-organic-harvest');

      expect(reloaded.isLiked, isTrue);
      expect(reloaded.likeCount, 96);
      expect(
        reloaded.comments.any(
          (c) => c.body == 'Saved this tip for spring planting!',
        ),
        isTrue,
      );
    });
  });
}
