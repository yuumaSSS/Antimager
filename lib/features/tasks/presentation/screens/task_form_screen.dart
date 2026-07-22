import 'package:flutter/material.dart';
import '../../../../shared/widgets/glass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/depth_button.dart';
import '../../../../shared/widgets/glass_pickers.dart';
import '../../domain/entities/quadrant.dart';
import '../../domain/entities/recurrence.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/task_draft.dart';
import '../providers/task_providers.dart';
import '../quadrant_ui.dart';
import '../recurrence_ui.dart';

/// Create or edit a task (PRD §6.1). When [existing] is provided the form runs
/// in edit mode and saves via the repository; otherwise it creates a new task
/// (which also schedules reminders) through the create use case.
class TaskFormScreen extends ConsumerStatefulWidget {
  const TaskFormScreen({super.key, this.existing, this.initialQuadrant});

  final Task? existing;
  final Quadrant? initialQuadrant;

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late Quadrant _quadrant;
  DateTime? _deadline;
  late int _points;
  late Recurrence _recurrence;
  bool _saving = false;

  /// User-defined custom reminder times (the default 1-hour-before reminder is
  /// managed automatically and not listed here).
  final List<DateTime> _reminders = [];

  /// Initial checklist item titles (create mode only — in edit mode the detail
  /// screen owns the live checklist).
  final List<String> _subtaskTitles = [];
  final TextEditingController _subtaskInput = TextEditingController();

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final t = widget.existing;
    _title = TextEditingController(text: t?.title ?? '');
    _description = TextEditingController(text: t?.description ?? '');
    _quadrant = t?.quadrant ?? widget.initialQuadrant ?? Quadrant.doFirst;
    _deadline = t?.deadline;
    _points = t?.points ?? 5;
    _recurrence = t?.recurrence ?? Recurrence.none;
    if (t != null) _loadExistingReminders(t.id);
  }

  /// Loads the task's saved custom reminders into the editor (edit mode).
  Future<void> _loadExistingReminders(String taskId) async {
    final result = await ref.read(taskRepositoryProvider).getReminders(taskId);
    final reminders = result.valueOrNull;
    if (reminders == null || !mounted) return;
    setState(() {
      _reminders
        ..clear()
        ..addAll(
          reminders.where((r) => !r.isDefault).map((r) => r.remindAt),
        )
        ..sort();
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _subtaskInput.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: glassAppBar(title: Text(_isEditing ? l.editTask : l.newTask)),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              TextFormField(
                controller: _title,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l.titleLabel,
                  hintText: l.titleHint,
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l.titleRequired : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _description,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: l.descriptionOptional,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(l.quadrantLabel, style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              _QuadrantSelector(
                selected: _quadrant,
                onChanged: (q) => setState(() => _quadrant = q),
              ),
              const SizedBox(height: AppSpacing.xl),
              Row(
                children: [
                  Text(l.pointsLabel, style: theme.textTheme.titleMedium),
                  const Spacer(),
                  Text(
                    '$_points',
                    style: theme.textTheme.titleLarge
                        ?.copyWith(color: AppColors.accent),
                  ),
                ],
              ),
              Slider(
                value: _points.toDouble(),
                min: 1,
                max: 10,
                divisions: 9,
                label: '$_points',
                onChanged: (v) => setState(() => _points = v.round()),
              ),
              const SizedBox(height: AppSpacing.md),
              _DeadlinePicker(
                deadline: _deadline,
                onPick: (d) => setState(() => _deadline = d),
                onClear: () => setState(() => _deadline = null),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(l.recurrenceLabel, style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              _RecurrenceSelector(
                selected: _recurrence,
                onChanged: (r) => setState(() => _recurrence = r),
              ),
              if (_recurrence.repeats) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l.recurringNote,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              _RemindersEditor(
                hasDeadline: _deadline != null,
                reminders: _reminders,
                onAdd: _addReminder,
                onRemove: (d) => setState(() => _reminders.remove(d)),
              ),
              if (!_isEditing) ...[
                const SizedBox(height: AppSpacing.xl),
                _SubtaskTitlesEditor(
                  titles: _subtaskTitles,
                  controller: _subtaskInput,
                  onAdd: () {
                    final t = _subtaskInput.text.trim();
                    if (t.isEmpty) return;
                    setState(() {
                      _subtaskTitles.add(t);
                      _subtaskInput.clear();
                    });
                  },
                  onRemove: (t) => setState(() => _subtaskTitles.remove(t)),
                ),
              ],
              const SizedBox(height: AppSpacing.xxl),
              DepthButton(
                label: _isEditing ? l.saveChanges : l.createTask,
                onPressed: _saving ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Picks a custom reminder date+time (must be in the future, before the
  /// deadline, and under the per-task cap).
  Future<void> _addReminder() async {
    final l = AppLocalizations.of(context);
    final deadline = _deadline;
    if (deadline == null) return;
    if (_reminders.length >= AppConstants.maxRemindersPerTask) {
      showGlassSnackBar(context, l.maxRemindersReached, kind: GlassSnackKind.error);
      return;
    }

    final now = DateTime.now();
    final date = await showGlassDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: deadline,
    );
    if (date == null || !mounted) return;
    final time = await showGlassTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
    );
    if (time == null || !mounted) return;

    final picked =
        DateTime(date.year, date.month, date.day, time.hour, time.minute);
    if (!picked.isAfter(now) || !picked.isBefore(deadline)) {
      showGlassSnackBar(context, l.reminderOutOfRange, kind: GlassSnackKind.error);
      return;
    }
    if (_reminders.contains(picked)) return;
    setState(() {
      _reminders
        ..add(picked)
        ..sort();
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final l = AppLocalizations.of(context);
    // A newly set deadline must be in the future. Don't block editing an
    // already-overdue task whose deadline is left unchanged.
    final deadlineChanged = !_isEditing || _deadline != widget.existing!.deadline;
    if (_deadline != null &&
        deadlineChanged &&
        !_deadline!.isAfter(DateTime.now())) {
      showGlassSnackBar(context, l.deadlineInPast, kind: GlassSnackKind.error);
      return;
    }

    setState(() => _saving = true);

    final description =
        _description.text.trim().isEmpty ? null : _description.text.trim();
    // Reminders only make sense with a deadline; drop them otherwise.
    final reminderTimes = _deadline == null ? <DateTime>[] : _reminders;

    // Guard the whole save so a failure (e.g. notification scheduling) can never
    // leave the Save button stuck in its loading state.
    try {
      if (_isEditing) {
        final updated = widget.existing!.copyWith(
          title: _title.text.trim(),
          description: () => description,
          quadrant: _quadrant,
          deadline: () => _deadline,
          points: _points,
          recurrence: _recurrence,
        );
        final result = await ref
            .read(updateTaskProvider)(updated, reminderTimes: reminderTimes);
        _afterSave(result.isSuccess, result.failureOrNull?.message);
      } else {
        final draft = TaskDraft(
          title: _title.text.trim(),
          description: description,
          quadrant: _quadrant,
          deadline: _deadline,
          points: _points,
          recurrence: _recurrence,
          reminderTimes: reminderTimes,
          subtaskTitles: _subtaskTitles,
        );
        final result = await ref.read(createTaskProvider)(draft);
        _afterSave(result.isSuccess, result.failureOrNull?.message);
      }
    } catch (e) {
      _afterSave(false, e.toString());
    }
  }

  void _afterSave(bool success, String? error) {
    if (!mounted) return;
    setState(() => _saving = false);
    if (success) {
      Navigator.of(context).pop();
    } else {
      showGlassSnackBar(
        context,
        error ?? AppLocalizations.of(context).couldNotSaveTask,
        kind: GlassSnackKind.error,
      );
    }
  }
}

class _QuadrantSelector extends StatelessWidget {
  const _QuadrantSelector({required this.selected, required this.onChanged});

  final Quadrant selected;
  final ValueChanged<Quadrant> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final q in Quadrant.values)
          Builder(builder: (context) {
            final isSel = q == selected;
            final onPrimary = Theme.of(context).colorScheme.onPrimary;
            return ChoiceChip(
              selected: isSel,
              onSelected: (_) => onChanged(q),
              showCheckmark: false,
              avatar: Icon(q.icon,
                  size: 18, color: isSel ? onPrimary : AppColors.forQuadrant(q)),
              label: Text(q.label(l),
                  style: isSel ? TextStyle(color: onPrimary) : null),
            );
          }),
      ],
    );
  }
}

/// Collects initial checklist item titles when creating a task.
class _SubtaskTitlesEditor extends StatelessWidget {
  const _SubtaskTitlesEditor({
    required this.titles,
    required this.controller,
    required this.onAdd,
    required this.onRemove,
  });

  final List<String> titles;
  final TextEditingController controller;
  final VoidCallback onAdd;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.subtasksLabel, style: theme.textTheme.titleMedium),
        for (final t in titles)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Row(
              children: [
                const Icon(Icons.check_box_outline_blank_rounded, size: 18),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(t)),
                IconButton(
                  icon: const Icon(Icons.clear_rounded, size: 18),
                  tooltip: l.removeSubtask,
                  onPressed: () => onRemove(t),
                ),
              ],
            ),
          ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(hintText: l.subtaskHint),
                onSubmitted: (_) => onAdd(),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton.filledTonal(
              icon: const Icon(Icons.add_rounded),
              tooltip: l.addSubtask,
              onPressed: onAdd,
            ),
          ],
        ),
      ],
    );
  }
}

