import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/storage_providers.dart';
import '../../../data/datasources/events_seed_data.dart';
import '../../../data/datasources/gardens_seed_data.dart';
import '../../../data/datasources/learning_seed_data.dart';
import '../../../data/models/gardening_task.dart';
import '../../events/providers/events_providers.dart';
import '../../explore/providers/explore_providers.dart';
import '../../learn/providers/learn_providers.dart';

/// Persisted set of completed daily/weekly gardening task IDs.
class CompletedGardeningTasksNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    final raw = ref
        .watch(storageServiceProvider)
        .getString(AppConstants.keyCompletedGardeningTasks);
    if (raw == null || raw.isEmpty) return {'task-water-herbs'};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) return decoded.whereType<String>().toSet();
    } catch (_) {
      // Recover gracefully from corrupted storage.
    }
    return <String>{};
  }

  void toggle(String taskId) {
    final next = Set<String>.from(state);
    if (!next.add(taskId)) {
      next.remove(taskId);
    }
    state = next;
    unawaited(
      ref
          .read(storageServiceProvider)
          .setString(
            AppConstants.keyCompletedGardeningTasks,
            jsonEncode(next.toList()),
          ),
    );
  }
}

final completedGardeningTasksProvider =
    NotifierProvider<CompletedGardeningTasksNotifier, Set<String>>(
      CompletedGardeningTasksNotifier.new,
    );

/// Combined snapshot powering the My Progress dashboard, charts, and badges.
final class MyProgressSnapshot {
  const MyProgressSnapshot({
    required this.joinedGardens,
    required this.totalGardens,
    required this.completedTopics,
    required this.totalTopics,
    required this.registeredActivities,
    required this.totalUpcomingActivities,
    required this.completedTasks,
    required this.totalTasks,
    required this.co2SavedKg,
    required this.achievements,
    required this.weeklyPoints,
  });

  final int joinedGardens;
  final int totalGardens;
  final int completedTopics;
  final int totalTopics;
  final int registeredActivities;
  final int totalUpcomingActivities;
  final int completedTasks;
  final int totalTasks;
  final double co2SavedKg;
  final List<EcoAchievement> achievements;
  final List<double> weeklyPoints;

  double get gardensRatio =>
      totalGardens == 0 ? 0.0 : (joinedGardens / totalGardens).clamp(0.0, 1.0);

  double get topicsRatio =>
      totalTopics == 0 ? 0.0 : (completedTopics / totalTopics).clamp(0.0, 1.0);

  double get activitiesRatio => totalUpcomingActivities == 0
      ? 0.0
      : (registeredActivities / totalUpcomingActivities).clamp(0.0, 1.0);

  double get tasksRatio =>
      totalTasks == 0 ? 0.0 : (completedTasks / totalTasks).clamp(0.0, 1.0);

  double get overallRatio =>
      ((gardensRatio + topicsRatio + activitiesRatio + tasksRatio) / 4.0)
          .clamp(0.0, 1.0);

  int get overallPercentage => (overallRatio * 100).round();

  int get unlockedAchievements =>
      achievements.where((a) => a.isUnlocked).length;
}

final myProgressProvider = Provider<MyProgressSnapshot>((ref) {
  final joinedIds = ref.watch(joinedGardensProvider);
  final completedTopicIds = ref.watch(completedTopicsProvider);
  final registeredIds = ref.watch(eventRsvpProvider);
  final completedTaskIds = ref.watch(completedGardeningTasksProvider);

  final taskCo2 = GardeningTasksSeedData.all
      .where((t) => completedTaskIds.contains(t.id))
      .fold<double>(0.0, (sum, t) => sum + t.co2ImpactKg);
  final totalCo2 =
      taskCo2 +
      (joinedIds.length * 2.5) +
      (completedTopicIds.length * 0.8) +
      (registeredIds.length * 1.4);

  final achievements = <EcoAchievement>[
    EcoAchievement(
      id: 'ach-first-garden',
      title: 'First Garden',
      description: 'Join your first community garden.',
      icon: Icons.park_outlined,
      current: joinedIds.length,
      target: 1,
    ),
    EcoAchievement(
      id: 'ach-learner',
      title: 'Curious Learner',
      description: 'Complete 2 learning hub topics.',
      icon: Icons.menu_book_rounded,
      current: completedTopicIds.length,
      target: 2,
    ),
    EcoAchievement(
      id: 'ach-events',
      title: 'Active Neighbor',
      description: 'Register for 1 community activity.',
      icon: Icons.event_available_rounded,
      current: registeredIds.length,
      target: 1,
    ),
    EcoAchievement(
      id: 'ach-tasks',
      title: 'Task Champion',
      description: 'Complete 3 gardening tasks.',
      icon: Icons.task_alt_rounded,
      current: completedTaskIds.length,
      target: 3,
    ),
    EcoAchievement(
      id: 'ach-steward',
      title: 'Eco Steward',
      description: 'Save 10 kg of estimated CO₂.',
      icon: Icons.energy_savings_leaf_rounded,
      current: totalCo2.round(),
      target: 10,
    ),
    EcoAchievement(
      id: 'ach-master',
      title: 'Greenora Master',
      description: 'Finish all 6 core gardening tasks.',
      icon: Icons.workspace_premium_rounded,
      current: completedTaskIds.length,
      target: GardeningTasksSeedData.all.length,
    ),
  ];

  // Deterministic Mon–Sun activity trend reflecting today's live actions.
  final todayScore =
      (completedTaskIds.length +
              joinedIds.length +
              completedTopicIds.length +
              registeredIds.length)
          .clamp(1, 10)
          .toDouble();
  final weeklyPoints = [2.0, 3.0, 1.5, 4.0, 2.5, 3.5, todayScore];

  return MyProgressSnapshot(
    joinedGardens: joinedIds.length,
    totalGardens: GardensSeedData.all.length,
    completedTopics: completedTopicIds.length,
    totalTopics: LearningSeedData.topics.length,
    registeredActivities: registeredIds.length,
    totalUpcomingActivities: EventsSeedData.upcoming.length,
    completedTasks: completedTaskIds.length,
    totalTasks: GardeningTasksSeedData.all.length,
    co2SavedKg: totalCo2,
    achievements: achievements,
    weeklyPoints: weeklyPoints,
  );
});
