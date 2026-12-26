import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../data/models/personal_task.dart';

/// Rounded card rendering a single personal gardening task with checkbox,
/// description, category chip, due date/overdue badge, Edit, and Delete actions.
class PersonalTaskCard extends StatelessWidget {
  const PersonalTaskCard({
    required this.task,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final PersonalTask task;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  String _dueLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(date.year, date.month, date.day);
    final diff = dueDay.difference(today).inDays;

    if (diff == 0) return 'Due today';
    if (diff == 1) return 'Due tomorrow';
    if (diff < 0 && !task.isCompleted) {
      return 'Overdue • ${DateFormat('MMM d').format(date)}';
    }
    return DateFormat('MMM d, y').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;
    final overdue = task.isOverdue;

    return Card(
      color: task.isCompleted ? eco.sageSurface.withValues(alpha: 0.55) : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xs,
          AppSpacing.sm,
          AppSpacing.xs,
          AppSpacing.sm,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: task.isCompleted,
              onChanged: (_) => onToggle(),
              semanticLabel: task.isCompleted
                  ? 'Mark ${task.title} incomplete'
                  : 'Complete ${task.title}',
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xxs),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: textTheme.titleMedium?.copyWith(
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        color: task.isCompleted
                            ? colorScheme.onSurfaceVariant
                            : colorScheme.onSurface,
                      ),
                    ),
                    if (task.description.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        task.description,
                        style: textTheme.bodyMedium,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xxs,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs + 2,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: eco.creamSurface,
                            borderRadius: AppSpacing.borderRadiusPill,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                task.category.icon,
                                size: 13,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                task.category.label,
                                style: textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (task.dueDate != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xs + 2,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: overdue
                                  ? colorScheme.errorContainer
                                  : (task.isCompleted
                                        ? eco.success.withValues(alpha: 0.14)
                                        : eco.sageSurface),
                              borderRadius: AppSpacing.borderRadiusPill,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  overdue
                                      ? Icons.warning_amber_rounded
                                      : Icons.calendar_today_rounded,
                                  size: 12,
                                  color: overdue
                                      ? colorScheme.error
                                      : (task.isCompleted
                                            ? eco.success
                                            : colorScheme.primary),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _dueLabel(task.dueDate!),
                                  style: textTheme.labelSmall?.copyWith(
                                    color: overdue
                                        ? colorScheme.error
                                        : (task.isCompleted
                                              ? eco.success
                                              : colorScheme
                                                    .onSecondaryContainer),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Edit ${task.title}',
                  constraints: const BoxConstraints(
                    minWidth: 38,
                    minHeight: 38,
                  ),
                  icon: Icon(
                    Icons.edit_outlined,
                    size: 19,
                    color: colorScheme.primary,
                  ),
                  onPressed: onEdit,
                ),
                IconButton(
                  tooltip: 'Delete ${task.title}',
                  constraints: const BoxConstraints(
                    minWidth: 38,
                    minHeight: 38,
                  ),
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 19,
                    color: colorScheme.error,
                  ),
                  onPressed: onDelete,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
