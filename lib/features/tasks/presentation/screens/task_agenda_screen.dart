import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/glass.dart';
import '../../../../shared/widgets/pop_in.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/task_status.dart';
import '../providers/task_providers.dart';
import '../widgets/task_tile.dart';
import 'task_detail_screen.dart';

/// Time buckets an agenda task can fall into, in display order.
enum _Bucket { overdue, today, tomorrow, thisWeek, later, noDeadline }

/// An agenda of active tasks grouped by deadline day (PRD §7 — schedule view).
///
/// Reads the live [allTasksProvider] and buckets active tasks by how soon their
/// deadline is, so the user sees what's due when at a glance — a natural
/// companion to recurring tasks and reminders.
class TaskAgendaScreen extends ConsumerWidget {
  const TaskAgendaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final all = ref.watch(allTasksProvider).valueOrNull ?? const [];
    final now = DateTime.now();
    final sections = _bucketed(all, now);

    return Scaffold(
      appBar: glassAppBar(title: Text(l.agendaTitle)),
      body: SafeArea(
        child: sections.isEmpty
            ? EmptyState(
                icon: Icons.event_note_rounded,
                title: l.agendaEmpty,
                message: l.agendaEmptyHint,
              )
            : ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  for (final entry in sections) ...[
                    _SectionHeader(
                      label: _label(l, entry.key),
                      color: _color(entry.key),
                      count: entry.value.length,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (var i = 0; i < entry.value.length; i++)
                      PopIn(
                        key: ValueKey('agenda-${entry.value[i].id}'),
                        delay: Duration(milliseconds: 40 * (i < 8 ? i : 8)),
                        child: TaskTile(
                          task: entry.value[i],
                          showCheckbox: false,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => TaskDetailScreen(
                                  taskId: entry.value[i].id),
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ],
              ),
      ),
    );
  }

  /// Groups active tasks into ordered, non-empty buckets.
  List<MapEntry<_Bucket, List<Task>>> _bucketed(List<Task> all, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final groups = {for (final b in _Bucket.values) b: <Task>[]};

    for (final task in all) {
      if (task.status != TaskStatus.active) continue;
      final d = task.deadline;
      if (d == null) {
        groups[_Bucket.noDeadline]!.add(task);
        continue;
      }
      if (task.isOverdueAt(now)) {
        groups[_Bucket.overdue]!.add(task);
        continue;
      }
      final day = DateTime(d.year, d.month, d.day);
      final daysAway = day.difference(today).inDays;
      final bucket = switch (daysAway) {
        <= 0 => _Bucket.today,
        1 => _Bucket.tomorrow,
        <= 7 => _Bucket.thisWeek,
        _ => _Bucket.later,
      };
      groups[bucket]!.add(task);
    }

    // Sort each bucket by soonest deadline (no-deadline by title).
    for (final tasks in groups.values) {
      tasks.sort((a, b) {
        final ad = a.deadline, bd = b.deadline;
        if (ad == null && bd == null) return a.title.compareTo(b.title);
        if (ad == null) return 1;
        if (bd == null) return -1;
        return ad.compareTo(bd);
      });
    }

    return [
      for (final b in _Bucket.values)
        if (groups[b]!.isNotEmpty) MapEntry(b, groups[b]!),
    ];
  }

  String _label(AppLocalizations l, _Bucket b) => switch (b) {
        _Bucket.overdue => l.overdue,
        _Bucket.today => l.agendaToday,
        _Bucket.tomorrow => l.agendaTomorrow,
        _Bucket.thisWeek => l.agendaThisWeek,
        _Bucket.later => l.agendaLater,
        _Bucket.noDeadline => l.noDeadline,
      };

  Color _color(_Bucket b) => switch (b) {
        _Bucket.overdue => AppColors.overdue,
        _Bucket.today => AppColors.primary,
        _ => AppColors.accent,
      };
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.label,
    required this.color,
    required this.count,
  });

  final String label;
  final Color color;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          label,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text('$count', style: theme.textTheme.bodySmall),
      ],
    );
  }
}
