import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/glass.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/task_status.dart';
import '../providers/task_providers.dart';
import '../widgets/task_tile.dart';
import 'task_detail_screen.dart';

/// How search results are ordered.
enum TaskSort { deadline, points, recent }

/// Searches across every task with text, status filter and sort options
/// (PRD §7 — "Filter / Sort task"). Reads the live [allTasksProvider] and
/// filters/sorts in memory.
class TaskSearchScreen extends ConsumerStatefulWidget {
  const TaskSearchScreen({super.key});

  @override
  ConsumerState<TaskSearchScreen> createState() => _TaskSearchScreenState();
}

class _TaskSearchScreenState extends ConsumerState<TaskSearchScreen> {
  final _query = TextEditingController();
  TaskStatus? _status; // null = all
  TaskSort _sort = TaskSort.deadline;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  List<Task> _apply(List<Task> tasks) {
    final q = _query.text.trim().toLowerCase();
    var result = tasks.where((t) {
      if (_status != null && t.status != _status) return false;
      if (q.isEmpty) return true;
      return t.title.toLowerCase().contains(q) ||
          (t.description?.toLowerCase().contains(q) ?? false);
    }).toList();

    switch (_sort) {
      case TaskSort.deadline:
        // Tasks without a deadline sort last.
        result.sort((a, b) {
          final ad = a.deadline, bd = b.deadline;
          if (ad == null && bd == null) return 0;
          if (ad == null) return 1;
          if (bd == null) return -1;
          return ad.compareTo(bd);
        });
      case TaskSort.points:
        result.sort((a, b) => b.points.compareTo(a.points));
      case TaskSort.recent:
        result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final all = ref.watch(allTasksProvider).valueOrNull ?? const [];
    final results = _apply(all);

    return Scaffold(
      appBar: glassAppBar(title: Text(l.searchAndFilter)),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: TextField(
                controller: _query,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: l.searchTasksHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () => setState(() => _query.clear()),
                        ),
                ),
              ),
            ),
            _FilterBar(
              status: _status,
              sort: _sort,
              onStatus: (s) => setState(() => _status = s),
              onSort: (s) => setState(() => _sort = s),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: results.isEmpty
                  ? EmptyState(
                      icon: Icons.search_off_rounded,
                      title: l.noMatchingTasks,
                      message: l.noMatchingTasksHint,
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      itemCount: results.length,
                      itemBuilder: (context, i) {
                        final task = results[i];
                        return TaskTile(
                          task: task,
                          showCheckbox: false,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  TaskDetailScreen(taskId: task.id),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.status,
    required this.sort,
    required this.onStatus,
    required this.onSort,
  });

  final TaskStatus? status;
  final TaskSort sort;
  final ValueChanged<TaskStatus?> onStatus;
  final ValueChanged<TaskSort> onSort;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    String statusLabel(TaskStatus? s) => switch (s) {
          null => l.filterAll,
          TaskStatus.active => l.statusActiveLabel,
          TaskStatus.completed => l.statusCompletedLabel,
          TaskStatus.archived => l.statusArchivedLabel,
        };
    String sortLabel(TaskSort s) => switch (s) {
          TaskSort.deadline => l.sortDeadline,
          TaskSort.points => l.sortPoints,
          TaskSort.recent => l.sortRecent,
        };

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        children: [
          PopupMenuButton<TaskStatus?>(
            initialValue: status,
            onSelected: onStatus,
            itemBuilder: (_) => [
              for (final s in <TaskStatus?>[
                null,
                TaskStatus.active,
                TaskStatus.completed,
                TaskStatus.archived,
              ])
                PopupMenuItem(value: s, child: Text(statusLabel(s))),
            ],
            child: Chip(
              avatar: const Icon(Icons.filter_list_rounded, size: 18),
              label: Text('${l.filterStatus}: ${statusLabel(status)}'),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          PopupMenuButton<TaskSort>(
            initialValue: sort,
            onSelected: onSort,
            itemBuilder: (_) => [
              for (final s in TaskSort.values)
                PopupMenuItem(value: s, child: Text(sortLabel(s))),
            ],
            child: Chip(
              avatar: const Icon(Icons.sort_rounded, size: 18),
              label: Text('${l.sortLabel}: ${sortLabel(sort)}'),
            ),
          ),
        ],
      ),
    );
  }
}
