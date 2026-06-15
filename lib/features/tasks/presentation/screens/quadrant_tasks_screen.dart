import 'package:flutter/material.dart';
import '../../../../shared/widgets/glass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/async_value_view.dart';
import '../../../../shared/widgets/celebration.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../domain/entities/quadrant.dart';
import '../../domain/entities/task.dart';
import '../providers/task_providers.dart';
import '../quadrant_ui.dart';
import '../widgets/task_tile.dart';
import 'task_detail_screen.dart';
import 'task_form_screen.dart';

/// Lists active tasks within a single quadrant, with completion and quick add
/// (PRD §7).
class QuadrantTasksScreen extends ConsumerWidget {
  const QuadrantTasksScreen({super.key, required this.quadrant});

  final Quadrant quadrant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_quadrant_tasks',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => TaskFormScreen(initialQuadrant: quadrant),
          ),
        ),
        child: const Icon(Icons.add),
      ),
      body: AsyncValueView<List<Task>>(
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
              return TaskTile(
                task: task,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => TaskDetailScreen(taskId: task.id),
                  ),
                ),
                onToggleComplete: () => _complete(context, ref, task),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _complete(
    BuildContext context,
    WidgetRef ref,
    Task task,
  ) async {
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
      },
    );
  }
}
