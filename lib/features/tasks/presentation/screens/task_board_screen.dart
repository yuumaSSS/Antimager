import 'package:flutter/material.dart';
import '../../../../shared/widgets/glass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/points_badge.dart';
import '../../../gamification/presentation/providers/gamification_providers.dart';
import '../../domain/entities/quadrant.dart';
import '../providers/task_providers.dart';
import '../widgets/quadrant_card.dart';
import 'quadrant_tasks_screen.dart';
import 'task_form_screen.dart';

/// The home tab: the Eisenhower matrix board with the 4 quadrants and the
/// user's points/streak summary (PRD §7 Task Board).
class TaskBoardScreen extends ConsumerWidget {
  const TaskBoardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final counts = ref.watch(quadrantCountsProvider);
    final points = ref.watch(totalPointsProvider);
    final streak = ref.watch(effectiveStreakProvider);

    return Scaffold(
      appBar: glassAppBar(title: Text(l.myTasks)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const TaskFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: Text(l.newTask),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SummaryRow(points: points, streak: streak),
              const SizedBox(height: AppSpacing.lg),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                  childAspectRatio: 0.95,
                  children: [
                    for (final q in Quadrant.values)
                      QuadrantCard(
                        quadrant: q,
                        count: counts[q] ?? 0,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => QuadrantTasksScreen(quadrant: q),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.points, required this.streak});

  final int points;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GlassContainer(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          PointsBadge(points: points),
          const SizedBox(width: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: AppColors.streak.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.local_fire_department_rounded,
                    size: 18, color: AppColors.streak),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  '$streak',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.streak,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          Icon(Icons.auto_awesome_rounded,
              color: theme.colorScheme.primary.withValues(alpha: 0.7)),
        ],
      ),
    );
  }
}
