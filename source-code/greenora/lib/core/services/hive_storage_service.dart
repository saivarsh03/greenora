import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import 'storage_service.dart';

/// Dedicated Hive box names isolating each Greenora data domain.
final class HiveBoxes {
  const HiveBoxes._();

  static const String profile = 'greenora_profile_box';
  static const String gardens = 'greenora_gardens_box';
  static const String community = 'greenora_community_box';
  static const String learning = 'greenora_learning_box';
  static const String tasks = 'greenora_tasks_box';
  static const String events = 'greenora_events_box';
  static const String meta = 'greenora_meta_box';

  static const List<String> all = [
    profile,
    gardens,
    community,
    learning,
    tasks,
    events,
    meta,
  ];
}

/// Offline-first [StorageService] backed by **Hive CE** with isolated domain
/// boxes, synchronous reads, Web IndexedDB support, and one-time automatic
/// migration from legacy `SharedPreferences`.
final class HiveStorageService implements StorageService {
  HiveStorageService._(this._boxes);

  final Map<String, Box<dynamic>> _boxes;

  /// Initializes Hive, opens all Greenora domain boxes, migrates legacy
  /// [SharedPreferences] values once, and stamps the schema version.
  ///
  /// Pass [testPath] in unit tests to store boxes in a temporary directory.
  static Future<HiveStorageService> open({
    String? testPath,
    SharedPreferences? legacyPrefs,
  }) async {
    if (testPath != null) {
      Hive.init(testPath);
    } else {
      await Hive.initFlutter();
    }

    final opened = <String, Box<dynamic>>{};
    for (final name in HiveBoxes.all) {
      opened[name] = await Hive.openBox<dynamic>(name);
    }

    final service = HiveStorageService._(opened);
    if (legacyPrefs != null) {
      await service._migrateFromLegacyPrefs(legacyPrefs);
    }
    await service.setString(
      AppConstants.keySchemaVersion,
      AppConstants.currentSchemaVersion.toString(),
    );
    return service;
  }

  /// Resolves the isolated Hive box responsible for storing [key].
  Box<dynamic> _boxFor(String key) {
    final name = switch (key) {
      AppConstants.keyUserProfile => HiveBoxes.profile,
      AppConstants.keyFavoriteGardens ||
      AppConstants.keyJoinedGardens => HiveBoxes.gardens,
      AppConstants.keyCommunityLikedIds ||
      AppConstants.keyCommunityBookmarkedIds ||
      AppConstants.keyCommunityUserComments ||
      AppConstants.keyCommunityUserPosts => HiveBoxes.community,
      AppConstants.keyLearnBookmarkedIds ||
      AppConstants.keyLearnCompletedIds ||
      AppConstants.keyLearnCompletedSteps => HiveBoxes.learning,
      AppConstants.keyCompletedGardeningTasks ||
      AppConstants.keyPersonalTasks => HiveBoxes.tasks,
      AppConstants.keyEventsRsvpIds ||
      AppConstants.keyEventsRegistrations => HiveBoxes.events,
      _ => HiveBoxes.meta,
    };
    return _boxes[name]!;
  }

  /// One-time idempotent migration copying existing keys from `SharedPreferences`
  /// into Hive without overwriting values already stored in Hive.
  Future<void> _migrateFromLegacyPrefs(SharedPreferences prefs) async {
    if (getBool(AppConstants.keyLegacyPrefsMigrated)) return;

    const migratableStringKeys = [
      AppConstants.keyThemeMode,
      AppConstants.keyAuthToken,
      AppConstants.keyFavoriteGardens,
      AppConstants.keyJoinedGardens,
      AppConstants.keyCommunityLikedIds,
      AppConstants.keyCommunityBookmarkedIds,
      AppConstants.keyCommunityUserComments,
      AppConstants.keyCommunityUserPosts,
      AppConstants.keyLearnBookmarkedIds,
      AppConstants.keyLearnCompletedIds,
      AppConstants.keyLearnCompletedSteps,
      AppConstants.keyEventsRsvpIds,
      AppConstants.keyEventsRegistrations,
      AppConstants.keyCompletedGardeningTasks,
      AppConstants.keyPersonalTasks,
      AppConstants.keyUserProfile,
    ];

    for (final key in migratableStringKeys) {
      if (getString(key) == null) {
        final legacyValue = prefs.getString(key);
        if (legacyValue != null) {
          await setString(key, legacyValue);
        }
      }
    }

    if (!_boxFor(AppConstants.keyOnboardingComplete)
        .containsKey(AppConstants.keyOnboardingComplete)) {
      final legacyOnboarding = prefs.getBool(
        AppConstants.keyOnboardingComplete,
      );
      if (legacyOnboarding != null) {
        await setBool(AppConstants.keyOnboardingComplete, legacyOnboarding);
      }
    }

    await setBool(AppConstants.keyLegacyPrefsMigrated, true);
  }

  @override
  Future<void> setString(String key, String value) async {
    await _boxFor(key).put(key, value);
  }

  @override
  String? getString(String key) {
    final value = _boxFor(key).get(key);
    return value is String ? value : null;
  }

  @override
  Future<void> setBool(String key, bool value) async {
    await _boxFor(key).put(key, value);
  }

  @override
  bool getBool(String key, {bool defaultValue = false}) {
    final value = _boxFor(key).get(key);
    return value is bool ? value : defaultValue;
  }

  @override
  Future<void> remove(String key) async {
    await _boxFor(key).delete(key);
  }

  /// Flushes every opened Hive box to durable storage.
  Future<void> flush() async {
    for (final box in _boxes.values) {
      await box.flush();
    }
  }

  /// Clears all locally persisted Greenora data across every Hive box.
  Future<void> clearAll() async {
    for (final box in _boxes.values) {
      await box.clear();
    }
  }

  /// Closes every opened Hive box (useful for deterministic restart tests).
  Future<void> close() async {
    for (final box in _boxes.values) {
      if (box.isOpen) {
        await box.flush();
        await box.close();
      }
    }
  }

  /// Number of entries currently stored inside a specific [boxName].
  int entryCount(String boxName) => _boxes[boxName]?.length ?? 0;
}
