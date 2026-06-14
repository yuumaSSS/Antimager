import 'package:flutter/material.dart';
import '../../../../shared/widgets/glass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/async_value_view.dart';
import '../../../../shared/widgets/depth_card.dart';
import '../../../gamification/presentation/providers/gamification_providers.dart';
import '../../../onboarding/presentation/tour.dart';
import '../../domain/entities/weekly_statistics.dart';
import '../providers/statistics_providers.dart';
import '../widgets/quadrant_donut.dart';
import '../widgets/weekly_bar_chart.dart';

/// Statistics dashboard: streak, weekly completions and quadrant distribution
/// (PRD §6.8).
class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(weeklyStatisticsProvider);
    final streak = ref.watch(effectiveStreakProvider);
    final userStats = ref.watch(userStatsProvider).valueOrNull;
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);

    return Scaffold(
      appBar: glassAppBar(
        // Showcase the title (top-anchored, always present) so the tour tooltip
        // stays inside the safe area rather than spanning the whole body.
        title: tourStep(
          context,
          key: TourKeys.stats,
          title: l.tourStatsTitle,
          description: l.tourStatsBody,
          tooltipPosition: TooltipPosition.bottom,
          child: Text(l.statistics),
        ),
      ),
      body: SafeArea(
        child: AsyncValueView<WeeklyStatistics>(
          value: statsAsync,
          data: (stats) => ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.local_fire_department_rounded,
                      color: AppColors.streak,
                      value: '$streak',
                      label: l.dayStreak,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.emoji_events_rounded,
                      color: AppColors.accent,
                      value: '${userStats?.longestStreak ?? 0}',
                      label: l.bestStreak,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.check_circle_rounded,
                      color: AppColors.success,
                      value: '${stats.tasksCompletedThisWeek}',
                      label: l.doneThisWeek,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.star_rounded,
                      color: AppColors.primary,
                      value: '${stats.pointsThisWeek}',
                      label: l.pointsThisWeekLabel,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(l.completedLast7Days, style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.md),
              DepthCard(child: WeeklyBarChart(data: stats.dailyCompletions)),
              const SizedBox(height: AppSpacing.xl),
              Text(l.quadrantDistribution, style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.md),
              DepthCard(
                child: QuadrantDonut(distribution: stats.quadrantDistribution),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DepthCard(
      borderColor: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: AppSpacing.sm),
          Text(value, style: theme.textTheme.headlineMedium),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
