import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../core/widgets/eco_feedback.dart';
import '../../../core/widgets/eco_state_views.dart';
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
      EcoFeedback.showSuccess(context, 'Added "${draft.title}"');
    } else {
      notifier.updateTask(
        id: existing.id,
        title: draft.title,
        description: draft.description,
        category: draft.category,
        dueDate: draft.dueDate,
        clearDueDate: draft.dueDate == null,
      );
      EcoFeedback.showSuccess(context, 'Updated "${draft.title}"');
    }
  }

  Future<void> _confirmDelete(PersonalTask task) async {
    final confirmed = await EcoFeedback.confirm(
      context,
      title: 'Delete task?',
      message: 'Remove "${task.title}" from your gardening tasks?',
      confirmLabel: 'Delete',
      isDestructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (confirmed && mounted) {
      ref.read(personalTasksProvider.notifier).deleteTask(task.id);
      EcoFeedback.showInfo(context, 'Deleted "${task.title}"');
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
                EcoEmptyState(
                  icon: Icons.yard_outlined,
                  title: 'No gardening tasks yet',
                  message:
                      'Tap "New Task" to track watering, planting, pruning, or composting.',
                  actionLabel: 'Add your first task',
                  onAction: () => _openEditor(),
                )
              else ...[
                if (showPending) ...[
                  EcoSectionHeader(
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
                        onToggle: () {
                          final task = pending[i];
                          ref
                              .read(personalTasksProvider.notifier)
                              .toggleCompleted(task.id);
                          EcoFeedback.showSuccess(
                            context,
                            'Completed "${task.title}"',
                          );
                        },
                        onEdit: () => _openEditor(existing: pending[i]),
                        onDelete: () => _confirmDelete(pending[i]),
                      ),
                      if (i != pending.length - 1)
                        const SizedBox(height: AppSpacing.sm),
                    ],
                  const SizedBox(height: AppSpacing.sectionGap),
                ],
                if (showCompleted) ...[
                  EcoSectionHeader(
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
                        onToggle: () {
                          final task = completed[i];
                          ref
                              .read(personalTasksProvider.notifier)
                              .toggleCompleted(task.id);
                          EcoFeedback.showInfo(
                            context,
                            'Moved "${task.title}" back to pending',
                          );
                        },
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
