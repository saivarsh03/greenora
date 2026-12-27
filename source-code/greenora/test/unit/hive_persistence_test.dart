import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/core/constants/app_constants.dart';
import 'package:greenora/core/services/hive_storage_service.dart';
import 'package:greenora/core/services/storage_providers.dart';
import 'package:greenora/data/models/community_post.dart';
import 'package:greenora/data/models/personal_task.dart';
import 'package:greenora/features/community/providers/community_providers.dart';
import 'package:greenora/features/events/providers/events_providers.dart';
import 'package:greenora/features/explore/providers/explore_providers.dart';
import 'package:greenora/features/learn/providers/learn_providers.dart';
import 'package:greenora/features/profile/providers/profile_providers.dart';
import 'package:greenora/features/progress/providers/progress_providers.dart';
import 'package:greenora/features/tasks/providers/tasks_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('greenora_hive_test_');
  });

  tearDown(() async {
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  ProviderContainer makeContainer(HiveStorageService storage) {
    return ProviderContainer(
      overrides: [storageServiceProvider.overrideWithValue(storage)],
    );
  }

  group('HiveStorageService full offline-first persistence', () {
    test(
      'persists profile, gardens, favorites, posts, likes, comments, learning, tasks, and events across close/reopen restart',
      () async {
        final sampleImage = Uint8List.fromList([137, 80, 78, 71, 13, 10, 26]);
        final dueDate = DateTime(2027, 2, 14);

        // === SESSION 1: write data across every domain ===
        final storage1 = await HiveStorageService.open(testPath: tempDir.path);
        final c1 = makeContainer(storage1);

        // Profile + avatar
        c1.read(userProfileProvider.notifier).updateDetails(
          name: 'Meera Iyer',
          bio: 'Zero-waste rooftop gardener.',
          location: 'Cedar Heights',
          email: 'meera@greenora.app',
          phone: '+91 98111 22222',
          favoriteFocus: 'Composting',
          avatarBytes: sampleImage,
          avatarName: 'meera.png',
        );

        // Joined & favorite gardens (also toggle off default oakridge favorite!)
        c1.read(joinedGardensProvider.notifier).toggle('garden-oakridge');
        c1.read(joinedGardensProvider.notifier).toggle('garden-fernwood');
        c1.read(favoriteGardensProvider.notifier).toggle('garden-oakridge');
        c1.read(favoriteGardensProvider.notifier).toggle('garden-lavender');

        // Community post, like, bookmark, and comment
        c1.read(communityFeedProvider.notifier).createPost(
          type: CommunityPostType.experience,
          title: 'Rainwater Barrel Setup',
          body: 'Installed a 100L barrel under our terrace downspout.',
          imageBytes: sampleImage,
          imageName: 'barrel.png',
        );
        c1
            .read(communityFeedProvider.notifier)
            .toggleLike('post-planting-drive');
        c1
            .read(communityFeedProvider.notifier)
            .toggleBookmark('ann-watering-schedule');
        c1.read(communityFeedProvider.notifier).addComment(
          postId: 'post-planting-drive',
          body: 'Great initiative!',
        );

        // Learning progress (bookmark, completed steps, completed topic)
        c1
            .read(bookmarkedTopicsProvider.notifier)
            .toggle('topic-home-composting');
        c1.read(completedStepsProvider.notifier).toggleStep(
          topicId: 'topic-home-composting',
          stepIndex: 1,
          totalSteps: 3,
        );
        c1.read(completedStepsProvider.notifier).markAll('topic-first-bed', 3);

        // Tasks (checklist + personal CRUD)
        c1
            .read(completedGardeningTasksProvider.notifier)
            .toggle('task-turn-compost');
        c1.read(personalTasksProvider.notifier).addTask(
          title: 'Repot basil seedlings',
          description: 'Move into 8-inch terracotta pots with fresh compost.',
          category: PersonalTaskCategory.planting,
          dueDate: dueDate,
        );

        // Event registration
        c1
            .read(eventRegistrationsProvider.notifier)
            .register('evt-compost-workshop');

        // Allow microtask unawaited writes to complete, then flush & close Hive
        await Future<void>.delayed(const Duration(milliseconds: 50));
        await storage1.flush();
        await storage1.close();
        c1.dispose();

        // === SESSION 2: reopen cold Hive boxes & verify every domain ===
        final storage2 = await HiveStorageService.open(testPath: tempDir.path);
        final c2 = makeContainer(storage2);
        addTearDown(() async {
          c2.dispose();
          await storage2.close();
        });

        // Schema version stamped
        expect(
          storage2.getString(AppConstants.keySchemaVersion),
          AppConstants.currentSchemaVersion.toString(),
        );

        // Profile
        final profile = c2.read(userProfileProvider);
        expect(profile.name, 'Meera Iyer');
        expect(profile.location, 'Cedar Heights');
        expect(profile.email, 'meera@greenora.app');
        expect(profile.favoriteFocus, 'Composting');
        expect(profile.avatarBytes, equals(sampleImage));

        // Joined & Favorite gardens
        expect(
          c2.read(joinedGardensProvider),
          {'garden-oakridge', 'garden-fernwood'},
        );
        expect(c2.read(favoriteGardensProvider), {'garden-lavender'});

        // Community
        final feed = c2.read(communityFeedProvider);
        expect(feed.first.title, 'Rainwater Barrel Setup');
        expect(feed.first.imageBytes, equals(sampleImage));
        final likedPost = feed.firstWhere((p) => p.id == 'post-planting-drive');
        expect(likedPost.isLiked, isTrue);
        expect(likedPost.likeCount, 43);
        expect(
          likedPost.comments.any((c) => c.body == 'Great initiative!'),
          isTrue,
        );
        expect(
          feed.firstWhere((p) => p.id == 'ann-watering-schedule').isBookmarked,
          isTrue,
        );

        // Learning progress
        expect(
          c2.read(bookmarkedTopicsProvider),
          contains('topic-home-composting'),
        );
        expect(c2.read(completedStepsProvider)['topic-home-composting'], {1});
        expect(c2.read(completedTopicsProvider), contains('topic-first-bed'));

        // Tasks
        expect(
          c2.read(completedGardeningTasksProvider),
          containsAll(['task-water-herbs', 'task-turn-compost']),
        );
        final personal = c2.read(personalTasksProvider).first;
        expect(personal.title, 'Repot basil seedlings');
        expect(personal.dueDate, dueDate);

        // Events
        expect(c2.read(eventRsvpProvider), contains('evt-compost-workshop'));

        // Verify isolated boxes actually hold entries
        expect(storage2.entryCount(HiveBoxes.profile), 1);
        expect(storage2.entryCount(HiveBoxes.gardens), 2);
        expect(storage2.entryCount(HiveBoxes.community), 4);
        expect(storage2.entryCount(HiveBoxes.learning), 3);
        expect(storage2.entryCount(HiveBoxes.tasks), 2);
        expect(storage2.entryCount(HiveBoxes.events), 2);
      },
    );

    test('migrates legacy SharedPreferences entries into Hive once', () async {
      SharedPreferences.setMockInitialValues({
        AppConstants.keyJoinedGardens: '["garden-skyline"]',
        AppConstants.keyEventsRsvpIds: '["evt-seed-swap"]',
        AppConstants.keyOnboardingComplete: true,
      });
      final prefs = await SharedPreferences.getInstance();

      final storage = await HiveStorageService.open(
        testPath: tempDir.path,
        legacyPrefs: prefs,
      );
      final container = makeContainer(storage);
      addTearDown(() async {
        container.dispose();
        await storage.close();
      });

      expect(container.read(joinedGardensProvider), {'garden-skyline'});
      expect(container.read(eventRsvpProvider), {'evt-seed-swap'});
      expect(storage.getBool(AppConstants.keyOnboardingComplete), isTrue);
      expect(storage.getBool(AppConstants.keyLegacyPrefsMigrated), isTrue);
    });

    test('recovers safely from corrupted JSON in Hive gardens box', () async {
      final storage = await HiveStorageService.open(testPath: tempDir.path);
      await storage.setString(AppConstants.keyFavoriteGardens, '{bad json');
      await storage.setString(AppConstants.keyJoinedGardens, 'not-a-list');

      final container = makeContainer(storage);
      addTearDown(() async {
        container.dispose();
        await storage.close();
      });

      expect(container.read(favoriteGardensProvider), {'garden-oakridge'});
      expect(container.read(joinedGardensProvider), isEmpty);
    });
  });
}
