import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../data/models/personal_task.dart';
import '../providers/tasks_providers.dart';
import '../widgets/personal_task_card.dart';
import '../widgets/task_editor_sheet.dart';

enum _TaskFilter { all, pending, completed }

/// Full-screen Personal Gardening Task Manager allowing users to add, edit,
/// delete, complete, and filter gardening tasks persisted locally.
class TaskManagerScreen extends ConsumerStatefulWidget {
  const TaskManagerScreen({super.key});

  @override
  ConsumerState<TaskManagerScreen> createState() => _TaskManagerScreenState();
}

class _TaskManagerScreenState extends ConsumerState<TaskManagerScreen> {
  _TaskFilter _filter = _TaskFilter.all;

  Future<void> _openEditor({PersonalTask? existing}) async {
    final draft = await showModalBottomSheet<TaskDraft>(
      context: context,
      isScrollControlled: true,
      builder: (_) => TaskEditorSheet(initialTask: existing),
    );
    if (draft == null || !mounted) return;

    final notifier = ref.read(personalTasksProvider.notifier);
    if (existing == null) {
      notifier.addTask(
        title: draft.title,
        description: draft.description,
        category: draft.category,
        dueDate: draft.dueDate,
      );
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Added "${draft.title}"')));
    } else {
      notifier.updateTask(
        id: existing.id,
        title: draft.title,
        description: draft.description,
        category: draft.category,
        dueDate: draft.dueDate,
        clearDueDate: draft.dueDate == null,
      );
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Updated "${draft.title}"')));
    }
  }

  Future<void> _confirmDelete(PersonalTask task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete task?'),
        content: Text('Remove "${task.title}" from your gardening tasks?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      ref.read(personalTasksProvider.notifier).deleteTask(task.id);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Deleted "${task.title}"')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;
    final tasks = ref.watch(personalTasksProvider);

    final pending = tasks.where((t) => !t.isCompleted).toList();
    final completed = tasks.where((t) => t.isCompleted).toList();
    final total = tasks.length;
    final ratio = total == 0 ? 0.0 : completed.length / total;

    final showPending =
        _filter == _TaskFilter.all || _filter == _TaskFilter.pending;
    final showCompleted =
        _filter == _TaskFilter.all || _filter == _TaskFilter.completed;

    return Scaffold(
      appBar: AppBar(title: const Text('My Gardening Tasks')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Task'),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.md,
              AppSpacing.screenPadding,
              96,
            ),
            children: [
              // Task progress summary card
              Card(
                color: eco.sageSurface,
                child: Padding(
                  padding: AppSpacing.cardInsets,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.task_alt_rounded,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              '${completed.length} of $total tasks completed',
                              style: textTheme.titleMedium,
                            ),
                          ),
                          Text(
                            '${(ratio * 100).round()}%',
                            style: textTheme.titleSmall?.copyWith(
                              color: colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      ClipRRect(
                        borderRadius: AppSpacing.borderRadiusPill,
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 7,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Filter segmented button
              SegmentedButton<_TaskFilter>(
                segments: [
                  ButtonSegment(
                    value: _TaskFilter.all,
                    label: Text('All ($total)'),
                  ),
                  ButtonSegment(
                    value: _TaskFilter.pending,
                    label: Text('Pending (${pending.length})'),
                  ),
                  ButtonSegment(
                    value: _TaskFilter.completed,
                    label: Text('Completed (${completed.length})'),
                  ),
                ],
                selected: {_filter},
                onSelectionChanged: (selection) {
                  setState(() => _filter = selection.first);
                },
              ),
              const SizedBox(height: AppSpacing.lg),

              if (tasks.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      children: [
                        Icon(
                          Icons.yard_outlined,
                          size: 46,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'No gardening tasks yet',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          'Tap "New Task" to track watering, planting, pruning, or composting.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                if (showPending) ...[
                  _TaskSectionHeader(
                    title: 'Pending Tasks',
                    count: pending.length,
                    icon: Icons.pending_actions_rounded,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (pending.isEmpty)
                    Card(
                      child: Padding(
                        padding: AppSpacing.cardInsets,
                        child: Text(
                          'All caught up! No pending tasks right now.',
                          style: textTheme.bodyMedium,
                        ),
                      ),
                    )
                  else
                    for (var i = 0; i < pending.length; i++) ...[
                      PersonalTaskCard(
                        task: pending[i],
                        onToggle: () => ref
                            .read(personalTasksProvider.notifier)
                            .toggleCompleted(pending[i].id),
                        onEdit: () => _openEditor(existing: pending[i]),
                        onDelete: () => _confirmDelete(pending[i]),
                      ),
                      if (i != pending.length - 1)
                        const SizedBox(height: AppSpacing.sm),
                    ],
                  const SizedBox(height: AppSpacing.sectionGap),
                ],
                if (showCompleted) ...[
                  _TaskSectionHeader(
                    title: 'Completed Tasks',
                    count: completed.length,
                    icon: Icons.check_circle_outline_rounded,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (completed.isEmpty)
                    Card(
                      child: Padding(
                        padding: AppSpacing.cardInsets,
                        child: Text(
                          'Complete a task to see it listed here.',
                          style: textTheme.bodyMedium,
                        ),
                      ),
                    )
                  else
                    for (var i = 0; i < completed.length; i++) ...[
                      PersonalTaskCard(
                        task: completed[i],
                        onToggle: () => ref
                            .read(personalTasksProvider.notifier)
                            .toggleCompleted(completed[i].id),
                        onEdit: () => _openEditor(existing: completed[i]),
                        onDelete: () => _confirmDelete(completed[i]),
                      ),
                      if (i != completed.length - 1)
                        const SizedBox(height: AppSpacing.sm),
                    ],
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TaskSectionHeader extends StatelessWidget {
  const _TaskSectionHeader({
    required this.title,
    required this.count,
    required this.icon,
  });

  final String title;
  final int count;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;

    return Row(
      children: [
        Icon(icon, color: colorScheme.primary, size: 22),
        const SizedBox(width: AppSpacing.xs),
        Expanded(child: Text(title, style: textTheme.titleLarge)),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs + 2,
            vertical: 3,
          ),
          decoration: BoxDecoration(
            color: eco.sageSurface,
            borderRadius: AppSpacing.borderRadiusPill,
          ),
          child: Text(
            '$count',
            style: textTheme.labelSmall?.copyWith(
              color: colorScheme.onSecondaryContainer,
            ),
          ),
        ),
      ],
    );
  }
}
