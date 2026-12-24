import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/storage_providers.dart';
import '../../../core/services/storage_service.dart';
import '../../../data/datasources/learning_seed_data.dart';
import '../../../data/models/learning_topic.dart';

Set<String> _readIdSet(StorageService storage, String key) {
  final raw = storage.getString(key);
  if (raw == null || raw.isEmpty) return <String>{};
  try {
    final decoded = jsonDecode(raw);
    if (decoded is List) return decoded.whereType<String>().toSet();
  } catch (_) {
    // Recover gracefully on corrupted payloads.
  }
  return <String>{};
}

Map<String, Set<int>> _readStepMap(StorageService storage) {
  final raw = storage.getString(AppConstants.keyLearnCompletedSteps);
  if (raw == null || raw.isEmpty) return <String, Set<int>>{};
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, Object?>) return <String, Set<int>>{};

    final result = <String, Set<int>>{};
    for (final entry in decoded.entries) {
      final value = entry.value;
      if (value is List) {
        result[entry.key] = value.whereType<int>().toSet();
      }
    }
    return result;
  } catch (_) {
    return <String, Set<int>>{};
  }
}

/// Persisted set of bookmarked Learning Hub topic IDs.
class BookmarkedTopicsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => _readIdSet(
    ref.watch(storageServiceProvider),
    AppConstants.keyLearnBookmarkedIds,
  );

  void toggle(String topicId) {
    final next = Set<String>.from(state);
    if (!next.add(topicId)) {
      next.remove(topicId);
    }
    state = next;
    unawaited(
      ref
          .read(storageServiceProvider)
          .setString(
            AppConstants.keyLearnBookmarkedIds,
            jsonEncode(next.toList()),
          ),
    );
  }
}

/// Persisted set of completed Learning Hub topic IDs for progress tracking.
class CompletedTopicsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => _readIdSet(
    ref.watch(storageServiceProvider),
    AppConstants.keyLearnCompletedIds,
  );

  void setCompleted(String topicId, {required bool completed}) {
    final next = Set<String>.from(state);
    final changed = completed ? next.add(topicId) : next.remove(topicId);
    if (!changed) return;
    state = next;
    unawaited(_persist(next));
  }

  void toggle(String topicId) {
    setCompleted(topicId, completed: !state.contains(topicId));
  }

  Future<void> _persist(Set<String> ids) => ref
      .read(storageServiceProvider)
      .setString(AppConstants.keyLearnCompletedIds, jsonEncode(ids.toList()));
}

/// Persisted per-topic step completion state (`topicId -> Set<stepIndex>`).
class CompletedStepsNotifier extends Notifier<Map<String, Set<int>>> {
  @override
  Map<String, Set<int>> build() =>
      _readStepMap(ref.watch(storageServiceProvider));

  /// Toggles a single step and keeps the parent topic's completed flag in sync.
  ///
  /// Returns `true` if checking this step just finished the entire topic.
  bool toggleStep({
    required String topicId,
    required int stepIndex,
    required int totalSteps,
  }) {
    final next = Map<String, Set<int>>.from(state);
    final currentSteps = Set<int>.from(next[topicId] ?? const <int>{});
    if (!currentSteps.add(stepIndex)) {
      currentSteps.remove(stepIndex);
    }
    next[topicId] = currentSteps;
    state = next;
    unawaited(_persist(next));

    final allDone = totalSteps > 0 && currentSteps.length >= totalSteps;
    final wasCompleted = ref.read(completedTopicsProvider).contains(topicId);
    ref
        .read(completedTopicsProvider.notifier)
        .setCompleted(topicId, completed: allDone);
    return allDone && !wasCompleted;
  }

  void markAll(String topicId, int totalSteps) {
    final next = Map<String, Set<int>>.from(state);
    next[topicId] = {for (var i = 0; i < totalSteps; i++) i};
    state = next;
    unawaited(_persist(next));
    ref
        .read(completedTopicsProvider.notifier)
        .setCompleted(topicId, completed: true);
  }

  void clearTopic(String topicId) {
    final next = Map<String, Set<int>>.from(state)..remove(topicId);
    state = next;
    unawaited(_persist(next));
    ref
        .read(completedTopicsProvider.notifier)
        .setCompleted(topicId, completed: false);
  }

  Future<void> _persist(Map<String, Set<int>> data) => ref
      .read(storageServiceProvider)
      .setString(
        AppConstants.keyLearnCompletedSteps,
        jsonEncode({
          for (final entry in data.entries) entry.key: entry.value.toList(),
        }),
      );
}

final bookmarkedTopicsProvider =
    NotifierProvider<BookmarkedTopicsNotifier, Set<String>>(
      BookmarkedTopicsNotifier.new,
    );

final completedTopicsProvider =
    NotifierProvider<CompletedTopicsNotifier, Set<String>>(
      CompletedTopicsNotifier.new,
    );

final completedStepsProvider =
    NotifierProvider<CompletedStepsNotifier, Map<String, Set<int>>>(
      CompletedStepsNotifier.new,
    );

/// Helper summarizing completion progress for the Learning Hub.
final class LearningProgressSummary {
  const LearningProgressSummary({
    required this.completedTopics,
    required this.totalTopics,
    required this.completedSteps,
    required this.totalSteps,
  });

  final int completedTopics;
  final int totalTopics;
  final int completedSteps;
  final int totalSteps;

  double get ratio => totalTopics == 0 ? 0.0 : completedTopics / totalTopics;

  int get percentage => (ratio * 100).round();

  int completedInCategory(LearningCategory category, Set<String> doneIds) =>
      LearningSeedData.topics
          .where((t) => t.category == category && doneIds.contains(t.id))
          .length;
}

final learningProgressProvider = Provider<LearningProgressSummary>((ref) {
  final completedIds = ref.watch(completedTopicsProvider);
  final stepMap = ref.watch(completedStepsProvider);
  final totalSteps = LearningSeedData.topics.fold<int>(
    0,
    (sum, t) => sum + t.steps.length,
  );
  final completedSteps = stepMap.values.fold<int>(
    0,
    (sum, set) => sum + set.length,
  );

  return LearningProgressSummary(
    completedTopics: completedIds.length,
    totalTopics: LearningSeedData.topics.length,
    completedSteps: completedSteps,
    totalSteps: totalSteps,
  );
});
