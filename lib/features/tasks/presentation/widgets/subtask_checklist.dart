import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/task_providers.dart';

/// A live checklist of a task's subtasks (PRD §6.1 follow-up).
///
/// Watches [subtasksProvider] and lets the user tick items off, add new ones,
/// and remove them. Used on the task detail screen. When [editable] is false
/// (e.g. a completed task) the add field and delete buttons are hidden.
class SubtaskChecklist extends ConsumerStatefulWidget {
  const SubtaskChecklist({
    super.key,
    required this.taskId,
    this.editable = true,
  });

  final String taskId;
  final bool editable;

  @override
  ConsumerState<SubtaskChecklist> createState() => _SubtaskChecklistState();
}

class _SubtaskChecklistState extends ConsumerState<SubtaskChecklist> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    await ref.read(taskRepositoryProvider).addSubtask(widget.taskId, text);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final subtasks = ref.watch(subtasksProvider(widget.taskId)).valueOrNull ??
        const [];
    final done = subtasks.where((s) => s.done).length;

    // Nothing to show and not editable → render nothing.
    if (subtasks.isEmpty && !widget.editable) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(l.subtasksLabel, style: theme.textTheme.titleMedium),
            const Spacer(),
            if (subtasks.isNotEmpty)
              Text(
                l.subtaskProgress(done, subtasks.length),
                style: theme.textTheme.bodySmall,
              ),
          ],
        ),
        for (final s in subtasks)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Row(
              children: [
                Checkbox(
                  value: s.done,
                  onChanged: (v) => ref
                      .read(taskRepositoryProvider)
                      .setSubtaskDone(s.id, v ?? false),
                ),
                Expanded(
                  child: Text(
                    s.title,
                    style: s.done
                        ? theme.textTheme.bodyLarge?.copyWith(
                            decoration: TextDecoration.lineThrough,
                            color: theme.colorScheme.onSurfaceVariant,
                          )
                        : theme.textTheme.bodyLarge,
                  ),
                ),
                if (widget.editable)
                  IconButton(
                    icon: const Icon(Icons.clear_rounded, size: 18),
                    tooltip: l.removeSubtask,
                    onPressed: () =>
                        ref.read(taskRepositoryProvider).deleteSubtask(s.id),
                  ),
              ],
            ),
          ),
        if (widget.editable) ...[
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(hintText: l.subtaskHint),
                  onSubmitted: (_) => _add(),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              IconButton.filledTonal(
                icon: const Icon(Icons.add_rounded),
                tooltip: l.addSubtask,
                onPressed: _add,
              ),
            ],
          ),
        ],
      ],
    );
  }
}
