import 'package:flutter/material.dart';
import '../../../../shared/widgets/glass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/depth_button.dart';
import '../../domain/entities/quadrant.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/task_draft.dart';
import '../providers/task_providers.dart';
import '../quadrant_ui.dart';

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
  bool _saving = false;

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
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final description =
        _description.text.trim().isEmpty ? null : _description.text.trim();

    if (_isEditing) {
      final updated = widget.existing!.copyWith(
        title: _title.text.trim(),
        description: () => description,
        quadrant: _quadrant,
        deadline: () => _deadline,
        points: _points,
      );
      final result = await ref.read(taskRepositoryProvider).updateTask(updated);
      _afterSave(result.isSuccess, result.failureOrNull?.message);
    } else {
      final draft = TaskDraft(
        title: _title.text.trim(),
        description: description,
        quadrant: _quadrant,
        deadline: _deadline,
        points: _points,
      );
      final result = await ref.read(createTaskProvider)(draft);
      _afterSave(result.isSuccess, result.failureOrNull?.message);
    }
  }

  void _afterSave(bool success, String? error) {
    if (!mounted) return;
    setState(() => _saving = false);
    if (success) {
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error ?? AppLocalizations.of(context).couldNotSaveTask),
        ),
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
          ChoiceChip(
            selected: q == selected,
            onSelected: (_) => onChanged(q),
            avatar: Icon(q.icon, size: 18, color: AppColors.forQuadrant(q)),
            label: Text(q.label(l)),
            selectedColor: AppColors.forQuadrant(q).withValues(alpha: 0.25),
          ),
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
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: deadline ?? now,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365 * 5)),
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(deadline ?? now),
    );
    if (time == null) return;
    onPick(DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }
}
