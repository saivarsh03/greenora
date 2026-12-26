import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/storage_providers.dart';
import '../../../data/models/personal_task.dart';

/// Starter tasks seeded on first launch when no tasks are saved yet.
List<PersonalTask> _initialStarterTasks() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  return [
    PersonalTask(
      id: 'ptask-water-herbs',
      title: 'Water balcony herbs & seedlings',
      description:
          'Soak basil, mint, and rosemary deeply near the soil line before 8:00 AM.',
      category: PersonalTaskCategory.watering,
      createdAt: today.subtract(const Duration(days: 2)),
      dueDate: today,
    ),
    PersonalTask(
      id: 'ptask-turn-compost',
      title: 'Turn compost bin & add dry leaves',
      description:
          'Mix top green kitchen scraps into the middle and cover with shredded leaves.',
      category: PersonalTaskCategory.composting,
      createdAt: today.subtract(const Duration(days: 3)),
      dueDate: today.add(const Duration(days: 2)),
    ),
    PersonalTask(
      id: 'ptask-mulch-beds',
      title: 'Top-dress raised bed with mulch',
      description:
          'Spread a 2-inch layer of organic mulch to reduce afternoon evaporation.',
      category: PersonalTaskCategory.soilCare,
      createdAt: today.subtract(const Duration(days: 4)),
      dueDate: today.subtract(const Duration(days: 1)),
      isCompleted: true,
      completedAt: today,
    ),
  ];
}

/// Manages CRUD and persistence for personal gardening tasks locally.
class PersonalTasksNotifier extends Notifier<List<PersonalTask>> {
  @override
  List<PersonalTask> build() {
    final raw = ref
        .watch(storageServiceProvider)
        .getString(AppConstants.keyPersonalTasks);
    if (raw == null || raw.isEmpty) {
      return _initialStarterTasks();
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, Object?>>()
            .map(PersonalTask.fromJson)
            .toList();
      }
    } catch (_) {
      // Recover gracefully from corrupted storage.
    }
    return _initialStarterTasks();
  }

  void addTask({
    required String title,
    required String description,
    required PersonalTaskCategory category,
    DateTime? dueDate,
  }) {
    final task = PersonalTask(
      id: 'ptask-${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim(),
      description: description.trim(),
      category: category,
      createdAt: DateTime.now(),
      dueDate: dueDate,
    );
    state = [task, ...state];
    unawaited(_persist(state));
  }

  void updateTask({
    required String id,
    required String title,
    required String description,
    required PersonalTaskCategory category,
    DateTime? dueDate,
    bool clearDueDate = false,
  }) {
    state = [
      for (final task in state)
        if (task.id == id)
          task.copyWith(
            title: title.trim(),
            description: description.trim(),
            category: category,
            dueDate: dueDate,
            clearDueDate: clearDueDate,
          )
        else
          task,
    ];
    unawaited(_persist(state));
  }

  void toggleCompleted(String id) {
    final now = DateTime.now();
    state = [
      for (final task in state)
        if (task.id == id)
          task.isCompleted
              ? task.copyWith(isCompleted: false, clearCompletedAt: true)
              : task.copyWith(isCompleted: true, completedAt: now)
        else
          task,
    ];
    unawaited(_persist(state));
  }

  void deleteTask(String id) {
    state = [
      for (final task in state)
        if (task.id != id) task,
    ];
    unawaited(_persist(state));
  }

  Future<void> _persist(List<PersonalTask> tasks) => ref
      .read(storageServiceProvider)
      .setString(
        AppConstants.keyPersonalTasks,
        jsonEncode([for (final task in tasks) task.toJson()]),
      );
}

final personalTasksProvider =
    NotifierProvider<PersonalTasksNotifier, List<PersonalTask>>(
      PersonalTasksNotifier.new,
    );