class _RecurrenceSelector extends StatelessWidget {
  const _RecurrenceSelector({required this.selected, required this.onChanged});

  final Recurrence selected;
  final ValueChanged<Recurrence> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final r in Recurrence.values)
          Builder(builder: (context) {
            final isSel = r == selected;
            final onPrimary = Theme.of(context).colorScheme.onPrimary;
            return ChoiceChip(
              selected: isSel,
              onSelected: (_) => onChanged(r),
              showCheckmark: false,
              avatar: Icon(r.icon,
                  size: 18, color: isSel ? onPrimary : AppColors.accent),
              label: Text(r.label(l),
                  style: isSel ? TextStyle(color: onPrimary) : null),
            );
          }),
      ],
    );
  }
}

class _DeadlinePicker extends StatelessWidget {
  const _DeadlinePicker({
    required this.deadline,
    required this.onPick,
    required this.onClear,
  });

  final DateTime? deadline;
  final ValueChanged<DateTime> onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final label = deadline == null
        ? l.addDeadline
        : '${deadline!.day}/${deadline!.month}/${deadline!.year} '
            '${deadline!.hour.toString().padLeft(2, '0')}:'
            '${deadline!.minute.toString().padLeft(2, '0')}';

    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _pick(context),
            icon: const Icon(Icons.event_rounded),
            label: Text(label, overflow: TextOverflow.ellipsis),
          ),
        ),
        if (deadline != null)
          IconButton(
            onPressed: onClear,
            icon: const Icon(Icons.clear_rounded),
            tooltip: l.clearDeadline,
          ),
      ],
    );
  }

  Future<void> _pick(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final now = DateTime.now();
    final firstDate = DateTime(now.year, now.month, now.day);
    // Clamp the initial date so an already-overdue deadline doesn't fall before
    // firstDate (which would assert in showDatePicker).
    final initial =
        (deadline != null && !deadline!.isBefore(firstDate)) ? deadline! : now;
    final date = await showGlassDatePicker(
      context: context,
      initialDate: initial,
      // No past dates — a deadline must be in the future.
      firstDate: firstDate,
      lastDate: now.add(const Duration(days: 365 * 5)),
    );
    if (date == null || !context.mounted) return;
    final time = await showGlassTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(deadline ?? now),
    );
    if (time == null) return;
    final picked =
        DateTime(date.year, date.month, date.day, time.hour, time.minute);
    // showTimePicker can't restrict the time, so reject a past time on today.
    if (!picked.isAfter(DateTime.now())) {
      if (context.mounted) {
        showGlassSnackBar(context, l.deadlineInPast, kind: GlassSnackKind.error);
      }
      return;
    }
    onPick(picked);
  }
}

