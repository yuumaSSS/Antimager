import 'package:flutter/material.dart';
import '../../../../shared/widgets/glass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/async_value_view.dart';
import '../../../../shared/widgets/celebration.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/pop_in.dart';
import '../../../achievements/presentation/achievement_notifier.dart';
import '../../domain/entities/quadrant.dart';
import '../../domain/entities/task.dart';
import '../providers/task_providers.dart';
import '../quadrant_ui.dart';
import '../widgets/task_tile.dart';
import 'task_detail_screen.dart';
import 'task_form_screen.dart';

/// Lists active tasks within a single quadrant, with completion, quick add, and
/// drag-and-drop to move a task to another quadrant (PRD §6.1 manual move, §7).
class QuadrantTasksScreen extends ConsumerStatefulWidget {
  const QuadrantTasksScreen({super.key, required this.quadrant});

  final Quadrant quadrant;

  @override
  ConsumerState<QuadrantTasksScreen> createState() =>
      _QuadrantTasksScreenState();
}

class _QuadrantTasksScreenState extends ConsumerState<QuadrantTasksScreen> {
  /// True while a task tile is being dragged — reveals the move targets.
  bool _dragging = false;

  Quadrant get quadrant => widget.quadrant;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final tasksAsync = ref.watch(tasksInQuadrantProvider(quadrant));
    final accent = AppColors.forQuadrant(quadrant);

    return Scaffold(
      appBar: glassAppBar(
        title: Text(quadrant.label(l)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: Container(height: 4, color: accent),
        ),
      ),
      floatingActionButton: _dragging
          ? null
          : FloatingActionButton(
              heroTag: 'fab_quadrant_tasks',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TaskFormScreen(initialQuadrant: quadrant),
                ),
              ),
              child: const Icon(Icons.add),
            ),
      body: Column(
        children: [
          Expanded(
            child: AsyncValueView<List<Task>>(
              value: tasksAsync,
              data: (tasks) {
                if (tasks.isEmpty) {
                  return EmptyState(
                    icon: quadrant.icon,
                    title: l.nothingHereTitle,
                    message: l.nothingHereMessage(quadrant.label(l)),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  itemCount: tasks.length,
                  itemBuilder: (context, i) {
                    final task = tasks[i];
                    final tile = TaskTile(
                      task: task,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => TaskDetailScreen(taskId: task.id),
                        ),
                      ),
                      onToggleComplete: () => _complete(context, task),
                    );
                    // Keyed by task id so stream updates (e.g. completing a
                    // task) don't replay the entrance of the remaining tiles.
                    return PopIn(
                      key: ValueKey('qtile-${task.id}'),
                      delay: Duration(milliseconds: 40 * (i < 8 ? i : 8)),
                      child: LongPressDraggable<Task>(
                        data: task,
                        onDragStarted: () => setState(() => _dragging = true),
                        onDragEnd: (_) => setState(() => _dragging = false),
                        feedback: _DragFeedback(task: task),
                        childWhenDragging: Opacity(opacity: 0.4, child: tile),
                        child: tile,
                      ),
                    );
                  },
                );
              },
            ),
          ),
          _MoveTargets(
            from: quadrant,
            visible: _dragging,
            onMove: _move,
          ),
        ],
      ),
    );
  }

  Future<void> _move(Task task, Quadrant to) async {
    await ref.read(taskRepositoryProvider).moveToQuadrant(task.id, to);
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    showGlassSnackBar(
      context,
      l.movedToQuadrant(to.label(l)),
      kind: GlassSnackKind.success,
      duration: const Duration(seconds: 2),
    );
  }

  Future<void> _complete(BuildContext context, Task task) async {
    final result = await ref.read(completeTaskProvider)(task.id);
    if (!context.mounted) return;
    final l = AppLocalizations.of(context);
    result.fold(
      (failure) =>
          showGlassSnackBar(context, failure.message, kind: GlassSnackKind.error),
      (_) {
        ref.read(celebrationProvider.notifier).celebrate(points: task.points);
        showGlassSnackBar(
          context,
          l.pointsEarned(task.points),
          kind: GlassSnackKind.success,
          duration: const Duration(seconds: 2),
        );
        evaluateAchievements(context, ref);
      },
    );
  }
}

/// The little card that follows the finger while dragging a task.
class _DragFeedback extends StatelessWidget {
  const _DragFeedback({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = AppColors.forQuadrant(task.quadrant);
    return Material(
      color: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 260),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          border: Border.all(color: accent, width: 2),
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 12, offset: Offset(0, 4)),
          ],
        ),
        child: Text(
          task.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall,
        ),
      ),
    );
  }
}

/// A bottom bar of drop targets for the other quadrants, shown while dragging.
class _MoveTargets extends StatelessWidget {
  const _MoveTargets({
    required this.from,
    required this.visible,
    required this.onMove,
  });

  final Quadrant from;
  final bool visible;
  final void Function(Task task, Quadrant to) onMove;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final targets = Quadrant.values.where((q) => q != from).toList();

    return AnimatedSlide(
      duration: const Duration(milliseconds: 200),
      offset: visible ? Offset.zero : const Offset(0, 1),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: visible ? 1 : 0,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l.dropToMove, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    for (final q in targets)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs,
                          ),
                          child: _QuadrantDropTarget(quadrant: q, onMove: onMove),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuadrantDropTarget extends StatefulWidget {
  const _QuadrantDropTarget({required this.quadrant, required this.onMove});

  final Quadrant quadrant;
  final void Function(Task task, Quadrant to) onMove;

  @override
  State<_QuadrantDropTarget> createState() => _QuadrantDropTargetState();
}

class _QuadrantDropTargetState extends State<_QuadrantDropTarget> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final accent = AppColors.forQuadrant(widget.quadrant);
    return DragTarget<Task>(
      onWillAcceptWithDetails: (_) {
        setState(() => _hover = true);
        return true;
      },
      onLeave: (_) => setState(() => _hover = false),
      onAcceptWithDetails: (details) {
        setState(() => _hover = false);
        widget.onMove(details.data, widget.quadrant);
      },
      builder: (context, candidate, rejected) {
        return Container(
          height: 72,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: _hover ? 0.32 : 0.14),
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            border: Border.all(
              color: accent.withValues(alpha: _hover ? 1 : 0.5),
              width: _hover ? 2.5 : 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.quadrant.icon, color: accent, size: 22),
              const SizedBox(height: 2),
              Text(
                widget.quadrant.label(l),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        );
      },
    );
  }
}
