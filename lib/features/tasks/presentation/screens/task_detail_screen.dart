import 'package:flutter/material.dart';
import '../../../../shared/widgets/glass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/result.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/celebration.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../achievements/presentation/achievement_notifier.dart';
import '../../../../shared/widgets/depth_button.dart';
import '../../../../shared/widgets/depth_card.dart';
import '../../../../shared/widgets/points_badge.dart';
import '../../domain/entities/quadrant.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/task_status.dart';
import '../providers/task_providers.dart';
import '../quadrant_ui.dart';
import '../recurrence_ui.dart';
import '../widgets/subtask_checklist.dart';
import 'task_form_screen.dart';

/// Task detail view with complete / edit / move / delete actions (PRD §6.1).
class TaskDetailScreen extends ConsumerWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Re-read from the live list so edits reflect immediately.
    final task = ref.watch(allTasksProvider).valueOrNull?.firstWhere(
          (t) => t.id == taskId,
          orElse: () => _missing,
        );

    final l = AppLocalizations.of(context);
    if (task == null || identical(task, _missing)) {
      return Scaffold(
        body: Center(child: Text(l.taskNoLongerExists)),
      );
    }

    final theme = Theme.of(context);
    final accent = AppColors.forQuadrant(task.quadrant);
    final overdue = task.isOverdueAt(DateTime.now());
    final isActive = task.status == TaskStatus.active;

    return Scaffold(
      appBar: glassAppBar(
        title: Text(l.task),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => TaskFormScreen(existing: task),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _delete(context, ref),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            DepthCard(
              borderColor: accent,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(task.quadrant.icon, color: accent),
                      const SizedBox(width: AppSpacing.sm),
                      Text(task.quadrant.label(l),
                          style: theme.textTheme.titleMedium
                              ?.copyWith(color: accent)),
                      const Spacer(),
                      PointsBadge(points: task.points),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(task.title, style: theme.textTheme.headlineSmall),
                  if (task.description != null &&
                      task.description!.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(task.description!, style: theme.textTheme.bodyLarge),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  _DeadlineRow(task: task, overdue: overdue),
                  if (task.recurrence.repeats) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Icon(task.recurrence.icon,
                            size: 18,
                            color: theme.colorScheme.onSurfaceVariant),
                        const SizedBox(width: AppSpacing.xs),
                        Text(task.recurrence.label(l),
                            style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  ],
                  if (task.status == TaskStatus.completed) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        const Icon(Icons.check_circle_rounded,
                            size: 18, color: AppColors.success),
                        const SizedBox(width: AppSpacing.xs),
                        Text(l.completed, style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            SubtaskChecklist(taskId: task.id, editable: isActive),
            const SizedBox(height: AppSpacing.lg),
            if (isActive) ...[
              DepthButton(
                label: l.completeWithPoints(task.points),
                color: AppColors.success,
                icon: Icons.check_rounded,
                onPressed: () => _complete(context, ref, task),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(l.moveToQuadrant, style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  for (final q in Quadrant.values)
                    if (q != task.quadrant)
                      ActionChip(
                        avatar: Icon(q.icon,
                            size: 18, color: AppColors.forQuadrant(q)),
                        label: Text(q.label(l)),
                        onPressed: () => ref
                            .read(taskRepositoryProvider)
                            .moveToQuadrant(task.id, q),
                      ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _complete(BuildContext context, WidgetRef ref, Task task) async {
    final result = await ref.read(completeTaskProvider)(task.id);
    if (!context.mounted) return;
    final l = AppLocalizations.of(context);
    if (result case FailureResult(:final failure)) {
      showGlassSnackBar(context, failure.message, kind: GlassSnackKind.error);
      return;
    }
    ref.read(celebrationProvider.notifier).celebrate(points: task.points);
    showGlassSnackBar(
      context,
      l.pointsBang(task.points),
      kind: GlassSnackKind.success,
    );
    // Evaluate achievements while the context is still mounted, then return.
    await evaluateAchievements(context, ref);
    if (context.mounted) Navigator.of(context).pop();
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l.deleteTaskTitle,
      message: l.deleteTaskMessage,
      confirmLabel: l.delete,
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await ref.read(taskRepositoryProvider).deleteTask(taskId);
    if (context.mounted) Navigator.of(context).pop();
  }

  /// Sentinel used to detect a missing task without throwing.
  static final Task _missing = Task(
    id: '__missing__',
    title: '',
    quadrant: Quadrant.doFirst,
    points: 0,
    createdAt: DateTime(0),
    updatedAt: DateTime(0),
  );
}

class _DeadlineRow extends StatelessWidget {
  const _DeadlineRow({required this.task, required this.overdue});

  final Task task;
  final bool overdue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    if (task.deadline == null) {
      return Text(l.noDeadline,
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant));
    }
    final d = task.deadline!;
    final text = '${d.day}/${d.month}/${d.year} '
        '${d.hour.toString().padLeft(2, '0')}:'
        '${d.minute.toString().padLeft(2, '0')}';
    return Row(
      children: [
        Icon(
          overdue ? Icons.warning_amber_rounded : Icons.schedule_rounded,
          size: 18,
          color: overdue ? AppColors.overdue : theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          overdue ? '$text · ${l.overdue}' : text,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: overdue ? AppColors.overdue : null,
            fontWeight: overdue ? FontWeight.w700 : null,
          ),
        ),
      ],
    );
  }
}
