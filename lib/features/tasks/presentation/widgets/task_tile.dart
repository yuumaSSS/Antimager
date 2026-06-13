import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/depth_card.dart';
import '../../../../shared/widgets/points_badge.dart';
import '../../domain/entities/task.dart';

/// A task row used in quadrant lists and history. Shows a completion checkbox,
/// title, deadline (with overdue styling) and point value.
class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    this.onTap,
    this.onToggleComplete,
    this.showCheckbox = true,
  });

  final Task task;
  final VoidCallback? onTap;
  final VoidCallback? onToggleComplete;
  final bool showCheckbox;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = AppColors.forQuadrant(task.quadrant);
    final overdue = task.isOverdueAt(DateTime.now());

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: DepthCard(
        onTap: onTap,
        borderColor: accent,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            if (showCheckbox)
              IconButton(
                onPressed: onToggleComplete,
                icon: Icon(
                  Icons.check_circle_outline_rounded,
                  color: accent,
                  size: 28,
                ),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: theme.textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (task.deadline != null) ...[
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          overdue
                              ? Icons.warning_amber_rounded
                              : Icons.schedule_rounded,
                          size: 14,
                          color: overdue
                              ? AppColors.overdue
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          _formatDeadline(task.deadline!),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: overdue
                                ? AppColors.overdue
                                : theme.colorScheme.onSurfaceVariant,
                            fontWeight:
                                overdue ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            PointsBadge(points: task.points, compact: true),
          ],
        ),
      ),
    );
  }

  String _formatDeadline(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)} ${two(d.hour)}:${two(d.minute)}';
  }
}
