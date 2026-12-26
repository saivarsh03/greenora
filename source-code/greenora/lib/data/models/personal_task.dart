import 'package:material_ui/material_ui.dart';

/// Categories available for personal gardening tasks.
enum PersonalTaskCategory {
  watering('Watering', Icons.water_drop_outlined),
  planting('Planting', Icons.spa_outlined),
  composting('Composting', Icons.compost_rounded),
  pruning('Pruning', Icons.content_cut_rounded),
  soilCare('Soil Care', Icons.layers_outlined),
  harvest('Harvest', Icons.eco_outlined);

  const PersonalTaskCategory(this.label, this.icon);

  final String label;
  final IconData icon;

  static PersonalTaskCategory fromName(String? raw) {
    for (final value in PersonalTaskCategory.values) {
      if (value.name == raw) return value;
    }
    return PersonalTaskCategory.watering;
  }
}

/// Immutable personal gardening task persisted locally as JSON.
final class PersonalTask {
  const PersonalTask({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.createdAt,
    this.dueDate,
    this.isCompleted = false,
    this.completedAt,
  });

  final String id;
  final String title;
  final String description;
  final PersonalTaskCategory category;
  final DateTime createdAt;
  final DateTime? dueDate;
  final bool isCompleted;
  final DateTime? completedAt;

  /// Returns `true` if pending and strictly before today's calendar date.
  bool get isOverdue {
    if (isCompleted || dueDate == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
    return dueDay.isBefore(today);
  }

  PersonalTask copyWith({
    String? title,
    String? description,
    PersonalTaskCategory? category,
    DateTime? dueDate,
    bool clearDueDate = false,
    bool? isCompleted,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return PersonalTask(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      createdAt: createdAt,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category.name,
    'createdAt': createdAt.toIso8601String(),
    'dueDate': dueDate?.toIso8601String(),
    'isCompleted': isCompleted,
    'completedAt': completedAt?.toIso8601String(),
  };

  factory PersonalTask.fromJson(Map<String, Object?> json) {
    final createdRaw = json['createdAt'] as String?;
    final dueRaw = json['dueDate'] as String?;
    final completedRaw = json['completedAt'] as String?;

    return PersonalTask(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? 'Untitled Task',
      description: (json['description'] as String?) ?? '',
      category: PersonalTaskCategory.fromName(json['category'] as String?),
      createdAt:
          (createdRaw != null ? DateTime.tryParse(createdRaw) : null) ??
          DateTime.now(),
      dueDate: dueRaw != null ? DateTime.tryParse(dueRaw) : null,
      isCompleted: (json['isCompleted'] as bool?) ?? false,
      completedAt: completedRaw != null
          ? DateTime.tryParse(completedRaw)
          : null,
    );
  }
}