/// Lists custom reminders for a task and lets the user add/remove them. The
/// automatic 1-hour-before reminder is always present and not shown here.
class _RemindersEditor extends StatelessWidget {
  const _RemindersEditor({
    required this.hasDeadline,
    required this.reminders,
    required this.onAdd,
    required this.onRemove,
  });

  final bool hasDeadline;
  final List<DateTime> reminders;
  final VoidCallback onAdd;
  final ValueChanged<DateTime> onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final atCap = reminders.length >= AppConstants.maxRemindersPerTask;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(l.remindersLabel, style: theme.textTheme.titleMedium),
            const Spacer(),
            if (hasDeadline)
              Text(
                '${reminders.length}/${AppConstants.maxRemindersPerTask}',
                style: theme.textTheme.bodySmall,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          hasDeadline ? l.reminderDefaultNote : l.reminderNeedsDeadline,
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        if (hasDeadline) ...[
          for (final r in reminders)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Row(
                children: [
                  const Icon(Icons.notifications_active_rounded, size: 18),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Text(_format(r))),
                  IconButton(
                    onPressed: () => onRemove(r),
                    icon: const Icon(Icons.clear_rounded),
                    tooltip: l.removeReminder,
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: atCap ? null : onAdd,
            icon: const Icon(Icons.add_alarm_rounded),
            label: Text(l.addReminder),
          ),
        ],
      ],
    );
  }

  String _format(DateTime d) =>
      '${d.day}/${d.month}/${d.year} '
      '${d.hour.toString().padLeft(2, '0')}:'
      '${d.minute.toString().padLeft(2, '0')}';
}
