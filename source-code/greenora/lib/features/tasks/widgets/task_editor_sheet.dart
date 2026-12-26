import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/personal_task.dart';

/// Output returned when saving from [TaskEditorSheet].
final class TaskDraft {
  const TaskDraft({
    required this.title,
    required this.description,
    required this.category,
    this.dueDate,
  });

  final String title;
  final String description;
  final PersonalTaskCategory category;
  final DateTime? dueDate;
}

/// Modal form sheet for adding a new gardening task or editing an existing one.
class TaskEditorSheet extends StatefulWidget {
  const TaskEditorSheet({
    this.initialTask,
    super.key,
  });

  final PersonalTask? initialTask;

  @override
  State<TaskEditorSheet> createState() => _TaskEditorSheetState();
}

class _TaskEditorSheetState extends State<TaskEditorSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController = TextEditingController(
    text: widget.initialTask?.title ?? '',
  );
  late final TextEditingController _descriptionController =
      TextEditingController(text: widget.initialTask?.description ?? '');

  late PersonalTaskCategory _category =
      widget.initialTask?.category ?? PersonalTaskCategory.watering;
  late DateTime? _dueDate = widget.initialTask?.dueDate;

  bool get _isEditing => widget.initialTask != null;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = _dueDate != null && !_dueDate!.isBefore(today)
        ? _dueDate!
        : today;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
      helpText: 'Select task due date',
    );
    if (picked != null && mounted) {
      setState(() => _dueDate = picked);
    }
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      TaskDraft(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _category,
        dueDate: _dueDate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg + bottomInset,
        ),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _isEditing ? 'Edit Task' : 'Add Gardening Task',
                      style: textTheme.headlineSmall,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),

              TextFormField(
                controller: _titleController,
                maxLength: 80,
                textInputAction: TextInputAction.next,
                validator: (value) =>
                    Validators.minLength(value, 3, label: 'Task title'),
                decoration: const InputDecoration(
                  labelText: 'Task Title *',
                  hintText: 'e.g. Prune rosemary bushes',
                  prefixIcon: Icon(Icons.task_alt_rounded),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),

              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                minLines: 2,
                maxLength: 240,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Add helpful notes, tools, or watering amounts...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),

              Text('Category', style: textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final cat in PersonalTaskCategory.values)
                    ChoiceChip(
                      avatar: Icon(cat.icon, size: 16),
                      label: Text(cat.label),
                      selected: _category == cat,
                      onSelected: (_) => setState(() => _category = cat),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              Text('Due Date', style: textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              InkWell(
                onTap: _pickDueDate,
                borderRadius: AppSpacing.borderRadiusMd,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm + 2,
                  ),
                  decoration: BoxDecoration(
                    color: eco.creamSurface,
                    borderRadius: AppSpacing.borderRadiusMd,
                    border: Border.all(color: eco.cardBorder),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 18,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          _dueDate != null
                              ? DateFormat('EEE, MMM d, y').format(_dueDate!)
                              : 'No due date (tap to choose)',
                          style: textTheme.bodyMedium?.copyWith(
                            color: _dueDate != null
                                ? colorScheme.onSurface
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      if (_dueDate != null)
                        IconButton(
                          tooltip: 'Clear due date',
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          padding: EdgeInsets.zero,
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () => setState(() => _dueDate = null),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: _save,
                      icon: Icon(
                        _isEditing ? Icons.save_rounded : Icons.add_rounded,
                      ),
                      label: Text(_isEditing ? 'Save Changes' : 'Add Task'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
